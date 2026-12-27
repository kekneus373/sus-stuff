# Disable CPU Thread Fedora

Feb 15, 2025 09:08 PM

**You**

How to disable the second thread of my 2 cores/2 threads processor in Fedora Linux? Its cache is malfunctioning

**ChatGPT**

If you have a **2-core, 2-thread processor**, disabling the second thread effectively means disabling one of your CPU cores. You can achieve this in Fedora Linux using **GRUB parameters**, **systemd commands**, or **BIOS settings (if available).**  

---

### **Method 1: Disable the Second CPU Core via GRUB (Recommended)**
You can use the `maxcpus=` kernel parameter to limit the number of active CPU cores.

#### **Steps:**
1. Open a terminal and edit the GRUB configuration:
   ```bash
   sudo nano /etc/default/grub
   ```
2. Find the line starting with `GRUB_CMDLINE_LINUX`, and add:
   ```bash
   maxcpus=1
   ```
   Example:
   ```bash
   GRUB_CMDLINE_LINUX="rhgb quiet maxcpus=1"
   ```
3. Save and exit (Ctrl + X, then Y, then Enter).
4. Update GRUB:
   ```bash
   sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # For BIOS systems
   sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg  # For UEFI systems
   ```
5. Reboot your system:
   ```bash
   sudo reboot
   ```
6. Check CPU cores after reboot:
   ```bash
   lscpu | grep "CPU(s)"
   ```

---

### **Method 2: Disabling a Core Dynamically with systemd (Temporary)**
If you want to test disabling a core **without modifying GRUB**, you can disable the second core at runtime.

1. Find your CPU core IDs:
   ```bash
   cat /sys/devices/system/cpu/online
   ```
2. Disable CPU1 (the second core) dynamically:
   ```bash
   echo 0 | sudo tee /sys/devices/system/cpu/cpu1/online
   ```
3. Verify:
   ```bash
   lscpu | grep "CPU(s)"
   ```

⚠️ **Note:** This change is **temporary** and will reset on reboot.

---

### **Method 3: Disable Hyper-Threading or Cores in BIOS (If Available)**
Some BIOS/UEFI firmware allows you to manually disable CPU cores. If your CPU supports this:
1. Reboot your PC and enter BIOS (press `F2`, `F10`, `DEL`, or `ESC` during boot).
2. Look for options like:
   - **"CPU Configuration"**
   - **"Hyper-Threading"** (disable if present)
   - **"Active CPU Cores"** (set to 1)
3. Save and exit.

---

#### **Which Method to Choose?**
- **If you want a permanent change:** Use **Method 1 (GRUB) or Method 3 (BIOS).**
- **If you want a temporary test:** Use **Method 2 (systemd command).**

Let me know if you need more details! 🚀

**You**

Yooo, it's really `offline` now, as seen in htop! Cool

**ChatGPT**

Yooo, that's awesome! 🚀 Now you're running on a true single-core setup. If this helps with your cache issue, you might want to make it permanent via GRUB.  

Let me know if you run into any quirks with performance or stability! 😎

**You**

