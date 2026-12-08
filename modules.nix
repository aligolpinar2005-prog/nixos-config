{ config, pkgs, lib, ... }:

{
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
  hardware.enableRedistributableFirmware = true;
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

  # Otomatik Çöp Toplama (Garbage Collection) ve Disk Optimizasyonu
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 7d";
  };
  nix.optimise.automatic = true;
  nix.settings.experimental-features = [ "nix-command" ];

   hardware.firmware = [
        pkgs.linux-firmware
    ];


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

  nixpkgs.config.allowUnfree = true;

  # Akonadi/PIM Devre Dışı Bırakma ve Google Chrome Wayland/VA-API Overlay'leri
  programs.kde-pim.enable = false;

  nixpkgs.overlays = [
    (final: prev:
      let
        pimPackages = [
          "akonadi" "akonadi-calendar" "akonadi-contacts" "akonadi-import-wizard"
          "akonadi-mime" "akonadi-notes" "akonadi-search" "akonadiconsole"
          "akregator" "grantlee-editor" "itinerary" "kaddressbook" "kalarm"
          "kdepim-addons" "kdepim-runtime" "kleopatra" "kmail"
          "kmail-account-wizard" "kontact" "korganizer" "ktnef"
          "mbox-importer" "merkuro" "pim-data-exporter" "pim-sieve-editor"
          "zanshin"
        ];
      in
      {
        kdePackages = prev.kdePackages.overrideScope (kfinal: kprev:
          prev.lib.genAttrs pimPackages (_: prev.emptyDirectory)
        );
      })
    (final: prev: {
      google-chrome = prev.google-chrome.override {
        commandLineArgs = [
          "--ozone-platform-hint=auto"
          "--enable-features=VaapiVideoDecodeLinuxGL"
          "--use-gl=angle"
          "--use-angle=vulkan"
        ];
      };
    })
  ];
}
