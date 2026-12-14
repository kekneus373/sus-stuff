# ------------------------------------------------------------------------
# ---        NixOS-HP configuration file from 14.12.2026 18:05      ---
# ------------------------------------------------------------------------
# Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

# Include Xprinter XP-80TS driver.

let
  xprinter-driver = pkgs.callPackage (
    pkgs.fetchFromGitHub {
      owner = "fnltochka";
      repo = "xprinter-cups-nix";
      rev = "main";
      sha256 = "sha256-tt6m/dzDBBp5cLfj9wWiQE2oCnj0d8UpYEQY/dhOkVM=";
    }
  ) {};
in {
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [ "mem_sleep_default=deep" "i915.enable_psr=0" "i915.enable_fbc=0" "i915.enable_dc=0" "intel_iommu=igfx_off" ]; # Some iHD 5500 quirks for less freezes.
    kernelModules = [ "zram" ];
    kernel.sysctl."vm.swappiness" = 15;
  };

  # Enable zram swap.
  zramSwap.enable = true;

  # Network storage.
  #fileSystems."/mnt/smb0" = {
  #    device = "//hsvuldo-server/borg";
  #    fsType = "cifs";
  #    options = [ "users" "noauto" "soft" "echo_interval=10" "retrans=2" "closetimeo=3" ];
  #};

  # Set your time zone.
  time.timeZone = "Europe/Kyiv";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "uk_UA.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "uk_UA.UTF-8";
      LC_PAPER = "uk_UA.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  # Font choice.
  console = {
    font = "${lib.getBin pkgs.terminus_font}/share/consolefonts/ter-v20n.psf.gz";
    useXkbConfig = true; # Use xkb.options in tty.
  };
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [ pkgs.terminus_font ]; # Bigger TTY fonts.
  };

  # Hardware setup.
  hardware = {
    graphics = {
      extraPackages = with pkgs; [ intel-media-driver intel-vaapi-driver intel-compute-runtime-legacy1 ]; # Include legacy drivers in case the newer one breaks.
      #enable32Bit = true; # For Windows games.
    };
    bluetooth = {
      enable = true; # Bluetooth support.
      powerOnBoot = true; # Power up the default BT controller on boot.
    };
    cpu.intel.updateMicrocode = true;
    intel-gpu-tools.enable = true;
    enableRedistributableFirmware = true;
  };
  environment.sessionVariables = { LIBVA_DRIVER_NAME="iHD"; }; # Choose preferred GPU driver.

  # Enable the X11 windowing system. 
  services = {
    xserver = {
      enable = true;
      xkb.layout = "us";
    };
    displayManager = {
      sddm.enable = true;
      defaultSession = "plasma";
    };
    desktopManager.plasma6.enable = true;
  };

  # Enable CUPS to print documents, Avahi Bonjour to discover network printers.
  services = {
    #avahi = {
     # enable = true;
     # nssmdns4 = true;
     # openFirewall = true;
    #}; 
    printing = {
      enable = true;
      drivers = with pkgs; [ hplip xprinter-driver ];
    };
  };

  # Enable sound.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # WirePlumber + crackling under load fix.
    wireplumber = {
      enable = true;
      extraConfig = {
        "99-crackling-fix" = {
          "api.alsa.period-size" = 2048;
          "api.alsa.headroom" = 8192;
        };
      };
    };
    extraConfig.pipewire = {
      "98-crackling-fix" = {
        "context.properties" = {
          "default.clock.rate" = 44100;
          "default.clock.quantum" = 2048;
          "default.clock.min-quantum" = 2048;
          "default.clock.max-quantum" = 8192;
        };
      };
    };
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # User applications, grouped by category.
  users.users.wynz = {
    isNormalUser = true;
    extraGroups = [ "wheel" "camera" "media" "audio" "video" "render" "kvm" "lp" "lpadmin" "wireshark" ];
    packages = with pkgs; [
      ### Internet & transfers
      aria2
      brave
      yt-dlp
      localsend
      remmina               # RDP (xfreerdp incl. audio redirection), VNC, SSH
      rustdesk-flutter      # work sessions over VPN
      anydesk               # regular tech assistance

      ### PIM
      kdePackages.kontact   # superseded by Merkuro in KDE Gear 26.12.

      ### Documents & office
      libreoffice-qt-stable
      calibre
      pdfcraft
      hunspell
      hunspellDicts.uk_UA
      hunspellDicts.en_US-large
      hunspellDicts.en_GB-large

      ### Graphics
      gimp3
      curtail

      ### Audio & video
      vlc
      handbrake
      mediainfo-gui
      audacity
      easyeffects
      obs-studio
      kdePackages.kdenlive
      filmcraft             # Shortcut absent for some reason?
      ffmpeg-full           # kept deliberately: full codec set for video editing

      ### Burning & disks (GUI)
      kdePackages.k3b

      ### Development & inspection
      apktool
      android-tools
      kdiff3 # meld, kompare replaced
      tree

      ### Data, sync & cleanup
      aw-server-rust
      awatcher
      borgbackup
      czkawka
      kdePackages.filelight
      kdePackages.sweeper

      ### Mobile devices & cameras
      kdePackages.kamera     # KCM for PTP cameras; Dolphin browses devices
                             # via mtp:// and gphoto2:// KIO slaves

      ### Desktop utilities
      kdePackages.kamoso
      kdePackages.qrca
      kdePackages.kalk
      kdePackages.kclock
      kdePackages.kcharselect
      kdePackages.dolphin-plugins

      ### Fun
      luanti-client
      bottles
    ];
  };

  # System-wide tools only: CLI, filesystems, hardware diagnostics.
  # Note: glib is kept on purpose — its `gio mount` is used for Samba mounts.
  #       links2 is kept as the rescue browser when the DE breaks.
  environment.systemPackages = with pkgs; [
    ### Core utilities
    wget
    bc
    newt
    file
    zip
    _7zip-zstd
    unrar-free
    unar
    symlinks
    mc
    htop
    psmisc
    git

    ### Filesystems & imaging
    ntfs3g
    exfatprogs
    dosfstools
    cifs-utils
    ventoy-full
    appimage-run

    ### Hardware & monitoring
    lm_sensors
    smartmontools
    mesa-demos
    libva-utils
    fastfetch
    usbutils
    ### Disks (GUI) — MUST stay in systemPackages: polkit only registers
    ### .policy files from the system environment. In user packages its
    ### org.kde.kpmcore.externalcommand.policy is never loaded and the UI
    ### is grayed out with polkit errors.
    kdePackages.partitionmanager

    ### Networking
    nmap
    arp-scan
    host
    ethtool
    wol

    ### Device access
    libmtp                 # CLI tools only; kio-extras pulls the library
                           # transitively for Dolphin — verify with:
                           # nix why-depends nixpkgs#kdePackages.kio-extras nixpkgs#libmtp
    libgphoto2             # same story: CLI `gphoto2` tool; library is a
                           # transitive kio-extras/kamera dependency
    # gphoto2fs            # REMOVED: FUSE-mounts a camera, which Dolphin's
                           # gphoto2:// KIO slave already covers. Re-add only
                           # if you need a real path for non-KDE apps.

    ### Rescue & low-level
    links2                # works without a running DE
    glib                  # provides `gio mount` for Samba/network mounts
  ];

  # Exclude apps I do not need or do the same job as the ones declared.
  environment.plasma6.excludePackages = with pkgs.kdePackages; [ merkuro okular ];

  # Allow Unfree packages + Anti-Anti-Ventoy&Minetest overlay.
  nixpkgs.overlays = [
    (self: super: {
      ventoy = super.ventoy.overrideAttrs (old: {
        meta = old.meta // {
          knownVulnerabilities = [];
          insecure = false;
        };
      });
    })
  ];
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "anydesk"
      "ventoy"
      "printer-driver-xprinter"
   ];

  # Virtualization support w/USB redirection.
  environment.localBinInPath = true;
  virtualisation = {
    libvirtd.enable = true;
    spiceUSBRedirection.enable = true;
  };

  # Useful utilites.
  programs = {
    virt-manager.enable = true;
    dconf.enable = true;
    vim = {
      enable = true;
      package = pkgs.vim-full;
      defaultEditor = true;
    };
    wireshark = {
      enable = true;
      package = pkgs.wireshark;
      dumpcap.enable = true;
    };
    tmux.enable = true;
  };
  services.geoclue2.enable = true;

  # ActicityWatch + awatcher daemon for self-tracking.
  systemd.user.services.awatcher-daemon = {
    enable = true;
    description = "ActivityWatch 3rd-party daemon";
    wantedBy = [ "xdg-desktop-autostart.target" ];
    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      ExecStart = "${lib.getBin pkgs.awatcher}/bin/awatcher";
    };
  };

  systemd.user.services.awatcher-server = {
    enable = true;
    description = "ActivityWatch server";
    wantedBy = [ "xdg-desktop-autostart.target" ];
    serviceConfig = {
      Type = "simple";
      Restart = "on-failure";
      ExecStartPre = "${lib.getBin pkgs.coreutils}/bin/sleep 10";
      ExecStart = "${lib.getBin pkgs.aw-server-rust}/bin/aw-server";
    };
  };

  # Remote filesystems support.
  services.gvfs.enable = true;
  security.wrappers."mount.cifs" = {
    program = "mount.cifs";
    source = "${lib.getBin pkgs.cifs-utils}/bin/mount.cifs";
    owner = "root";
    group = "root";
    setuid = true;
  };

  # Unlock KWallet on login.
  security.pam.services."wynz".kwallet.enable = true;

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Fix touchpad hang after waking up
  systemd.services.rtouchpad = {
    description = "Unload touchpad module before sleeping";
    enable = true;
    wantedBy = [ "suspend.target" "hibernate.target" "suspend-then-hibernate.target" "hybrid-sleep.target" ];
    before = [ "suspend.target" "hibernate.target" "suspend-then-hibernate.target" "hybrid-sleep.target" ];
    unitConfig = {
      # Tells systemd that this service is related to sleep events
      StopWhenUnneeded = true;
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.util-linux}/bin/logger rtouchpad: suspending, unloading psmouse && ${pkgs.kmod}/bin/modprobe -r psmouse'";
    };
  };
  systemd.services.atouchpad = {
    description = "Inject touchpad module after resuming";
    enable = true;
    wantedBy = [ "suspend.target" "hibernate.target" "suspend-then-hibernate.target" "hybrid-sleep.target" ];
    after = [ "suspend.target" "hibernate.target" "suspend-then-hibernate.target" "hybrid-sleep.target" ];
    unitConfig = {
      # Tells systemd that this service is related to sleep events
      StopWhenUnneeded = true;
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.util-linux}/bin/logger atouchpad: resuming, loading psmouse && ${pkgs.kmod}/bin/modprobe psmouse'";
    };
  };

  # In case units above break.
  environment.etc."systemd/system-sleep/retouchpad" = {
    enable = false;
    text = ''
      #!/bin/sh
      case "$1" in
        pre)
          ${pkgs.util-linux}/bin/logger "retouchpad: suspending, unloading psmouse"
          ${pkgs.kmod}/bin/modprobe -r psmouse
          ;;
        post)
          ${pkgs.util-linux}/bin/logger "retouchpad: resuming, reloading psmouse"
          ${pkgs.kmod}/bin/modprobe psmouse
          ;;
      esac
    '';
  };
 
  # Better power management.
  powerManagement.enable = true;
  services.power-profiles-daemon.enable = true;
    services.logind = {
      settings.Login = {
        HandleLidSwitch = "suspend-then-hibernate"; # Suspend first then hibernate when closing the lid.
        HandlePowerKey = "hibernate"; # Hibernate on power button pressed.
        HandleSuspendKey = "suspend";
        IdleAction = "suspend-then-hibernate"; # To invoke suspend action at login screen.
        IdleActionSec = "1h"; # Time to suspend @ SDDM.
      };
    };
  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
    SuspendState = "mem";
  };

  # OOM killer.
  services.earlyoom = {
    enable = true;
    enableNotifications = true;
  };

  # Network settings.
  networking = {
    hostName = "nixos-hp";
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 53317 ];
      allowedUDPPorts = [ 9 53317 ];
    };
    interfaces = {
      enp0s25 = {
        wakeOnLan.enable = true; # Turn on WOL at systemd level.
      };
    };
  };

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05"; # Did you read the comment?

}