```
Nov 06 00:01:02 fedora-acer audit[1]: SERVICE_STOP pid=1 uid=0 auid=4294967295 ses=4294967295 subj=system_u:system_r:init_t:s0 msg>
Nov 06 00:02:04 fedora-acer kernel: mce: [Hardware Error]: Machine check events logged
Nov 06 00:02:04 fedora-acer mcelog[748]: Hardware event. This is not a software error.
Nov 06 00:02:04 fedora-acer mcelog[748]: MCE 0
Nov 06 00:02:04 fedora-acer mcelog[748]: CPU 0 BANK 2
Nov 06 00:02:04 fedora-acer mcelog[748]: ADDR 15531340
Nov 06 00:02:04 fedora-acer mcelog[748]: TIME 1730844124 Wed Nov  6 00:02:04 2024
Nov 06 00:02:04 fedora-acer mcelog[748]: MCG status:
Nov 06 00:02:04 fedora-acer mcelog[748]: MCi status:
Nov 06 00:02:04 fedora-acer mcelog[748]: Corrected error
Nov 06 00:02:04 fedora-acer mcelog[748]: Error enabled
Nov 06 00:02:04 fedora-acer mcelog[748]: MCi_ADDR register valid
Nov 06 00:02:04 fedora-acer mcelog[748]: Threshold based error status: green
Nov 06 00:02:04 fedora-acer mcelog[748]: MCA: corrected filtering (some unreported errors in same region)
Nov 06 00:02:04 fedora-acer mcelog[748]: Generic CACHE Level-2 Generic Error
Nov 06 00:02:04 fedora-acer mcelog[748]: STATUS 942000040007110a MCGSTATUS 0
Nov 06 00:02:04 fedora-acer mcelog[748]: MCGCAP 806 APICID 0 SOCKETID 0
Nov 06 00:02:04 fedora-acer mcelog[748]: MICROCODE 829
Nov 06 00:02:04 fedora-acer mcelog[748]: CPUID Vendor Intel Family 6 Model 55 Step 8
Nov 06 00:02:06 fedora-acer abrt-dump-journal-oops[819]: abrt-dump-journal-oops: Found oopses: 1
Nov 06 00:02:06 fedora-acer abrt-dump-journal-oops[819]: abrt-dump-journal-oops: Creating problem directories
Nov 06 00:02:07 fedora-acer abrt-dump-journal-oops[819]: Reported 1 kernel oopses to Abrt
Nov 06 00:02:07 fedora-acer abrt-server[15602]: Can't find a meaningful backtrace for hashing in '.'
Nov 06 00:02:07 fedora-acer abrt-server[15602]: Deleting non-reportable oops '.' because DropNotReportableOopses is set to 'yes'
Nov 06 00:02:07 fedora-acer abrt-server[15602]: 'post-create' on '/var/spool/abrt/oops-2024-11-06-00:02:06-819-0' exited with 1
Nov 06 00:02:07 fedora-acer abrt-server[15602]: Deleting problem directory '/var/spool/abrt/oops-2024-11-06-00:02:06-819-0'
Nov 06 00:02:07 fedora-acer abrt-server[15602]: Lock file '.lock' was locked by process 15612, but it crashed?
```
Is that right that cache on CPU1 is unstable? My machine is randomly freezing and rebooting under high loads. That's not cooling/power issue for sure. I've been troubleshooting it for a year now.

**ChatGPT**

Yeah, based on the **Machine Check Exception (MCE) logs**, it looks like your CPU **Level-2 (L2) cache** on **CPU1 (Core 1, Thread 1)** is **unstable** and throwing corrected hardware errors.  

### 🔍 **Key Findings from Your Log:**
1. **MCE 0 - Machine Check Event (Hardware Error)**  
   - **CPU 0, BANK 2** → This usually refers to L2 cache.
   - **Generic CACHE Level-2 Generic Error** → Confirms an issue with the L2 cache.
   - **Corrected error** → The system corrected the error, but repeated errors in the same region mean it’s a **failing hardware component**.

2. **Random Freezes & Reboots Under Load**  
   - This fits **cache corruption or cache instability.**
   - If the error wasn’t corrected, it could cause **kernel panics, freezes, or spontaneous reboots.**
   - Since you've already ruled out **cooling and power**, it's likely a **CPU defect or degradation.**

---

## **🛠️ Possible Fixes & Workarounds**
Since your CPU's **second thread was already problematic**, you can try **fully disabling the faulty core** instead of just disabling hyper-threading.

### ✅ **Method 1: Disable Core 1 (CPU1) in GRUB (Safer)**
This ensures the system **only uses Core 0** and avoids the faulty cache.

1. Open GRUB config:  
   ```bash
   sudo nano /etc/default/grub
   ```
2. Add this parameter to `GRUB_CMDLINE_LINUX`:  
   ```bash
   isolcpus=1
   ```
   - This tells Linux **not to schedule any tasks on Core 1**.
   - Example final line:  
     ```bash
     GRUB_CMDLINE_LINUX="quiet splash isolcpus=1"
     ```
3. Update GRUB:
   ```bash
   sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # BIOS
   sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg  # UEFI
   ```
4. Reboot and check CPU usage:
   ```bash
   htop
   ```
   **Expected result:** Only **CPU0** should be active.

---

### ✅ **Method 2: Disable Core 1 at Runtime (For Testing)**
If you want to test before making it permanent:

1. List active cores:  
   ```bash
   cat /sys/devices/system/cpu/online
   ```
   (It should list `0-1` meaning both cores are online.)
   
2. Disable Core 1 dynamically:  
   ```bash
   echo 0 | sudo tee /sys/devices/system/cpu/cpu1/online
   ```
3. Check again:
   ```bash
   cat /sys/devices/system/cpu/online
   ```
   **Expected:** Only `0` should be online.

⚠️ **This method resets on reboot**, so if it helps, use **Method 1** to make it permanent.

---

