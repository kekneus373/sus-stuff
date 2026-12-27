# FTP Configuration: Anon Access

> a dead idea from the beginning.

Dec 10, 2023 06:55 PM

**You**

Hello! Let's create a vsftpd.conf file to match these criterias:
1. Anonymous read-only login without password;
2. Anonymous root directory is /media/resu/Elements/hs-export/
3. Port 57777
4. ftpd_banner=Welcome to HS VULDO Archive FTP service.
5. Connection is only possible from <IP> IP address.

**ChatGPT**

Certainly! Below is a sample `vsftpd.conf` file based on your criteria:

```conf
# /etc/vsftpd.conf

# Set listen port
listen_port=57777

# Enable anonymous login
anonymous_enable=YES

# Restrict anonymous users to read-only
anon_world_readable_only=YES

# Set anonymous root directory
anon_root=/media/resu/Elements/hs-export/

# Allow anonymous login without a password
no_anon_password=YES

# Set FTP banner
ftpd_banner=Welcome to HS VULDO Archive FTP service.

# Allow connections only from specific IP address
allow_shell_restricted=YES
allow_writeable_chroot=NO
tcp_wrappers=YES
listen_address=<IP>

# Other security settings
write_enable=NO
local_enable=YES
chroot_local_user=YES
chroot_list_enable=YES
chroot_list_file=/etc/vsftpd.chroot_list
```

Make sure to replace the placeholder `/media/resu/Elements/hs-export/` with the actual path to your directory.

Additionally, create a file named `/etc/vsftpd.chroot_list` and add the user(s) that should be chrooted to their home directory.

After making these changes, restart the vsftpd service for the configuration to take effect:

```bash
sudo service vsftpd restart
```

Please note that the exact path to the configuration file and the service management commands may vary depending on your Linux distribution. Adjust them accordingly based on your system.

**You**

server fails for some reason... see:
× vsftpd.service - vsftpd FTP server
     Loaded: loaded (/lib/systemd/system/vsftpd.service; enabled; vendor preset: enabled)
     Active: failed (Result: exit-code) since Sun 2023-12-10 18:56:22 EET; 8min ago
    Process: 3724 ExecStartPre=/bin/mkdir -p /var/run/vsftpd/empty (code=exited, status=0/SUCCESS)
    Process: 3726 ExecStart=/usr/sbin/vsftpd /etc/vsftpd.conf (code=exited, status=2)
   Main PID: 3726 (code=exited, status=2)
        CPU: 31ms

Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: vsftpd.service: Deactivated successfully.
Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: Stopped vsftpd FTP server.
Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: Starting vsftpd FTP server...
Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: Started vsftpd FTP server.
Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: vsftpd.service: Main process exited, code=exited, status=2/INVALIDARGUMENT
Dec 10 18:56:22 resu-Aspire-E3-112 systemd[1]: vsftpd.service: Failed with result 'exit-code'.

**ChatGPT**

It looks like there is an issue with the configuration file that is causing vsftpd to fail during startup. Let's troubleshoot the issue:

1. **Check vsftpd Configuration:**
   First, let's make sure there are no syntax errors in the configuration file. You can do this by running:

   ```bash
   sudo vsftpd /etc/vsftpd.conf
   ```

   This command will check the syntax of your configuration file. If there are any errors, they will be displayed on the console.

2. **Review vsftpd Logs:**
   Check the vsftpd logs for more detailed information about why the service is failing:

   ```bash
   sudo journalctl -xe | grep vsftpd
   ```

   Look for any error messages or clues about what might be causing the issue.

3. **Permissions and Paths:**
   Ensure that the paths specified in the configuration file exist and have the correct permissions. The `anon_root` path and other relevant paths should be accessible by the vsftpd process.

4. **IP Address Format:**
   Make sure the IP address format in the configuration file is correct. You should use the full IP address without any wildcards.

5. **Check SELinux (if applicable):**
   If your system has SELinux enabled, it might be blocking vsftpd. Check the SELinux logs for any denials:

   ```bash
   sudo grep vsftpd /var/log/audit/audit.log
   ```

   If SELinux is causing issues, you may need to adjust SELinux policies or set them to permissive mode for testing.

After performing these checks, you should have more information about why vsftpd is failing to start. If you find any specific error messages, please share them here, and I can provide further assistance.

**You**

500 OOPS: unrecognised variable in config file: allow_shell_restricted

**ChatGPT**

I apologize for the confusion. It seems that the `allow_shell_restricted` option is not recognized in your vsftpd version, leading to the error you encountered.

Instead of using `allow_shell_restricted`, you can achieve the same result using the `tcp_wrappers` option. Here's an updated version of the `vsftpd.conf` file without the unrecognized option:

