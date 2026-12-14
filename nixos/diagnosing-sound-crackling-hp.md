You: my hp elitebook 840 g2 (i5-5300u) sound in kde starts crackling under heavy loads (zoom, meet, discord, brave talk, kdenlive...). what is the best buffer size you can suggest? https://wiki.nixos.org/wiki/PipeWire#:~:text=the%20remaining%20delay.-,Audio%20Crackling%20Fix,-Increasing%20buffer%20size

Leo AI: For your setup—an HP EliteBook 840 G2 with an i5-5300U dealing with crackling under load—your priority is stability over low latency. Since this is a laptop from ~2015 with a Broadwell CPU, crackling under heavy load (video calls plus a video editor) is almost always a CPU/scheduling issue, not a bad driver.

**Start with this WirePlumber config** (create `/etc/nixos/...` or drop a file in `~/.config/wireplumber/wireplumber.conf.d/51-alsa.conf`):

```lua
monitor.alsa.rules = [
  {
    matches = [
      { node.name = "~alsa_output.*" }
    ]
    actions = {
      update-props = {
        api.alsa.period-size = 1024
        api.alsa.period-num  = 4
        api.alsa.disable-mmap = false
        api.alsa.disable-batch = false
      }
    }
  }
]
```

**Why these values:**
- `period-size = 1024`: This is roughly 21ms at 48kHz. It's 4× the default 256, giving the CPU breathing room under load.
- `period-num = 4`: Total buffer ≈ 85ms, which is enough to absorb scheduling hiccups without being annoyingly slow for Zoom/Discord.
- Keep `api.alsa.disable-batch = false` (batch mode ON): batching is critical for reducing interrupt overhead on older CPUs.

Then restart PipeWire: `systemctl --user restart wireplumber pipewire pipewire-pulse`.

**If it still crackles**, step up gradually:
1. Try `period-size = 2048`, `period-num = 4` (~170ms total). This adds ~50ms of latency but nearly always fixes crackling on Broadwell laptops.
2. If you're okay with a bit more latency for calls: `period-size = 1024`, `period-num = 8` (~170ms).

**Also check:**
- `pw-top` in a terminal during a Zoom call: watch the Quantum column. If it shows 1024/48000, your config is applied. If it's still 32/48000 (0.667ms), the config didn't take.
- `pw-cli list-objects Node | grep -i alsa` to confirm which node you're targeting.
- In `pavucontrol` (or `wpctl status`), make sure the correct output device/profile is selected.
- Try disabling the **Pro Audio** profile if it's active; it can force 192kHz or disable resampling.

**If crackling persists even with large buffers**, the issue may not be audio-specific:
- Check for thermal throttling (`sensors` output during load).
- The i5-5300U is dual-core/4-thread; Zoom+Brave+Kdenlive simultaneously will saturate it. Closing Electron apps (Zoom/Discord) when not in use will help more than any buffer tweak.
- Consider running `chrt` or checking if your distro uses `RT` kernels — PipeWire's default quantum is 32 samples, which is extremely aggressive and can crackle on older hardware under load.

Try the 1024/4 config first and report back with what `pw-top` shows.Crackling under heavy load on your EliteBook 840 G2 is a classic PipeWire symptom — the default buffer is too small for the i5-5300U to keep up when CPU-intensive apps (Zoom, Kdenlive, Discord, etc.) compete for cycles.

## Recommended starting point

Set **`default.clock.quantum`** to **1024** (out of 48000 rate), which gives roughly **21ms latency** — enough headroom to eliminate crackling without being noticeably laggy for general use.

You can test it live first:

```bash
pw-metadata -n settings 0 clock.quantum 1024
```

If it still crackles, increase to **2048**; if it's clean and you want lower latency, try **512** (≈10ms).

## Make it permanent (NixOS — drop-in config)

Create a drop-in file so PipeWire always uses your preferred quantum. On NixOS:

```nix
services.pipewire.extraConfig = ''
context.properties = {
    default.clock.rate = 48000
    default.clock.quantum = 1024
    default.clock.min-quantum = 512
    default.clock.max-quantum = 2048
}
'';
```

Then rebuild:

```bash
sudo nixos-rebuild switch
```

## Also bump the Pulse backend buffer

Applications using the PulseAudio backend (most of your apps — Zoom, Discord, Brave Talk) have a separate setting. Add this to the same config:

```nix
services.pipewire.extraConfig = ''
context.properties = {
    default.clock.rate = 48000
    default.clock.quantum = 1024
    default.clock.min-quantum = 512
    default.clock.max-quantum = 2048
}

pulse.properties = {
    pulse.min-quantum = 1024/48000
    pulse.max-quantum = 8192/48000
}
'';
```

The `pulse.min-quantum` default is 1024, but explicitly setting it ensures the Pulse backend doesn't try to go lower under load.

## Quick diagnostic

Use `pw-top` to watch your audio processes in real time. If you see quant values dropping below 256 while audio is playing, that confirms the buffer is too small for your workload.

## TL;DR recommendation