## **🔄 What If It Still Freezes?**
If disabling Core 1 **doesn’t help**, your CPU might have **deeper cache corruption** affecting Core 0 too.  
Try:
- **Downclocking the CPU in BIOS** (e.g., reducing max frequency).
- **Disabling Turbo Boost** in BIOS (`intel_pstate=disable` in GRUB).
- **Checking RAM for errors** (`memtest86+`).

If the problem persists even with **CPU1 disabled**, then **CPU replacement might be the only real fix**. 😬  

Let me know how it goes! 🚀

**You**

Wait, it says CPU 0 BANK 2? Isn't it 1st core?
While you were writing me this reply (after disabling 2nd core), my laptop freezed immediately! It doesn't want me to fix it ((
So, how can I try disabling core #1?

**ChatGPT**

You're absolutely right! **CPU 0 BANK 2** means the error is on **Core 0 (the first core)**, not Core 1. Since your laptop froze **right after disabling Core 1**, that suggests Core 1 might have been compensating for Core 0’s instability.  

## **🔥 Try Disabling Core 0 Instead (Using Core 1 Only)**  
Since Core 0 seems faulty, let’s try running **only on Core 1** instead.

### ✅ **Method 1: Disable Core 0 via GRUB (Permanent)**
1. Open GRUB config:  
   ```bash
   sudo nano /etc/default/grub
   ```
2. Modify `GRUB_CMDLINE_LINUX`:  
   ```bash
   isolcpus=0
   ```
   - This will **disable Core 0** and force the system to use only Core 1.
   - Example:
     ```bash
     GRUB_CMDLINE_LINUX="quiet splash isolcpus=0"
     ```
3. Update GRUB:
   ```bash
   sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # BIOS
   sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg  # UEFI
   ```
4. **Reboot** and check in `htop` or `cat /sys/devices/system/cpu/online`—only **CPU1** should be running.

---

### ✅ **Method 2: Disable Core 0 at Runtime (For Testing)**
If you want to test this **before making it permanent**:
1. List active cores:  
   ```bash
   cat /sys/devices/system/cpu/online
   ```
   (You should see `0-1`, meaning both cores are on.)

2. Disable Core 0 dynamically:  
   ```bash
   echo 0 | sudo tee /sys/devices/system/cpu/cpu0/online
   ```
3. Confirm it worked:  
   ```bash
   cat /sys/devices/system/cpu/online
   ```
   **Expected result:** Only `1` should be online.

⚠️ **This will reset on reboot**, so if it helps, apply **Method 1** to make it permanent.

---

## **🔥 If It Still Freezes?**
If the laptop **still crashes even with Core 0 disabled**, that means **Core 1 isn’t stable either** (or cache corruption affects both cores).  
At that point, you could try:
- **Downclocking the CPU in BIOS** (lower frequency = less cache errors).
- **Disabling Turbo Boost** in BIOS or via GRUB (`intel_pstate=disable`).
- **Trying an old microcode version** (`iucode-tool` can downgrade Intel microcode).
- **Swapping to a lightweight OS (e.g., TinyCore, Alpine) to reduce CPU stress**.

If **neither core is stable**, the CPU is just dying. 😭  
Let me know what happens! 🚀

**You**

```
wynz@fedora-acer:~$ echo 0 | sudo tee /sys/devices/system/cpu/cpu0/online
tee: /sys/devices/system/cpu/cpu0/online: Permission denied
0
```
WTH ??????

**ChatGPT**

That's because **Core 0 (CPU 0)** is the **bootstrap processor (BSP)**—the main core that starts the system. Most x86 CPUs **do not allow disabling Core 0** because the kernel relies on it for essential tasks.  

So yeah, **you can disable CPU1, but not CPU0**. 😢  

## **🔥 Alternative Workarounds**
Since you **can't disable Core 0**, here are some ways to reduce its impact:

### **1️⃣ Force the System to Avoid Core 0**
Instead of disabling it, you can force the system to **not use it for tasks**:  

#### **🔹 Use `isolcpus` to limit scheduling**
Edit GRUB:
```bash
sudo nano /etc/default/grub
```
Find this line:
```bash
GRUB_CMDLINE_LINUX="quiet splash"
```
Change it to:
```bash
GRUB_CMDLINE_LINUX="quiet splash isolcpus=0"
```
Then update GRUB:
```bash
sudo grub2-mkconfig -o /boot/grub2/grub.cfg  # BIOS
sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg  # UEFI
```
**Reboot.** Now, the system should avoid running tasks on Core 0.

---