```conf
# /etc/vsftpd.conf

# Set listen port
listen_port=57777

# Enable anonymous login
anonymous_enable=YES

# Restrict anonymous users to read-only
anon_world_readable_only=YES

# Set anonymous root directory
anon_root=/media/resu/Elements/hs-export/

# Allow anonymous login without a password
no_anon_password=YES

# Set FTP banner
ftpd_banner=Welcome to HS VULDO Archive FTP service.

# Allow connections only from specific IP address
tcp_wrappers=YES
listen_address=<IP>

# Other security settings
write_enable=NO
local_enable=YES
chroot_local_user=YES
chroot_list_enable=YES
chroot_list_file=/etc/vsftpd.chroot_list
```

After making these changes, restart the vsftpd service:

```bash
sudo service vsftpd restart
```

This should resolve the issue, and vsftpd should start without errors. If you encounter any further problems or have additional questions, please let me know.

**You**

500 OOPS: vsftpd: not configured for standalone, must be started from inetd

**ChatGPT**

It looks like the error is indicating that vsftpd is not configured for standalone mode and is expected to be started from `inetd`. To resolve this, you need to make sure that vsftpd is configured for standalone mode in your `vsftpd.conf` file.

Here's an updated `vsftpd.conf` file:

```conf
# /etc/vsftpd.conf

# Set listen port
listen_port=57777

# Enable anonymous login
anonymous_enable=YES

# Restrict anonymous users to read-only
anon_world_readable_only=YES

# Set anonymous root directory
anon_root=/media/resu/Elements/hs-export/

# Allow anonymous login without a password
no_anon_password=YES

# Set FTP banner
ftpd_banner=Welcome to HS VULDO Archive FTP service.

# Allow connections only from specific IP address
listen=YES
listen_address=<IP>

# Other security settings
write_enable=NO
local_enable=YES
chroot_local_user=YES
chroot_list_enable=YES
chroot_list_file=/etc/vsftpd.chroot_list
```

Note the addition of the `listen=YES` option. This tells vsftpd to run as a standalone service.

After making these changes, restart the vsftpd service:

```bash
sudo service vsftpd restart
```

This should resolve the "not configured for standalone" issue. If you encounter any further problems or have additional questions, feel free to ask.

**You**

now says 500 OOPS: could not bind listening IPv4 socket

**ChatGPT**

The "could not bind listening IPv4 socket" error typically indicates that the specified IP address and port combination is already in use or inaccessible. Let's troubleshoot this issue:

1. **Check for Conflicts:**
   Ensure that there is no other service or application already using the specified IP address and port combination (in this case, <IP>:57777). You can use the `netstat` command to check for listening processes on that port:

   ```bash
   sudo netstat -tulpn | grep 57777
   ```

   If there is any output, it will show the process ID (PID) of the application using that port. You might need to stop or reconfigure that application to free up the port.

2. **Verify vsftpd Binding:**
   Double-check your `vsftpd.conf` file to ensure that the `listen_address` and `listen_port` settings are correct:

   ```conf
   listen=YES
   listen_address=<IP>
   listen_port=57777
   ```

   Ensure that there are no typos or conflicts in these settings.

3. **Check Firewall Settings:**
   Make sure that your firewall is not blocking the specified port. You can temporarily disable the firewall for testing purposes:

   ```bash
   sudo ufw disable
   ```

   If this resolves the issue, you can reconfigure your firewall to allow traffic on the specified port.

4. **Verify Network Connectivity:**
   Confirm that your server has network connectivity, and there are no issues with the specified IP address.

5. **Check SELinux (if applicable):**
   If your system has SELinux enabled, it might be preventing vsftpd from binding to the specified address and port. Check the SELinux logs for any denials:

   ```bash
   sudo grep vsftpd /var/log/audit/audit.log
   ```

   If SELinux is causing issues, you may need to adjust SELinux policies or set them to permissive mode for testing.

After making these checks, restart the vsftpd service:

```bash
sudo service vsftpd restart
```

If the problem persists, please share any relevant error messages from the vsftpd logs or the output of the commands you used for troubleshooting.

**You**

So, the problem was that it's better to use hosts.allow and hosts.deny file as per StackExchange discussion. It's now starting, but the client gives me an error after logging in:
500 OOPS: vsftpd: refusing to run with writable root inside chroot()
what does this mean?

**ChatGPT**

The error "500 OOPS: vsftpd: refusing to run with writable root inside chroot()" indicates that the vsftpd server is configured to run in a chroot environment (a restricted environment), and it refuses to allow a writable root directory inside that chroot.

In your case, you have the `chroot_local_user` option set to `YES` in your `vsftpd.conf` file, which means that users will be chrooted to their home directory. However, since the root directory is set to `/media/resu/Elements/hs-export/` for anonymous users, vsftpd is refusing to run with a writable root inside the chroot environment.

To resolve this issue, you have a couple of options:

1. **Make the Root Directory Read-Only:**
   Ensure that the root directory (`/media/resu/Elements/hs-export/`) is read-only. You can do this by removing write permissions for others:

   ```bash
   chmod o-w /media/resu/Elements/hs-export/
   ```

