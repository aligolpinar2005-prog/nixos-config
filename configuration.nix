{
  config,
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # 1. NIX AYARLARI VE ÖNBELLEK
  # ============================================================================
  nixpkgs.config.allowUnfree = true;

  # KMail, Kontact, KTnef ve Merkuro'yu sistemden tamamen çıkarmak için overlay
  nixpkgs.overlays = [
    (final: prev: {
      kdePackages = prev.kdePackages // {
        kmail = prev.emptyDirectory;
        kontact = prev.emptyDirectory;
        ktnef = prev.emptyDirectory;
        merkuro = prev.emptyDirectory;
      };
    })
  ];

  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"];
      # Güncel Chaotic-Nyx ikili önbelleği (CachyOS Zen 4 çekirdeğini hazır indirmek için)
      substituters = [
        "https://cache.nixos.org"
        "https://nyx-cache.chaotic.cx"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
      ];
    };
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = lib.mkForce "--delete-older-than 7d";
    };
  };

  # ============================================================================
  # 2. ÖNYÜKLEYİCİ (BOOTLOADER), CACHYOS ZEN4 ÇEKİRDEK VE BELLEK (ZRAM)
  # ============================================================================
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };

    # Chaotic-Nyx Zen 4 optimize edilmiş çekirdek
    # (İkili önbellekten hazır inmesi için flake.nix'te chaotic.url güncel olmalı)
    kernelPackages = pkgs.linuxPackages_cachyos-lto-znver4;

    # AMD P-State, NVIDIA fbdev ve NVMe kararlılık parametreleri
    kernelParams = [
      "amd_pstate=active"
      "nvidia-drm.fbdev=1"
      "video=DP-1:1920x1080@144"
      "nvme_core.default_ps_max_latency_us=0"
    ];

    # Gigabyte A620M H sensör ve fan kontrol modülleri
    kernelModules = ["it87" "k10temp"];
    extraModprobeConfig = ''
      options it87 ignore_resource_conflict=1
      options nvidia NVreg_TemporaryFilePath=/var/tmp
    '';

    tmp = {
      useTmpfs = true;
      tmpfsSize = "50%";
    };

    kernel.sysctl = {
      "vm.swappiness" = 100;
      "vm.vfs_cache_pressure" = 50;
      "kernel.sysrq" = 1;
    };
  };

  # ... (zramSwap, oomd, earlyoom, powerManagement aynı) ...

  # ============================================================================
  # 3. EKRAN KARTI (NVIDIA) VE DONANIM AYARLARI
  # ============================================================================
  services.xserver.videoDrivers = ["nvidia"];
  services.lact.enable = true;

  hardware = {
    enableRedistributableFirmware = true;
    firmware = [pkgs.linux-firmware];

    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        nvidia-vaapi-driver
        libvdpau-va-gl
        libva
        libva-utils
        mesa
      ];
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      # Açık kaynak çekirdek modülü (RTX 20xx ve üzeri için önerilen)
      open = true;
      nvidiaSettings = true;
      # Çekirdek ile önbellek (cache) uyumsuzluğu yaratmaması için manuel stable zorlaması kaldırıldı
      # İsterseniz açıkça latest seçebilirsiniz:
      package = config.boot.kernelPackages.nvidiaPackages.latest;
    };

    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General.Experimental = true;
    };
  };

  # ============================================================================
  # 4. AĞ, YERELLEŞTİRME, KLAVYE VE DİSK BAĞLANTILARI
  # ============================================================================
  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };

  time.timeZone = "Europe/Istanbul";

  i18n = {
    defaultLocale = "tr_TR.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "tr_TR.UTF-8";
      LC_IDENTIFICATION = "tr_TR.UTF-8";
      LC_MEASUREMENT = "tr_TR.UTF-8";
      LC_MONETARY = "tr_TR.UTF-8";
      LC_NAME = "tr_TR.UTF-8";
      LC_NUMERIC = "tr_TR.UTF-8";
      LC_PAPER = "tr_TR.UTF-8";
      LC_TELEPHONE = "tr_TR.UTF-8";
      LC_TIME = "tr_TR.UTF-8";
    };
  };

  console.keyMap = "trq";
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };

  fileSystems."/mnt/Ventoy" = {
    device = "/dev/disk/by-uuid/3751-A5CF";
    fsType = "exfat";
    options = [
      "users"
      "nofail"
      "uid=1000"
      "gid=100"
      "dmask=000"
      "fmask=111"
    ];
  };

  # ============================================================================
  # 5. MASAÜSTÜ ORTAMI (KDE PLASMA 6 WAYLAND) VE SES (PIPEWIRE)
  # ============================================================================
  services.xserver.enable = true;
  services.printing.enable = false;

  services.displayManager = {
    sddm = {
      enable = true;
      wayland.enable = true;
    };
    autoLogin = {
      enable = true;
      user = "hicabi";
    };
  };

  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    khelpcenter
    konversation
    kmail
    ktnef
    kontact
    merkuro
    akonadi
    akonadi-calendar
    akonadi-calendar-tools
    akonadi-contacts
    akonadi-import-wizard
    akonadi-mime
    akonadi-search
    akonadiconsole
  ];

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.irqbalance.enable = true;
  services.flatpak.enable = false;
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  services.udev = {
    packages = with pkgs; [game-devices-udev-rules];
    extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
    '';
  };

  programs = {
    gamemode.enable = true;
    ssh.startAgent = true;
    nix-ld.enable = true;
    direnv.enable = true;
    dconf.enable = true;
    kdeconnect.enable = true;
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    appimage = {
      enable = true;
      binfmt = true;
    };
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    VDPAU_DRIVER = "nvidia";
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    QT_QPA_PLATFORM = "wayland;xcb";
  };

  # ============================================================================
  # 6. SİSTEM PAKETLERİ
  # ============================================================================
  environment.systemPackages = with pkgs; [
    # Sistem ve Donanım Araçları
    usbutils
    pciutils
    nvme-cli
    smartmontools
    lm_sensors
    p7zip
    unzip
    net-tools
    dnslookup
    ripgrep
    bat
    fastfetch
    android-tools
    rclone

    # Geliştirme ve Nix Araçları
    git
    python3
    wget
    aria2
    antigravity-cli
    opencode
    nix-index
    comma
    alejandra
    manix

    # İnternet ve Ofis
    firefox
    libreoffice
    hunspellDicts.tr_TR
    video-downloader

    # KDE Araçları
    kdePackages.ark
    kdePackages.kate
    kdePackages.filelight
    kdePackages.kcalc
    kdePackages.spectacle
    kdePackages.partitionmanager
    kdePackages.kwalletmanager
    applet-window-title

    # Multimedya
    mpv
    vlc
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav

    # Oyun ve Uygulama Araçları
    protonup-qt
    mangohud
    lutris
    gearlever
  ];

  # ============================================================================
  # 7. KULLANICILAR VE SİSTEM SÜRÜMÜ
  # ============================================================================
  users.users.hicabi = {
    isNormalUser = true;
    description = "hicabi";
    extraGroups = ["networkmanager" "wheel" "video" "audio" "input"];
  };

  system.stateVersion = "26.11";
}
