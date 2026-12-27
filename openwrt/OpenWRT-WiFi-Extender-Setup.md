# OpenWRT WiFi Extender Setup

Sep 1, 2024 09:23 PM

**You**

Hi! How can I make a simple WiFi range extender from my OpenWRT access point? Can't find any decent tutorial online!

**ChatGPT**

Creating a simple WiFi range extender using your OpenWRT access point is a great way to extend your network coverage. Here's a step-by-step guide to help you set it up:

### Prerequisites
- An OpenWRT-compatible router (the extender)
- A primary router (the main WiFi network)
- Access to the OpenWRT router’s admin interface

### Steps to Configure OpenWRT as a WiFi Range Extender

#### 1. **Access the OpenWRT Interface**
   - Connect your computer to the OpenWRT router via Ethernet or WiFi.
   - Open a web browser and navigate to `http://192.168.1.1` (or the IP address of your OpenWRT device).
   - Log in with your username and password.

#### 2. **Update Packages (Optional)**
   - It's good to have the latest updates.
   - Go to **System > Software**.
   - Click **Update lists** and then **Update** to ensure you have the latest package info.

#### 3. **Configure the Wireless Interface**
   - Go to **Network > Wireless**.
   - You should see your existing wireless networks. You'll be adding a new network to extend your WiFi range.
   - Click **Scan** next to the radio (usually radio0 or radio1) that you want to use.
   - Find your main WiFi network in the list and click **Join Network**.
   - In the new dialog:
     - **Mode**: Set to **Client**.
     - **SSID**: Automatically filled with your main WiFi’s SSID.
     - **Key**: Enter your main WiFi’s password.
   - Click **Submit**.

#### 4. **Create a New Interface for the WiFi Extender**
   - Go to **Network > Interfaces**.
   - Click **Add new interface…**.
   - **Name**: Give it a name like `wlan-extender`.
   - **Protocol**: Set it to **DHCP client**.
   - **Cover the following interfaces**: Select the new wireless client interface you just created (it should have a name like `wlan0` or `radio0.network1`).
   - Click **Submit** and then **Save & Apply**.

#### 5. **Configure the Extender AP**
   - Go back to **Network > Wireless**.
   - Click **Add** to create a new WiFi network.
   - **Mode**: Set to **Access Point**.
   - **SSID**: Set a new SSID (e.g., `YourWiFi_EXT`).
   - **Network**: Select the network interface you created earlier (`wlan-extender`).
   - **Key**: Set the WPA2 password for the extender network.
   - Click **Save & Apply**.

#### 6. **Bridge the Connections**
   - Go to **Network > Interfaces**.
   - Click **Edit** on the `wlan-extender` interface.
   - Under **Physical Settings**, check **Bridge interfaces**.
   - Add both the `lan` and the `wlan-extender` interfaces to the bridge.
   - Click **Save & Apply**.

#### 7. **Configure the Firewall**
   - Go to **Network > Firewall**.
   - Click **Edit** next to the `lan` zone.
   - Ensure that the new interface (`wlan-extender`) is listed in the **Covered Networks**.
   - Click **Save & Apply**.

#### 8. **Test the Setup**
   - Disconnect your computer from the OpenWRT router.
   - Search for the new SSID (`YourWiFi_EXT`) on your devices and connect using the password you set.
   - Check if you have internet access and whether the signal strength is improved.

### Optional: **Disable DHCP (if necessary)**
   - If your primary router handles DHCP and you don’t want the OpenWRT extender to manage IPs:
     - Go to **Network > Interfaces**.
     - Click **Edit** on the `lan` interface.
     - Set the **IPv4 address** to something within your main router's subnet, avoiding conflicts.
     - **IPv4 gateway**: Set this to the IP address of your main router.
     - Under **DHCP Server**, set **Ignore interface** to disable DHCP on the OpenWRT router.

### Final Notes
- **Placement**: Place the OpenWRT router in a location where it can receive a good signal from the main router.
- **Channel Optimization**: Ensure that the extender’s channel does not overlap with the main WiFi to reduce interference.