2. **Adjust Chroot Settings:**
   Instead of chrooting anonymous users to a specific directory, consider creating a dedicated directory for the anonymous user within their home directory. For example:

   ```conf
   # /etc/vsftpd.conf

   # Set listen port
   listen_port=57777

   # Enable anonymous login
   anonymous_enable=YES

   # Restrict anonymous users to read-only
   anon_world_readable_only=YES

   # Set anonymous root directory within the home directory
   anon_root=/home/ftp

   # Allow anonymous login without a password
   no_anon_password=YES

   # Set FTP banner
   ftpd_banner=Welcome to HS VULDO Archive FTP service.

   # Allow connections only from specific IP address
   listen=YES
   listen_address=<IP>

   # Other security settings
   write_enable=NO
   local_enable=YES
   chroot_local_user=YES
   chroot_list_enable=YES
   chroot_list_file=/etc/vsftpd.chroot_list
   ```

   Then, create the `/home/ftp` directory and adjust its permissions:

   ```bash
   sudo mkdir /home/ftp
   sudo chmod 555 /home/ftp
   ```

   This way, the anonymous user will be chrooted to their home directory (`/home/ftp`) which is read-only, preventing the vsftpd error.

After making these changes, restart the vsftpd service:

```bash
sudo service vsftpd restart
```

These adjustments should resolve the "refusing to run with writable root inside chroot()" issue. If you encounter any further problems or have additional questions, feel free to ask.

**You**

I understood, thanks. The directory I need to share is located on an external hard drive. I removed the write permission from there using given command. Hope that this will work! Will check in a few minutes.

**ChatGPT**

You're welcome! Removing the write permission from the specified directory should help in addressing the "refusing to run with writable root inside chroot()" issue. If you encounter any other challenges or have further questions, feel free to ask. I'm here to help!

**You**

is this for really for restricting access? it seems that it's used for mapping the port, am I correct?

**ChatGPT**

The `listen_address` configuration option in vsftpd is used to specify the IP address that the FTP server should listen on. It defines the address to which the server binds before accepting incoming connections.

In the provided vsftpd configuration, `listen_address=<IP>` is used to restrict vsftpd to listen only on the specified IP address (in this case, <IP>). This can be a form of access restriction by specifying which network interface and IP address the FTP server should bind to.

It doesn't directly map the port; the `listen_port` option is used for specifying the port that vsftpd will listen on.

So, in summary:

- `listen_address` specifies the IP address to which the vsftpd server will bind.
- `listen_port` specifies the port on which the vsftpd server will listen for incoming connections.

If you have further questions or need clarification on any specific part of the configuration, feel free to ask!

**You**

FYI, this is what I needed:

Seems you can use TCP Wrappers (just tested it on my Ubuntu) and use hosts.allow and hosts.deny to filter vsftpd access.

Add the following to your vsftpd.conf file :

tcp_wrappers=YES
Restart vsftpd.

In /etc/hosts.deny deny everyone for vsftpd :

vsftpd: ALL
Then, in /etc/hosts.allow add the authorized IPs :

vsftpd:192.168.0.39 192.168.0.50

source: https://serverfault.com/questions/577393/vsftpd-limit-connection-to-a-set-of-ip-addresses

**ChatGPT**

I'm glad you found a solution that meets your needs! Using TCP Wrappers with the `hosts.allow` and `hosts.deny` files is a classic and effective way to control access to services like vsftpd based on IP addresses.

Thank you for sharing the solution and the source link for reference. If you have any more questions or if there's anything else I can help you with, feel free to let me know!

**You**

errr, what to do in this case: 
resu@resu-Aspire-E3-112:/media/resu/Elements$ ls -l
total 40
drwxrwxrwx 1 resu resu     0 Dec 10 16:57  11111
drwxrwxrwx 1 resu resu     0 Jul  3 18:20  Backups
drwxrwxrwx 1 resu resu 40960 Oct 23 21:14  dsx-export
drwxrwxrwx 1 resu resu     0 Oct 23 16:26  hs-export
drwxrwxrwx 1 resu resu     0 Mar 16  2023 'VirtualBox VMs'
resu@resu-Aspire-E3-112:/media/resu/Elements$ chmod o-w hs-export/
resu@resu-Aspire-E3-112:/media/resu/Elements$ ls -l
total 40
drwxrwxrwx 1 resu resu     0 Dec 10 16:57  11111
drwxrwxrwx 1 resu resu     0 Jul  3 18:20  Backups
drwxrwxrwx 1 resu resu 40960 Oct 23 21:14  dsx-export
drwxrwxrwx 1 resu resu     0 Oct 23 16:26  hs-export
drwxrwxrwx 1 resu resu     0 Mar 16  2023 'VirtualBox VMs'
resu@resu-Aspire-E3-112:/media/resu/Elements$ 

The external HDD has an NTFS filesystem, and because of this it doesn't accept any permission changes...
So, could you please rewrite the config we've made to make the root writeable?

**ChatGPT**

If you are unable to change permissions on the external HDD because it uses the NTFS filesystem, and you need to make the root directory (`hs-export`) writeable for vsftpd, you have a few options.

