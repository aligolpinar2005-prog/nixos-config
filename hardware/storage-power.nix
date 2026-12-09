{ config, pkgs, lib, ... }:

{
  # İşlemci mikrokodu (AMD) ve genel donanım yazılımları için sistem geneli ayar
  hardware.enableRedistributableFirmware = true;

  # Harici cihazlar (telefon MTP), ağ paylaşımları (SMB) ve sanal dosya sistemleri
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  services.fwupd.enable = true;
  services.irqbalance.enable = true;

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
}
