{ config, pkgs, lib, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 2;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.initrd.availableKernelModules = [ "nvme" ];
  boot.kernelParams = [
    "amd_pstate=active"
    "nvidia-drm.fbdev=1"
    "video=DP-1:1920x1080@144"
  ];

  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.enableRedistributableFirmware = true;
  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = "schedutil";

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.vfs_cache_pressure" = 50;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 7d";
  };
  nix.optimise.automatic = true;
  nix.settings.experimental-features = [ "nix-command" ];

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver
      libvdpau-va-gl
      libva-vdpau-driver
      libva
      libva-utils
      mesa
    ];
  };
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  nixpkgs.config.allowUnfree = true;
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