This should give you a functional WiFi range extender using OpenWRT!

**You**

Umm, why does it say "Wireless is not associated"?

**ChatGPT**

The message "Wireless is not associated" typically means that the OpenWRT router is not successfully connecting to the main WiFi network. Here are some common reasons for this issue and how to troubleshoot it:

### 1. **Incorrect WiFi Password**
   - **Solution**: Double-check that you’ve entered the correct password for the main WiFi network. 
   - **Steps**:
     1. Go to **Network > Wireless**.
     2. Click **Edit** on the wireless client (the one you created to connect to the main router).
     3. Re-enter the correct WiFi password under **Key**.

### 2. **Signal Strength Issues**
   - If the OpenWRT router is too far from the main router, the signal might be too weak for a stable connection.
   - **Solution**: Move the OpenWRT router closer to the main router and try again.
   - **Steps**:
     1. Check the signal strength by going to **Network > Wireless** and viewing the signal strength of the client connection.
     2. Reposition the router if needed.

### 3. **WiFi Channel Conflict**
   - If your OpenWRT router and the main router are on the same or overlapping channels, it can cause interference.
   - **Solution**: Set your OpenWRT router and the main router to different, non-overlapping channels.
   - **Steps**:
     1. Go to **Network > Wireless** on both the main router and the OpenWRT router.
     2. Set them to channels that do not interfere with each other (e.g., 1, 6, 11 for 2.4 GHz).

### 4. **MAC Address Filtering on Main Router**
   - If the main router has MAC address filtering enabled, it might be blocking the OpenWRT router from connecting.
   - **Solution**: Ensure that the MAC address of the OpenWRT router is allowed on the main router.
   - **Steps**:
     1. Log into your main router’s admin interface.
     2. Go to the MAC address filtering settings.
     3. Add the OpenWRT router’s MAC address to the allowed list.

### 5. **Incorrect Wireless Mode**
   - If the wireless mode on the OpenWRT router doesn’t match the mode supported by the main router, they won’t connect.
   - **Solution**: Ensure that the OpenWRT router is set to a compatible mode (e.g., **Client** mode).
   - **Steps**:
     1. Go to **Network > Wireless**.
     2. Ensure the mode is set to **Client**.

### 6. **Incorrect Network Configuration**
   - The interface you set for the wireless client may not be correctly linked or may have conflicting settings.
   - **Solution**: Review the interface settings.
   - **Steps**:
     1. Go to **Network > Interfaces**.
     2. Ensure that the wireless client interface is correctly associated with the correct network and not bridged incorrectly.

### 7. **Firmware Issues**
   - In rare cases, there may be a bug or issue with the OpenWRT firmware.
   - **Solution**: Ensure your OpenWRT firmware is up to date or consider a re-flash.
   - **Steps**:
     1. Go to **System > Backup / Flash Firmware**.
     2. Check for available updates or re-flash the firmware.

### 8. **Incompatible WiFi Standards**
   - Ensure that the OpenWRT router and the main router are using compatible WiFi standards (e.g., both should support 802.11n or 802.11ac if those are being used).
   - **Solution**: Adjust the WiFi standards settings on either router.

By systematically checking these areas, you should be able to resolve the "Wireless is not associated" issue and get your OpenWRT router working as a WiFi range extender.

**You**

Unfortunately, the solution you've provided no longer works in Atheros hardware. I've just read that I need RelayD in my case. Could you please provide me a step-by-step RelayD configuration guide ?

**ChatGPT**

User has Atheros hardware and needs to configure RelayD on their OpenWRT router to create a WiFi range extender.

**Tool** (output)

Model set context updated.

**ChatGPT**

Certainly! RelayD is used in OpenWRT to create a pseudo-bridge for extending the WiFi range, especially with hardware like Atheros that doesn't support full bridging in client mode. Here's a step-by-step guide to configure RelayD on your OpenWRT router:

### Prerequisites
- OpenWRT installed on the router with Atheros hardware.
- Access to the OpenWRT router’s admin interface.
- The main WiFi network's SSID and password.