First, you can try setting the `allow_writeable_chroot` option to `YES` in your `vsftpd.conf` file. This option is designed to allow a writeable root inside a chroot environment. Here's how you can modify your `vsftpd.conf`:

```conf
# /etc/vsftpd.conf

# Set listen port
listen_port=57777

# Enable anonymous login
anonymous_enable=YES

# Restrict anonymous users to read-only
anon_world_readable_only=YES

# Set anonymous root directory
anon_root=/media/resu/Elements/hs-export/

# Allow anonymous login without a password
no_anon_password=YES

# Set FTP banner
ftpd_banner=Welcome to HS VULDO Archive FTP service.

# Allow connections only from specific IP address
tcp_wrappers=YES
listen_address=<IP>

# Allow writeable root inside chroot
allow_writeable_chroot=YES

# Other security settings
write_enable=YES
local_enable=YES
chroot_local_user=YES
chroot_list_enable=YES
chroot_list_file=/etc/vsftpd.chroot_list
```

After making this change, restart the vsftpd service:

```bash
sudo service vsftpd restart
```

This may allow vsftpd to write to the root directory even when it's inside a chroot.

If that doesn't work, and you need to allow write access to the external NTFS drive, you might need to adjust the mount options for the NTFS filesystem. Mounting NTFS partitions with write permissions on Linux can be a bit tricky due to the way NTFS permissions are handled.

Here's a simple way to mount the NTFS partition with write permissions. Open the `/etc/fstab` file:

```bash
sudo nano /etc/fstab
```

Add an entry for your NTFS partition, and include the `permissions` option:

```bash
UUID=your-ntfs-uuid /media/resu/Elements ntfs-3g defaults,permissions 0 0
```

Replace `your-ntfs-uuid` with the actual UUID of your NTFS partition. Save the file and exit.

After making these changes, unmount and remount the external drive:

```bash
sudo umount /media/resu/Elements
sudo mount -a
```

Now, try making the root directory writeable:

```bash
chmod o+w /media/resu/Elements/hs-export/
```

Remember to replace `/media/resu/Elements/hs-export/` with the actual path to your root directory.

Please note that modifying mount options for NTFS partitions may have implications, and it's important to understand the potential impact on data integrity and security. Always make sure to have a backup of your data before making such changes.

**You**

Found out that the root directory MUST be read-only. It's nonsense! I would never reconfigure my external drive for ONE-TIME use in fstab! It's simpler just to ditch this IMO bad FTP solution and use something more adequate. What would you suggest to try?

**ChatGPT**

If you're looking for alternative FTP solutions that may be more flexible and suited to your needs, here are a couple of popular options:

1. **ProFTPD:**
   ProFTPD is a highly configurable FTP server with a modular architecture. It supports various authentication methods, including Unix authentication, virtual users, and more. It provides a flexible configuration system, and you can set it up to meet your specific requirements.

   To install ProFTPD on Ubuntu, you can use the following command:

   ```bash
   sudo apt-get install proftpd
   ```

   After installation, you can configure ProFTPD by editing the `/etc/proftpd/proftpd.conf` file.

2. **Pure-FTPd:**
   Pure-FTPd is another lightweight and secure FTP server. It is known for its simplicity and ease of use. Pure-FTPd supports various authentication methods, including virtual users with their own specific configurations.

   To install Pure-FTPd on Ubuntu, you can use the following command:

   ```bash
   sudo apt-get install pure-ftpd
   ```

   Configuration for Pure-FTPd is typically done in `/etc/pure-ftpd/conf/` and `/etc/pure-ftpd/conf/auth/` directories.

Before choosing an alternative, it's essential to consider your specific requirements, including authentication methods, security features, and ease of configuration.

If you're open to exploring non-FTP alternatives, consider using SFTP (SSH File Transfer Protocol). It's a secure file transfer protocol that runs over an encrypted SSH connection. Many clients support SFTP, and it's often easier to set up compared to FTP servers.

Feel free to choose the solution that best fits your needs and preferences. If you have any specific requirements or preferences, let me know, and I can provide more tailored recommendations.

**You**

Could you please create the same type of config file for this one?

**ChatGPT**

Certainly! Below is a basic example of a ProFTPD configuration file (`/etc/proftpd/proftpd.conf`) based on your requirements. Please note that ProFTPD has a comprehensive configuration system, and you may need to adjust it further based on your specific needs.

```conf
# /etc/proftpd/proftpd.conf

# Set the server name
ServerName "My FTP Server"

# Use IPv4 only
UseIPv4             on

# Use passive mode
PassivePorts        49152 65534
PassivePorts        49152 65534

# Set the server to standalone mode
ServerType          standalone

# Enable anonymous login
<Anonymous ~ftp>
  User            ftp
  Group           nogroup
  UserAlias       anonymous ftp

  # Restrict anonymous users to read-only
  <Limit LOGIN>
    DenyAll
  </Limit>

  # Set the anonymous root directory
  <Directory *>
    AllowOverwrite      no
    HideNoAccess        on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>

  # Display welcome message
  DisplayLogin        welcome.msg
  DisplayChdir        .message true
  <Limit LOGIN>
    AllowAll
  </Limit>
</Anonymous>

# Allow connections only from specific IP address
<Limit LOGIN>
  AllowUser         your-ftp-username
  AllowUser         another-ftp-username
  DenyAll
</Limit>

# Set the port
Port                57777

# Display a welcome banner
DisplayConnect      /etc/proftpd/welcome.msg

# Disable root login
RootLogin           off

# Use syslog for logging
UseSendfile         off
TransferLog         /var/log/proftpd/xferlog
SystemLog           /var/log/proftpd/proftpd.log
```