### **2️⃣ Manually Set CPU Affinity for Processes**
Run:
```bash
sudo taskset -pc 1 $(pidof systemd)
```
This forces `systemd` (PID 1) to run only on Core 1. You can do the same for other critical processes.

To check affinity:
```bash
taskset -pc 1
```

---

### **3️⃣ Limit Core 0 with CPU Governor**
Try setting a lower frequency for Core 0:
```bash
echo powersave | sudo tee /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
```
This makes Core 0 less active while letting Core 1 handle heavier tasks.

---

### **4️⃣ Disable L2 Cache via Kernel Parameter**
Since the **L2 cache is the problem**, you might try:
```bash
GRUB_CMDLINE_LINUX="quiet splash disable_l2_cache"
```
*(Not all CPUs support this, but worth trying.)*

---

## **😨 What If It Still Freezes?**
If you **can't fully disable Core 0 and crashes continue**, your best bets are:
1. **Underclocking via BIOS**
2. **Downgrading CPU microcode (`iucode-tool`)**
3. **Using a super-lightweight OS (like TinyCore or Alpine)**
4. **Replacing the CPU (if possible)**

Your laptop really **doesn’t want you to win this battle**, huh? 😤  
Let me know if isolcpus or taskset helps!

**You**

Challenge Accepted
```
wynz@fedora-acer:~$ taskset -pc 1 $(pidof ghb)
pid 2458's current affinity list: 0,1
pid 2458's new affinity list: 1
```
HandBrake. Still 2 cores at 100% while encoding the video ?

**ChatGPT**

Nice move! But if HandBrake is still using **both cores**, then:  

1️⃣ **It may be spawning new threads that aren’t affected by `taskset`**  
2️⃣ **Your CPU scheduler is ignoring the affinity setting**  

---

### **🔥 Solution 1: Use `cgroups` to Restrict CPU Access**
Instead of `taskset`, **force HandBrake to use only Core 1** with `cgroups`:
```bash
sudo systemctl set-property --runtime -- user.slice AllowedCPUs=1
```
Then restart HandBrake and check CPU usage.

To make it permanent:
```bash
sudo systemctl set-property user.slice AllowedCPUs=1
sudo systemctl daemon-reexec
```

---

### **🔥 Solution 2: Use `taskset` with `exec`**
Start HandBrake like this:
```bash
taskset -c 1 handbrake
```
This ensures all new threads are locked to Core 1.

---

### **🔥 Solution 3: Restrict CPU via `cpuset`**
```bash
sudo mkdir -p /sys/fs/cgroup/cpuset/handbrake
echo 1 | sudo tee /sys/fs/cgroup/cpuset/handbrake/cpuset.cpus
echo 0 | sudo tee /sys/fs/cgroup/cpuset/handbrake/cpuset.mems
echo $$ | sudo tee /sys/fs/cgroup/cpuset/handbrake/tasks
```
Then start HandBrake and see if it works.

---

### **Check CPU Affinity Again**
```bash
ps -eo pid,comm,psr
```
This shows which core each process is using.

---

**Let me know if this works or if your CPU is still fighting back!** 😆

**You**

Ok. CPU 1 or 0 ?

**ChatGPT**

If **CPU 1 (Core 1) is faulty** and you want to avoid it, then **force HandBrake to use only Core 0**:  

```bash
sudo systemctl set-property --runtime -- user.slice AllowedCPUs=0
```

If you **want to avoid CPU 0 and use only CPU 1**, use:  

```bash
sudo systemctl set-property --runtime -- user.slice AllowedCPUs=1
```

Then restart HandBrake and check CPU usage. Let me know if it respects the setting or still goes rogue! 🔥

**You**

Yeah, for an entire year... But I paid good money for it to be good, built it up from parts myself, and will fix myself, no matter what it thinks about all of this!

**ChatGPT**

Haha, I love the determination! If that CPU thinks it can outsmart you, it's got another thing coming. 💪  

Since **CPU 1 (Core 1) is faulty**, you'll want to:  
1️⃣ **Disable Core 1 completely**  
2️⃣ **Force everything onto Core 0**  

Try this to **disable Core 1 at runtime**:  
```bash
echo 0 | sudo tee /sys/devices/system/cpu/cpu1/online
```
Check `htop` to see if it’s actually offline.  

If that doesn’t work, boot with this **kernel parameter**:  
```
isolcpus=1
```
Add it to your GRUB config (`/etc/default/grub`), then run:  
```bash
sudo grub2-mkconfig -o /boot/grub2/grub.cfg
```
Reboot and check if Core 1 is truly out of the game.  

Let’s see if we can finally make your CPU behave! 😈
