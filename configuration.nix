{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    <home-manager/nixos>
  ];

  # Klasik NixOS kanal ve yapılandırma arama yolları
  nix.nixPath = [
    "nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos"
    "nixos-config=/etc/nixos/configuration.nix"
    "/nix/var/nix/profiles/per-user/root/channels"
  ];

  # GPU Kontrol Arayüzü (LACT)
  services.lact.enable = true;

  # Bootloader Ayarları
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 2;
  boot.loader.efi.canTouchEfiVariables = true;

  # Güncel Çekirdek ve Donanım Parametreleri (Ryzen 5 7600 + RTX 4060 + Samsung DP-1 144Hz)
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.availableKernelModules = [ "nvme" ];
  boot.kernelParams = [
    "amd_pstate=active"          # Ryzen 5 7600 (Zen 4) modern frekans ve boost yönetimi
    "nvidia-drm.fbdev=1"         # KDE Plasma 6 Wayland üzerinde akıcı görüntü
    "video=DP-1:1920x1080@144"   # Samsung LS24AG30x açılışta doğrudan 144Hz
  ];

  # AMD Ryzen 5 7600 Microcode, Firmware ve Güç Yönetimi
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.enableRedistributableFirmware = true; # USB Bluetooth dongle firmware dosyaları için gerekli
  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = "schedutil";

  # Bellek (32 GB DDR5) ve Phison NVMe SSD Optimizasyonu
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25; # 8 GB sıkıştırılmış sanal takas alanı
  };
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";  # /tmp dizinini RAM'de tutarak Phison NVMe ömrünü korur
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.vfs_cache_pressure" = 50;
  };

  # Periyodik SSD TRIM (fstrim.timer) ayarları
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # Otomatik Çöp Toplama (Garbage Collection) ve Disk Optimizasyonu
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 7d";
  };
  nix.optimise.automatic = true;
  nix.settings.experimental-features = [ "nix-command" ];
  # Ağ ve Zaman Dilimi (Kablolu enp6s0)
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Istanbul";

  # Yerelleştirme (Türkçe)
  i18n.defaultLocale = "tr_TR.UTF-8";
  i18n.extraLocaleSettings = {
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

  # KDE Plasma 6 (Wayland Aktif) ve Klavye Düzeni
  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.autoLogin = {
    enable = true;
    user = "hicabi";
  };
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };
  console.keyMap = "trq";

  # Yazdırma ve Ses (PipeWire + Bluetooth Ses Desteği)
  services.printing.enable = false;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true; # Bluetooth kulaklık/hoparlör profilleri (A2DP/HFP) için
  };

  # Bluetooth USB Dongle (ID 33fa:0010 - Barrot BT 5.4) Ayarları
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Bluetooth cihazlarının pil yüzdesini KDE'de gösterir
      };
    };
  };

  # Barrot BT 5.4 (33fa:0010) dongle'ın USB güç tasarrufu nedeniyle uyumasını/kopmasını önler
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
  '';

  # Kullanıcı Hesabı
  users.users."hicabi" = {
    isNormalUser = true;
    description = "hicabi";
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  # Home Manager Ayarları
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    users.hicabi = import ./home.nix;
  };

  # VirtualBox ve Extension Pack
  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };
  users.extraGroups.vboxusers.members = [ "hicabi" ];

  # Firefox ve Donanım Hızlandırma Politikaları
  programs.firefox = {
    enable = true;
    preferences = {
      "media.ffmpeg.vaapi.enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
      "media.av1.enabled" = true;
      "gfx.webrender.all" = true;
    };
  };

  # Oyun Performans Optimizasyonu (Lutris ile otomatik çalışır)
  programs.gamemode.enable = true;

  nixpkgs.config.allowUnfree = true;

  # NVIDIA RTX 4060 (Ada Lovelace) ve Donanım Hızlandırma Ayarları
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver    # NVIDIA RTX 4060 VA-API desteği
      libvdpau-va-gl         # VDPAU -> OpenGL/VA-API köprüsü
      libva-vdpau-driver     # Güncel VDPAU sürücüsü
      libva                  # Video Acceleration API
      libva-utils            # vainfo doğrulama aracı
      mesa                   # Ryzen 5 7600 dahili Radeon iGPU desteği
    ];
  };

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;             # RTX 4060 için resmi açık çekirdek modülü
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Donanım Hızlandırma Ortam Değişkenleri
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";           # RTX 4060 için doğrudan bellek erişimi
    MOZ_DISABLE_RDD_SANDBOX = "1";    # Firefox'ta VA-API video çözme için gerekli
    VDPAU_DRIVER = "nvidia";
  };

  # Sistem Paketleri
  environment.systemPackages = with pkgs; [
    git
    usbutils               # lsusb komutu için
    nvme-cli
    smartmontools
    lm_sensors             # Ryzen 5 7600 (k10temp) sıcaklık sensörleri
    gearlever              # AppImage yöneticisi
    android-tools
    kdePackages.filelight
    video-downloader
    kdePackages.partitionmanager
    libreoffice-qt
    rclone
    obsidian
    nix-index
    comma
    alejandra
    manix
    pciutils
    wget
    aria2
    yt-dlp

    # Medya Codecleri ve Donanım Hızlandırma Araçları
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    nvtop                  # GPU video motoru ve kullanım takibi
    mpv
    vlc
  ];

  # Flatpak ve AppImage Desteği
  services.flatpak.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Akonadi, KMail, Merkuro ve PIM paketlerini devre dışı bırakma
  nixpkgs.overlays = [
    (final: prev: {
      kdePackages = prev.kdePackages.overrideScope (kfinal: kprev: {
        akonadi = prev.emptyDirectory;
        akonadi-calendar = prev.emptyDirectory;
        akonadi-contacts = prev.emptyDirectory;
        akonadi-import-wizard = prev.emptyDirectory;
        akonadi-mime = prev.emptyDirectory;
        akonadi-notes = prev.emptyDirectory;
        akonadi-search = prev.emptyDirectory;
        akonadiconsole = prev.emptyDirectory;
        akregator = prev.emptyDirectory;
        grantlee-editor = prev.emptyDirectory;
        itinerary = prev.emptyDirectory;
        kaddressbook = prev.emptyDirectory;
        kalarm = prev.emptyDirectory;
        kdepim-addons = prev.emptyDirectory;
        kdepim-runtime = prev.emptyDirectory;
        kleopatra = prev.emptyDirectory;
        kmail = prev.emptyDirectory;
        kmail-account-wizard = prev.emptyDirectory;
        kontact = prev.emptyDirectory;
        korganizer = prev.emptyDirectory;
        ktnef = prev.emptyDirectory;
        mbox-importer = prev.emptyDirectory;
        merkuro = prev.emptyDirectory;
        pim-data-exporter = prev.emptyDirectory;
        pim-sieve-editor = prev.emptyDirectory;
        zanshin = prev.emptyDirectory;
      });
    })
  ];

  system.stateVersion = "26.11";
}
