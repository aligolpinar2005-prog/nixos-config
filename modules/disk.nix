{ config, lib, pkgs, ... }:

{
  # 1. ext4 Kök Dosya Sistemi Performans Seçeneği
  # 'noatime' her dosya okumasında diske erişim zamanı yazılmasını engelleyerek NVMe ömrünü ve hızını artırır
  fileSystems."/".options = [ "noatime" ];

  # 2. Periyodik TRIM (fstrim) Desteği
  # Haftalık otomatik TRIM ile NVMe SSD'nin yazma performansını ve hücre sağlığını korur
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # 3. NVMe M.2 SSD I/O Kuyruk Optimizasyonu (udev)
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ATTR{queue/scheduler}="none"
    ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ATTR{queue/read_ahead_kb}="256"
    ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ATTR{queue/nr_requests}="1024"
  '';

  # 4. Nix Store Otomatik Temizlik (Garbage Collection) ve Depolama Optimizasyonu
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings.auto-optimise-store = lib.mkDefault true;

  # 5. Geçici Dosyaların (/tmp) SSD Yerine 32 GB RAM (tmpfs) Üzerinde Tutulması
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "25%";
  };

  # 6. SSD Sağlık ve Sıcaklık İzleme Araçları
  environment.systemPackages = with pkgs; [
    nvme-cli
    smartmontools
  ];
}