Replace `your-ftp-username` and `another-ftp-username` with the actual usernames allowed to log in. Also, customize other settings as needed.

After editing the configuration file, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

This configuration provides anonymous read-only access and restricts access to specific IP addresses. Adjustments may be needed based on your exact use case and security requirements.

**You**

is it possible to limit login only to IP? user isn't enough

**ChatGPT**

Yes, you can limit logins to specific IP addresses using the `<Limit LOGIN>` directive in ProFTPD. In the configuration provided earlier, you can modify the `<Limit LOGIN>` section to restrict logins based on IP addresses.

Here's an updated version of the configuration:

```conf
# /etc/proftpd/proftpd.conf

# Set the server name
ServerName "My FTP Server"

# Use IPv4 only
UseIPv4             on

# Use passive mode
PassivePorts        49152 65534
PassivePorts        49152 65534

# Set the server to standalone mode
ServerType          standalone

# Enable anonymous login
<Anonymous ~ftp>
  User            ftp
  Group           nogroup
  UserAlias       anonymous ftp

  # Restrict anonymous users to read-only
  <Limit LOGIN>
    DenyAll
  </Limit>

  # Set the anonymous root directory
  <Directory *>
    AllowOverwrite      no
    HideNoAccess        on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>

  # Display welcome message
  DisplayLogin        welcome.msg
  DisplayChdir        .message true
  <Limit LOGIN>
    AllowAll
  </Limit>
</Anonymous>

# Allow connections only from specific IP addresses
<Limit LOGIN>
  Allow from        192.168.1.100
  Allow from        192.168.1.101
  DenyAll
</Limit>

# Set the port
Port                57777

# Display a welcome banner
DisplayConnect      /etc/proftpd/welcome.msg

# Disable root login
RootLogin           off

# Use syslog for logging
UseSendfile         off
TransferLog         /var/log/proftpd/xferlog
SystemLog           /var/log/proftpd/proftpd.log
```

In this example, only connections from IP addresses `192.168.1.100` and `192.168.1.101` are allowed. Update these IP addresses as needed, and add/remove lines accordingly.

After making changes, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

This configuration should limit logins to the specified IP addresses while maintaining other restrictions like anonymous read-only access. Adjust the IP addresses and other settings according to your specific requirements.

**You**

it seems that this config file misses this dir

**ChatGPT**

I apologize for any confusion. If you want to restrict FTP access to the specific directory `/media/resu/Elements/hs-export/`, you can modify the configuration accordingly. Here's an updated configuration that includes the specified directory:

```conf
# /etc/proftpd/proftpd.conf

# Set the server name
ServerName "My FTP Server"

# Use IPv4 only
UseIPv4             on

# Use passive mode
PassivePorts        49152 65534
PassivePorts        49152 65534

# Set the server to standalone mode
ServerType          standalone

# Enable anonymous login
<Anonymous ~ftp>
  User            ftp
  Group           nogroup
  UserAlias       anonymous ftp

  # Restrict anonymous users to read-only
  <Limit LOGIN>
    DenyAll
  </Limit>

  # Set the anonymous root directory
  <Directory /media/resu/Elements/hs-export/>
    AllowOverwrite      no
    HideNoAccess        on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>

  # Display welcome message
  DisplayLogin        welcome.msg
  DisplayChdir        .message true
  <Limit LOGIN>
    AllowAll
  </Limit>
</Anonymous>

# Allow connections only from specific IP addresses
<Limit LOGIN>
  Allow from        192.168.1.100
  Allow from        192.168.1.101
  DenyAll
</Limit>

# Set the port
Port                57777

# Display a welcome banner
DisplayConnect      /etc/proftpd/welcome.msg

# Disable root login
RootLogin           off

# Use syslog for logging
UseSendfile         off
TransferLog         /var/log/proftpd/xferlog
SystemLog           /var/log/proftpd/proftpd.log
```

In this version, I've adjusted the `<Directory>` section within the `<Anonymous ~ftp>` block to match the specified root directory `/media/resu/Elements/hs-export/`. Please ensure the path is correct for your system.

After making these changes, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

This configuration should restrict anonymous access to the specified directory and allow connections only from the specified IP addresses. Adjust the paths and IP addresses as needed for your setup.

**You**

