# Fedora systemd service unit

Nov 14, 2024 01:39 AM

**You**

Could you briefly make a systemd service unit with following parameters to use in Fedora? The code snippet is from NixOS:
```
systemd.user.services.mpris-proxy = {
    description = "Mpris proxy";
    after = [ "network.target" "sound.target" ];
    wantedBy = [ "default.target" ];
    serviceConfig.ExecStart = "${pkgs.bluez}/bin/mpris-proxy";
};
```

**ChatGPT**

Here's the equivalent `systemd` unit file for Fedora with the same parameters:

```ini
[Unit]
Description=Mpris proxy
After=network.target sound.target

[Service]
ExecStart=/usr/bin/mpris-proxy

[Install]
WantedBy=default.target
```

### Instructions
1. Save this file as `~/.config/systemd/user/mpris-proxy.service`.
2. Reload the systemd user daemon with:
   ```bash
   systemctl --user daemon-reload
   ```
3. Enable and start the service with:
   ```bash
   systemctl --user enable mpris-proxy.service
   systemctl --user start mpris-proxy.service
   ```

This should set up the service to start after network and sound targets and be active by default on user login.

**You**

Great! Now my Bluetooth headset buttons work properly 👍

**ChatGPT**

User's Bluetooth headset buttons work properly after setting up the `mpris-proxy` systemd service in Fedora.

**Tool** (output)

Model set context updated.

**ChatGPT**

Awesome! Glad to hear it's working perfectly for your Bluetooth headset! 👍 Let me know if you need any further tweaks or setups.
