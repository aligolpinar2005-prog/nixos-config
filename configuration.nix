{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./drivers.nix
    ./modules.nix
    ./programs.nix
    ./services.nix
  ];

  # Klasik NixOS kanal ve yapılandırma arama yolları
  nix.nixPath = [
    "nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos"
    "nixos-config=/etc/nixos/configuration.nix"
    "/nix/var/nix/profiles/per-user/root/channels"
  ];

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

  # İkinci SSD (Ventoy / exFAT) Otomatik Bağlama Ayarı
  # Bu ayar donanım tabanlı bir bağlama işlemi olduğu için ana konfigürasyonda kalması en sağlıklısıdır.
  fileSystems."/run/media/hicabi/Ventoy" = {
    device = "/dev/disk/by-uuid/3751-A5CF";
    fsType = "exfat";
    options = [
      "users"
      "nofail"       # Disk takılı olmadığında sistemin açılışta takılmasını önler
      "uid=1000"     # Sahipliği doğrudan hicabi kullanıcısına verir
      "gid=100"      # 'users' grubuna izin verir
      "dmask=000"    # Klasörler için tam okuma/yazma/çalıştırma izni
      "fmask=111"    # Dosyalar için tam okuma/yazma izni
    ];
  };

  system.stateVersion = "26.11";
}