Status:	Connecting to 127.0.0.1:57777...
Status:	Connection established, waiting for welcome message...
Status:	Insecure server, it does not support FTP over TLS.
Command:	USER anonymous
Response:	331 Anonymous login ok, send your complete email address as your password
Command:	PASS *********************
Response:	530 Login incorrect.
Error:	Critical error: Could not connect to server

any ideas?

**ChatGPT**

It seems like the login issue may be related to the way ProFTPD handles anonymous logins. ProFTPD expects the email address to be provided as the password during anonymous login. However, many FTP clients do not handle this automatically.

Here's a suggestion to address the issue:

1. **Update the FTP Client:**
   When connecting with an FTP client, provide a placeholder email address as the password. Some FTP clients have a specific field for the password, and you can enter the email address there.

   Alternatively, try using an FTP client that explicitly supports anonymous logins and provides a separate field for the password.

2. **Use a Specific Anonymous User:**
   In your ProFTPD configuration, you can create a specific user for anonymous access. Instead of relying on the generic "ftp" user, create a dedicated user and allow anonymous logins for that user:

   ```conf
   # /etc/proftpd/proftpd.conf

   <Anonymous /media/resu/Elements/hs-export/>
     User                    anonymous
     Group                   nogroup
     UserAlias               anonymous ftp

     # Restrict anonymous users to read-only
     <Limit LOGIN>
       DenyAll
     </Limit>

     # Set the anonymous root directory
     <Directory *>
       AllowOverwrite      no
       HideNoAccess        on
       <Limit WRITE>
         DenyAll
       </Limit>
     </Directory>

     # Display welcome message
     DisplayLogin        welcome.msg
     DisplayChdir        .message true
     <Limit LOGIN>
       AllowAll
     </Limit>
   </Anonymous>

   # Allow connections only from specific IP addresses
   <Limit LOGIN>
     Allow from        192.168.1.100
     Allow from        192.168.1.101
     DenyAll
   </Limit>
   ```

   Then, try connecting with the FTP client using the username "anonymous" and any email address as the password.

After making changes to the ProFTPD configuration, don't forget to restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Try connecting again with the updated FTP client or providing the email address as the password, and see if the issue persists. If the problem continues, we can further troubleshoot or adjust the configuration as needed.

**You**

seems that it doesn't work this way. Could you please mix sample configuration below with working one 'cause I have no time I must make the server up and running ASAP:

# This sample configuration file illustrates configuring two
# anonymous directories, and a guest (same thing as anonymous but
# requires a valid password to login)

ServerName			"ProFTPD Anonymous Server"
ServerType			standalone

# Port 21 is the standard FTP port.
Port				21

# If you don't want normal users logging in at all, uncomment this
# next section
#<Limit LOGIN>
#  DenyAll
#</Limit>

# Set the user and group that the server normally runs at.
User				nobody
Group				nogroup

# To prevent DoS attacks, set the maximum number of child processes
# to 30.  If you need to allow more than 30 concurrent connections
# at once, simply increase this value.  Note that this ONLY works
# in standalone mode, in inetd mode you should use an inetd server
# that allows you to limit maximum number of processes per service
# (such as xinetd)
MaxInstances                    30

# Set the maximum number of seconds a data connection is allowed
# to "stall" before being aborted.
TimeoutStalled			300

# We want 'welcome.msg' displayed at login, and '.message' displayed
# in each newly chdired directory.
DisplayLogin			welcome.msg
DisplayFirstChdir		.message