| Scenario | `quantum` | Latency |
|---|---|---|
| **Heavy loads (your case)** | **1024** | ~21ms |
| Moderate use, want lower latency | 512 | ~10ms |
| Ultra-stable, no latency concern | 2048 | ~43ms |

Start with **1024** and **512/2048** as min/max. If crackling persists, check your kernel — a `PREEMPT_RT` or at least a `PREEMPT` kernel helps significantly on older hardware like the 840 G2.

You: still happens at 1024
filmcraft editor:
ALSA lib pcm.c:8858:(snd_pcm_recover) [error.pcm] underrun occurred


Leo AI: The `underrun occurred` error from ALSA is the smoking gun — it means the audio buffer is emptying faster than PipeWire can refill it, even at quantum 1024. On an i5-5300U under heavy load, this usually means one or more of these underlying issues:

1. **The audio driver/subsystem isn't getting enough CPU priority**
2. **The period size is still too low for sustained loads**
3. **Thermal throttling is reducing CPU speed mid-stream**

## Step 1: Check thermal throttling

Your EliteBook 840 G2 with an i5-5300U will throttle under sustained load. Check if that's happening:

```bash
sensors | grep -i "core\|temp\|throttl"
```

If you're seeing temperatures above **85–90°C** or any `core_hotplug` / `thermal_throttle` flags, that's likely the root cause. A clean thermal paste job and good airflow are worth considering.

## Step 2: Bump the ALSA period size explicitly

The crackling isn't just about quantum — it's about the **period size** PipeWire tells ALSA. Add this to your PipeWire config:

```nix
services.pipewire.extraConfig = ''
context.properties = {
    default.clock.rate = 48000
    default.clock.quantum = 1024
    default.clock.min-quantum = 1024
    default.clock.max-quantum = 4096
}

# Explicitly set ALSA period size and format
context.objects = [
    {
        flags = [ "rt" ]
        matches = [
            {
                node.name = "alsa_output.*"
                node.properties = {
                    alsa.period-size = 2048
                    alsa.periods = 4
                    alsa.format = "S32LE"
                    alsa.channel-map = "FL,FR"
                }
            }
            {
                node.name = "alsa_input.*"
                node.properties = {
                    alsa.period-size = 2048
                    alsa.periods = 4
                    alsa.format = "S32LE"
                }
            }
        ]
    }
]
'';
```

The key changes:
- **`alsa.period-size = 2048`** — doubles the ALSA buffer from the default 512
- **`alsa.periods = 4`** — gives 4 periods of buffer, so total buffer = 8192 frames (~171ms)
- **`S32LE` format** — avoids format conversion overhead

## Step 3: Set CPU governor to performance

Under heavy load, the power governor may downclock cores. Set it to performance:

```bash
sudo systemctl enable --now cpupower.service
sudo cpupower frequency-set -g performance
```

Or for a more nuanced approach, use `tuned`:

```bash
sudo dnf install tuned  # or equivalent for your NixOS setup
sudo tuned-adm profile cpu-performance
```

## Step 4: Check if the `rtc`/`hpet` issue is affecting you

Recent discussions[1] have shown that `/sys/class/rtc/rtc0/max_user_freq` defaulting to 64 can cause crackling:

```bash
cat /sys/class/rtc/rtc0/max_user_freq
cat /proc/sys/dev/hpet/max-user-freq
```

If either shows **64**, increase them:

```bash
echo 2048 | sudo tee /sys/class/rtc/rtc0/max_user_freq
echo 2048 | sudo tee /proc/sys/dev/hpet/max-user-freq
```

To make this persistent on NixOS:

```nix
systemd.services.fix-rtc = {
    description = "Fix RTC max_user_freq for PipeWire";
    serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkwritefile}/bin/fix-rtc";
        RemainAfterExit = true;
    };
    wantedBy = [ "multi-user.target" ];
};
```

Or more simply, use a `udev` rule or `systemd.tmpfiles`.

## Step 5: Pin PipeWire processes to CPU cores

If certain apps (like Kdenlive or Zoom) are stealing CPU time, you can use `systemd` to pin PipeWire to specific cores:

```nix
services.pipewire.systemd.extraConfig = ''
[Service]
CPUAffinity=0-3
'';
```

Adjust the core range to match your 2-core / 4-thread i5-5300U.

## Quick diagnostic: what does `pw-top` show?

Run `pw-top` while the crackling happens and look for:
- **Quantum** values dropping below 512
- **ALSA** node showing `underrun` or `XRUN`
- High CPU% on PipeWire or WirePlumber

That will tell you whether the issue is buffer size, CPU priority, or something else.

## TL;DR — try this in order

1. **Check thermal throttling** — clean fans/paste if needed
2. **Set `alsa.period-size = 2048`** with `periods = 4`
3. **Set CPU governor to performance**
4. **Verify RTC/hpet freq** isn't stuck at 64
5. **Pin PipeWire to specific cores** if apps are starving it

If you can share the output of `pw-top` during crackling and `sensors`, I can narrow it down further.


> Written with [StackEdit](https://stackedit.io/).