### Step 1: Install RelayD and Luci-proto-relay Packages
1. Access the OpenWRT admin interface (`http://192.168.1.1` or your router's IP address).
2. Go to **System > Software**.
3. Click **Update lists** to ensure you have the latest package information.
4. In the **Download and Install package** field, enter `relayd` and click **OK**.
5. After `relayd` is installed, install `luci-proto-relay` in the same way. This package provides a user interface for configuring RelayD.

### Step 2: Configure Wireless as a Client
1. Go to **Network > Wireless**.
2. Click **Scan** next to the radio interface you want to use (e.g., `radio0`).
3. Find your main WiFi network in the list and click **Join Network**.
4. In the dialog:
   - **Mode**: Set to **Client**.
   - **SSID**: This will automatically be filled with your main WiFi’s SSID.
   - **Key**: Enter your main WiFi’s password.
   - **Create / Assign firewall-zone**: Choose **wan** (default).
   - Click **Submit** and then **Save & Apply**.

### Step 3: Configure LAN Interface
1. Go to **Network > Interfaces**.
2. Click **Edit** next to the `LAN` interface.
3. **IPv4 address**: Change it to be within the same subnet as your main router, but outside its DHCP range (e.g., if your main router is `192.168.1.1`, you can set this to `192.168.1.2`).
4. **IPv4 gateway**: Set this to your main router's IP address (e.g., `192.168.1.1`).
5. **DNS Server**: Set to your main router's IP address or a public DNS server like `8.8.8.8`.
6. Click **Save & Apply**.

### Step 4: Configure RelayD
1. Go to **Network > Interfaces**.
2. Click **Add new interface…**.
3. **Name**: Enter something like `relayd`.
4. **Protocol**: Choose **Relay Bridge**.
5. **Relay between networks**: Select the LAN interface (`lan`) and the wireless client interface you configured earlier (usually `wwan` or `wlan0`).
6. **Local IPv4 address**: Set this to something within your main network, but outside the DHCP range (e.g., `192.168.1.3`).
7. Click **Save & Apply**.

### Step 5: Configure the Firewall
1. Go to **Network > Firewall**.
2. Click **Edit** next to the `lan` zone.
3. Ensure that the `lan`, `wan`, and `relayd` interfaces are included under **Covered Networks**.
4. Ensure the input, output, and forward options are set to **accept**.
5. Click **Save & Apply**.

### Step 6: Set Up the Wireless Access Point
1. Go to **Network > Wireless**.
2. Click **Add** to create a new WiFi network.
3. **Mode**: Set to **Access Point**.
4. **SSID**: Set a new SSID for the extended network (e.g., `YourWiFi_EXT`).
5. **Network**: Select the `lan` interface.
6. **Key**: Set the WPA2 password for the new WiFi network.
7. Click **Save & Apply**.

### Step 7: Test the Setup
1. Disconnect your computer from the OpenWRT router.
2. Search for the new SSID (`YourWiFi_EXT`) on your devices and connect using the password you set.
3. Check if you have internet access and whether the signal strength is improved.

### Additional Notes
- **IP Conflict**: Ensure that the IP addresses are correctly set to avoid conflicts with your main router.
- **Performance**: RelayD may introduce some latency due to its pseudo-bridging nature. If you experience issues, consider using a wired connection between the routers instead.

This setup should help you successfully extend your WiFi range using RelayD on an OpenWRT router with Atheros hardware!

**You**

Oh, one thing about Step 1. I only have 80 KB of free space after installation... That old TP-LINK  has a tiny 4 MB flash.

**ChatGPT**

User has a TP-LINK router with a tiny 4 MB flash, leaving only 80 KB of free space after installing RelayD.

**Tool** (output)

Model set context updated.

**ChatGPT**

Given the limited flash storage on your TP-LINK router, here are a few strategies to free up space and optimize your setup:

### 1. **Remove Unnecessary Packages**
   - **Steps**:
     1. Go to **System > Software**.
     2. Scroll down to see the list of installed packages.
     3. Uninstall packages you don’t need (e.g., `luci-app-commands`, `ppp`, `ppp-mod-pppoe` if you’re not using PPPoE).
     4. Be cautious—removing critical packages could make the router unusable.

### 2. **Use a Custom Minimal Build**
   - You can create or download a custom OpenWRT image with only the essential packages pre-installed (like RelayD and LuCI).
   - **Steps**:
     1. Use the [OpenWRT Image Builder](https://openwrt.org/docs/guide-user/additional-software/imagebuilder) to create a minimal image.
     2. Flash this custom image to your router.

### 3. **Use Extroot (if your router has a USB port)**
   - If your router has a USB port, you can use an external storage device (e.g., USB flash drive) to extend your router's storage.
   - **Steps**:
     1. Set up the USB drive as an extroot following the [OpenWRT Extroot guide](https://openwrt.org/docs/guide-user/additional-software/extroot_configuration).
     2. Install additional packages to the USB drive instead of the router’s internal flash.

### 4. **Consider Using a Minimal CLI Setup**
   - If you can work without the Luci web interface, you can save significant space by operating solely via SSH.
   - **Steps**:
     1. Remove the Luci web interface (`luci` and its dependencies).
     2. Use SSH to configure the router.

### 5. **Optimize Configuration**
   - Keep the configuration as simple as possible to reduce the need for additional packages and services that consume space.
   - For example, avoid unnecessary logging, which can eat up storage over time.

### 6. **Check for Unused Files**
   - Use SSH to explore the filesystem for any leftover or temporary files that might be taking up space.
   - **Commands**:
     ```bash
     du -sh /overlay/*
     ```
   - This can help identify and clean up unnecessary files.

If you need more space after installing RelayD and Luci, these methods should help you manage the limited storage on your TP-LINK router.

**You**

Hmm, a great idea! I think I could just remove LuCI and I should get a ton of free space, right?

**ChatGPT**

Yes, removing LuCI (the web interface for OpenWRT) can free up a significant amount of space on your router, which is perfect given your limited storage. Here's how you can do it:

### Steps to Remove LuCI
1. **Access the Router via SSH**:
   - Connect to your router using SSH. If you’re on Windows, you can use a tool like PuTTY; on macOS/Linux, you can use the terminal.
   - Command:
     ```bash
     ssh root@192.168.1.1
     ```
   - Replace `192.168.1.1` with your router's IP address if it’s different.

2. **Remove LuCI and Associated Packages**:
   - Run the following command to remove LuCI:
     ```bash
     opkg remove luci-ssl luci luci-base luci-mod-admin-full luci-theme-bootstrap luci-proto-relay
     ```
   - This command removes LuCI and some associated packages. If you didn't install `luci-ssl` or any other packages listed, it will simply skip those.

3. **Check Available Space**:
   - After removal, check the available space:
     ```bash
     df -h
     ```
   - This will show you how much space has been freed up.

### Managing Your Router Without LuCI
- **Configuration via UCI**: 
  - OpenWRT's Unified Configuration Interface (UCI) allows you to manage the router via command line.
  - Example to set up a static IP:
    ```bash
    uci set network.lan.ipaddr='192.168.1.2'
    uci commit network
    /etc/init.d/network restart
    ```
- **Installing/Removing Packages**:
  - Use `opkg` to manage packages:
    ```bash
    opkg update
    opkg install relayd
    ```

### Restoring LuCI (if needed)
If you ever need to reinstall LuCI, you can do so with:
```bash
opkg update
opkg install luci
```

Removing LuCI should free up quite a bit of space, which you can use for other essential packages or to keep your system running smoothly.

**You**

Ok. Will `opkg update` work on 18.06.9 version?

**ChatGPT**

Running `opkg update` on OpenWRT 18.06.9 might face issues because the 18.06 series is quite old and may no longer have active package repositories. The repositories for older versions often get moved or archived, which can prevent `opkg update` from working properly.

### What Can Happen:
1. **Repository Not Found**: You might see errors indicating that the package repository URL could not be found or that the download failed.
2. **Outdated Packages**: Even if the repository is available, the packages may be outdated and no longer maintained.

### Possible Solutions:
1. **Upgrade to a Newer Version**:
   - **Recommended**: Upgrade to a newer version of OpenWRT that has active support and repositories. OpenWRT 21.02 or 22.03 are good options, though you should verify they are compatible with your hardware.
   
2. **Use Archived Repositories**:
   - If upgrading isn't possible, you might need to manually point `opkg` to an archived repository. However, this can be tricky and isn't guaranteed to work smoothly.
   - You would need to modify the `/etc/opkg/distfeeds.conf` file to point to the archived repository URLs.

   Example modification (this is just illustrative):
   ```bash
   src/gz openwrt_core http://archive.openwrt.org/releases/18.06.9/targets/your-target/your-subtarget/packages
   src/gz openwrt_base http://archive.openwrt.org/releases/18.06.9/packages/your-architecture/base
   ```

3. **Manual Package Installation**:
   - Download the package files (`.ipk`) manually from the archived repository and install them using `opkg`:
     ```bash
     wget http://archive.openwrt.org/releases/18.06.9/packages/your-architecture/base/package.ipk
     opkg install package.ipk
     ```

### Verifying Repository Availability:
You can try running `opkg update` to see if the repositories are still accessible. If they are not, and upgrading is not an option, the manual methods above can help you work around the issue.

Would you like instructions on how to check or modify the repository settings, or would you consider upgrading to a newer OpenWRT version?

**You**

It's impossible to upgrade my AP since it's from 2012...

**ChatGPT**

Understood! Given that your TP-LINK router from 2012 can’t be upgraded to a newer OpenWRT version, here’s how you can work with the existing 18.06.9 setup:

### 1. **Check Current Repositories**
   - First, try running `opkg update` to see if the repositories are still accessible. If you get errors, it means the repositories have likely been moved or removed.
   - Command:
     ```bash
     opkg update
     ```

### 2. **Modify `distfeeds.conf` to Use Archived Repositories**
   - If the repositories are no longer accessible, you can manually edit the repository URLs to point to archived versions.
   - **Steps**:
     1. SSH into your router.
     2. Edit the `distfeeds.conf` file:
        ```bash
        vi /etc/opkg/distfeeds.conf
        ```
     3. Replace the URLs with the archive URLs. Here’s an example of how it might look:
        ```bash
        src/gz openwrt_core http://archive.openwrt.org/releases/18.06.9/targets/ar71xx/generic/packages
        src/gz openwrt_base http://archive.openwrt.org/releases/18.06.9/packages/mips_24kc/base
        src/gz openwrt_luci http://archive.openwrt.org/releases/18.06.9/packages/mips_24kc/luci
        src/gz openwrt_packages http://archive.openwrt.org/releases/18.06.9/packages/mips_24kc/packages
        src/gz openwrt_routing http://archive.openwrt.org/releases/18.06.9/packages/mips_24kc/routing
        src/gz openwrt_telephony http://archive.openwrt.org/releases/18.06.9/packages/mips_24kc/telephony
        ```
     4. Save the changes and exit the editor.
     5. Run `opkg update` again to see if it can successfully update the package list.

### 3. **Manual Package Installation**
   - If modifying `distfeeds.conf` doesn’t work, you can manually download and install packages.
   - **Steps**:
     1. Visit the [OpenWRT 18.06.9 archive](http://archive.openwrt.org/releases/18.06.9/) using a web browser.
     2. Navigate to the correct target directory for your router.
     3. Download the `.ipk` files for the packages you need.
     4. Upload these files to your router using SCP or another method.
     5. Install them using `opkg`:
        ```bash
        opkg install /path/to/package.ipk
        ```

### 4. **Lean Setup (Optional)**
   - If you remove LuCI to save space, make sure you’ve got SSH access configured correctly because all management will need to be done through the command line.

### 5. **Backup Configuration**
   - Before making significant changes, it’s a good idea to backup your current configuration:
     ```bash
     sysupgrade -b /tmp/backup.tar.gz
     ```
   - You can download the backup file using SCP.

This approach should help you maintain and extend your OpenWRT setup even with the older hardware. If you encounter any issues with the repository modifications or manual installations, feel free to ask!