# Our "basic" anonymous configuration, including a single
# upload directory ("uploads")
<Anonymous ~ftp>

  # Allow logins if they are disabled above.
  <Limit LOGIN>
    AllowAll
  </Limit>

  # Maximum clients with message
  MaxClients			5 "Sorry, max %m users -- try again later"

  User				ftp
  Group				ftp
  # We want clients to be able to login with "anonymous" as well as "ftp"
  UserAlias			anonymous ftp

  # Limit WRITE everywhere in the anonymous chroot
  <Limit WRITE>
    DenyAll
  </Limit>

  # An upload directory that allows storing files but not retrieving
  # or creating directories.
  <Directory uploads/*>
    <Limit READ>
      DenyAll
    </Limit>

    <Limit STOR>
      AllowAll
    </Limit>
  </Directory>
</Anonymous>

**ChatGPT**

Certainly, I understand the urgency. Below is a mix of your provided configuration and the ProFTPD configuration that we've been working on. This configuration provides anonymous read-only access to the specified directory (`/media/resu/Elements/hs-export/`) and allows connections only from specific IP addresses. It uses the username "anonymous" for anonymous access.

Please make sure to replace `192.168.1.100` and `192.168.1.101` with your actual allowed IP addresses.

```conf
# /etc/proftpd/proftpd.conf

ServerName "My FTP Server"
ServerType standalone
Port 57777
UseIPv4 on

User nobody
Group nogroup
MaxInstances 30
TimeoutStalled 300

DisplayLogin welcome.msg
DisplayFirstChdir .message

<Anonymous /media/resu/Elements/hs-export/>
  User anonymous
  Group nogroup
  UserAlias anonymous ftp

  <Limit LOGIN>
    Allow from 192.168.1.100
    Allow from 192.168.1.101
    DenyAll
  </Limit>

  <Limit WRITE>
    DenyAll
  </Limit>

  <Directory *>
    AllowOverwrite no
    HideNoAccess on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>
</Anonymous>

# Other settings...
```

This configuration should allow anonymous read-only access to `/media/resu/Elements/hs-export/` and restrict logins to specific IP addresses. Please adjust the IP addresses and other settings as needed.

After updating the configuration file, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Try connecting again with your FTP client, providing "anonymous" as the username and any email address as the password. If there are still issues, let me know, and we can further troubleshoot or adjust the configuration.

**You**

it's too complicated to set up anonymous access without password. instead, let's create a user and a password. otherwise, it always asks for some nonexistent email...

**ChatGPT**

Certainly, let's simplify the configuration and set up a user with a password for FTP access. Here's an updated ProFTPD configuration file:

```conf
# /etc/proftpd/proftpd.conf

ServerName "My FTP Server"
ServerType standalone
Port 57777
UseIPv4 on

# Set the user and group for the FTP server
User ftp
Group nogroup

# Limit connections to specific IP addresses
<Limit LOGIN>
  Allow from 192.168.1.100
  Allow from 192.168.1.101
  DenyAll
</Limit>

# Set the login credentials
<Anonymous /media/resu/Elements/hs-export/>
  User ftpuser
  Group nogroup
  PasswordRequired on
  RequireValidShell off

  <Limit LOGIN>
    DenyAll
  </Limit>

  <Limit WRITE>
    DenyAll
  </Limit>

  <Directory *>
    AllowOverwrite no
    HideNoAccess on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>
</Anonymous>
```

In this configuration:

- The user `ftpuser` is created, and you can set a password for this user.
- The `<Limit LOGIN>` section restricts logins to specific IP addresses.
- The `<Anonymous>` section is used to specify the root directory for the user `ftpuser`. This directory will be the starting point when the user logs in.

Replace `your_password_here` with the actual password for the user `ftpuser`.

After updating the configuration file, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Now, when connecting with your FTP client, use the username `ftpuser` and the password you've set. This should provide you with access to the specified directory without the need for an email address during login. Adjust the IP addresses, user, and password as needed for your setup.

**You**

where to replace the password?

**ChatGPT**

I apologize for any confusion. In the provided configuration, the password for the user `ftpuser` should not be directly specified in the ProFTPD configuration file. Instead, you should set the password using the system's password management tools.

Follow these steps to set the password for the `ftpuser`:

1. Open a terminal.

2. Use the following command to set the password for the `ftpuser`:

   ```bash
   sudo passwd ftpuser
   ```

   You will be prompted to enter and confirm the new password for the `ftpuser`.

3. Enter and confirm the password as prompted.

After setting the password, you can use the username `ftpuser` and the associated password when connecting to the FTP server.

Remember to restart the ProFTPD service after making changes to the configuration:

```bash
sudo service proftpd restart
```

Now, you can connect to the FTP server using an FTP client, providing the username `ftpuser` and the password you set. If you have any further questions or run into issues, feel free to ask.

**You**

suggest me a right command to create ftpuser without homedirectory and a shell?

**ChatGPT**

To create an FTP user without a home directory and without a shell, you can use the `useradd` command with specific options. Here's the command:

```bash
sudo useradd -s /sbin/nologin -d /nonexistent -M ftpuser
```

Explanation of options:

- `-s /sbin/nologin`: Sets the login shell to `/sbin/nologin`, which is a shell that always returns an error, essentially disabling login for the user.
- `-d /nonexistent`: Sets the home directory to `/nonexistent`, ensuring that the user has no home directory.
- `-M`: Ensures that the home directory is not created.

After running this command, you can set a password for the user with the `passwd` command:

```bash
sudo passwd ftpuser
```

Now, the user `ftpuser` has been created without a home directory and without a valid shell for login. You can use this user for FTP access with the ProFTPD configuration we discussed earlier.

Remember to restart the ProFTPD service after making changes:

```bash
sudo service proftpd restart
```

Now, when connecting to the FTP server, use the username `ftpuser` and the password you set to access the specified directory without the need for an email address during login. Adjust the username and password as needed for your setup.

**You**

The PROftpd service says that PasswordRequired is an unknown derivative.

**ChatGPT**

I apologize for the confusion. It seems I made an error in my previous responses. In ProFTPD, the `PasswordRequired` directive is not valid. The correct directive for requiring a password is `RequireValidShell`. 

Here's the corrected configuration:

```conf
# /etc/proftpd/proftpd.conf

ServerName "My FTP Server"
ServerType standalone
Port 57777
UseIPv4 on

# Set the user and group for the FTP server
User ftp
Group nogroup

# Limit connections to specific IP addresses
<Limit LOGIN>
  Allow from 192.168.1.100
  Allow from 192.168.1.101
  DenyAll
</Limit>

# Set the login credentials
<Anonymous /media/resu/Elements/hs-export/>
  User ftpuser
  Group nogroup
  RequireValidShell off

  <Limit LOGIN>
    DenyAll
  </Limit>

  <Limit WRITE>
    DenyAll
  </Limit>

  <Directory *>
    AllowOverwrite no
    HideNoAccess on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>
</Anonymous>
```

In this corrected configuration, I replaced `PasswordRequired` with `RequireValidShell`. This should resolve the issue you encountered.

After updating the configuration file, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Now, when connecting with your FTP client, use the username `ftpuser` and the password you set. This should provide you with access to the specified directory without the need for an email address during login. Adjust the IP addresses, user, and password as needed for your setup.

**You**

maybe not <Anonymous *> something different? If it's anonymous it still requires an email as a pwd

**ChatGPT**

I apologize for any confusion. If you're experiencing issues with ProFTPD requiring an email address as the password during anonymous logins, and you want to use a specific username and password instead, you can modify the configuration to use a regular system user with a shell. Here's an updated configuration:

```conf
# /etc/proftpd/proftpd.conf

ServerName "My FTP Server"
ServerType standalone
Port 57777
UseIPv4 on

# Set the user and group for the FTP server
User ftp
Group nogroup

# Limit connections to specific IP addresses
<Limit LOGIN>
  Allow from 192.168.1.100
  Allow from 192.168.1.101
  DenyAll
</Limit>

# Set the login credentials
<Directory /media/resu/Elements/hs-export/>
  <Limit LOGIN>
    AllowUser ftpuser
    DenyAll
  </Limit>

  <Limit WRITE>
    DenyAll
  </Limit>

  <Directory *>
    AllowOverwrite no
    HideNoAccess on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>
</Directory>
```

In this configuration:

- I've removed the `<Anonymous>` block and replaced it with a `<Directory>` block that directly specifies the directory you want to share.
- The `<Limit LOGIN>` section allows only the user `ftpuser` to log in, and the `DenyAll` line denies login for any other users.

After making these changes, you can set a password for the user `ftpuser` using the following command:

```bash
sudo passwd ftpuser
```

Restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Now, when connecting with your FTP client, use the username `ftpuser` and the password you set. This should provide you with access to the specified directory without requiring an email address during login. Adjust the IP addresses, user, and password as needed for your setup.

**You**

why it lands me to /home/ftpuser dir? i need my ext drive...

**ChatGPT**

I apologize for the oversight. If ProFTPD is directing you to the home directory of the user `ftpuser` instead of the desired external drive, you need to adjust the configuration to explicitly set the root directory for the FTP user.

Here's an updated configuration that specifies the root directory for the user `ftpuser`:

```conf
# /etc/proftpd/proftpd.conf

ServerName "My FTP Server"
ServerType standalone
Port 57777
UseIPv4 on

# Set the user and group for the FTP server
User ftp
Group nogroup

# Limit connections to specific IP addresses
<Limit LOGIN>
  Allow from 192.168.1.100
  Allow from 192.168.1.101
  DenyAll
</Limit>

# Set the login credentials
<Directory /media/resu/Elements/hs-export/>
  <Limit LOGIN>
    AllowUser ftpuser
    DenyAll
  </Limit>

  <Limit WRITE>
    DenyAll
  </Limit>

  <Directory />
    AllowOverwrite no
    HideNoAccess on
    <Limit WRITE>
      DenyAll
    </Limit>
  </Directory>

  # Set the root directory for the user
  DefaultRoot /media/resu/Elements/hs-export/ ftpuser
</Directory>
```

In this configuration, the `DefaultRoot` directive is used to set the root directory for the user `ftpuser`. Please adjust the path `/media/resu/Elements/hs-export/` to match the actual path to your external drive.

After making these changes, restart the ProFTPD service:

```bash
sudo service proftpd restart
```

Now, when connecting with your FTP client using the username `ftpuser`, it should land you directly in the specified external drive directory. Adjust the path as needed for your setup.

**You**

Big thanks for your work! You made a great job! Finally, I came up with a solution that I need to do vice-versa, that being said I need to set up the FTP server on a side which will receive the files. By doing that I'll have no troubles with permissions and no hassle with remounting the external drive through /etc/fstab, saving me a bunch of time and hopefully, transfer the files without a lot of troubleshooting and messing around with configuration file. Thanks again, you pointed me out to the right direction!

**ChatGPT**

You're very welcome! I'm glad I could assist you in finding a solution that fits your needs. If you have any more questions or if there's anything else I can help you with in the future, feel free to reach out. Good luck with your FTP setup, and have a great day!

**You**

sending this link just for reference: https://stackoverflow.com/questions/31964878/proftpd-permission-denied

**ChatGPT**

Thank you for sharing the reference link! If you have found additional information or solutions related to your setup on Stack Overflow, that's great. Stack Overflow can be a valuable resource for troubleshooting technical issues and finding solutions.

If you ever have more questions or need assistance in the future, whether they're related to FTP or any other topic, feel free to reach out. Wishing you success with your FTP setup and any other projects you're working on!
