{ config, pkgs, lib, ... }:

{
  # Bootloader (Sistem Açılış Yönetimi) Ayarları
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 2; # Eski jenerasyonların disk kaplamasını önler
  boot.loader.efi.canTouchEfiVariables = true;

  # Çekirdek Paketleri ve Modülleri
  boot.kernelPackages = pkgs.linuxPackages_latest; # En güncel kararlı Linux kernel sürümü
  boot.initrd.availableKernelModules = [ "nvme" ];

  # Çekirdek Başlangıç Parametreleri (Kernel Params)
  boot.kernelParams = [
    "amd_pstate=active"          # Ryzen 5 7600 (Zen 4) için modern frekans ve performans yönetimi
    "nvidia-drm.fbdev=1"         # KDE Plasma 6 Wayland oturumunda takılmasız, akıcı görüntü
    "video=DP-1:1920x1080@144"   # Samsung LS24AG30x monitörü açılıştan itibaren doğrudan 144Hz çalıştırır
  ];

  # İşlemci Güç Yönetimi Politikası
  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = "schedutil";

  # zRAM Sıkıştırılmış Takas Alanı (Sanal Bellek) Optimizasyonu
  zramSwap = {
    enable = true;
    algorithm = "zstd"; # En yüksek sıkıştırma oranına sahip modern algoritma
    memoryPercent = 25; # 32 GB RAM'in 8 GB'lık kısmını sıkıştırılmış Swap yapar
  };

  # SSD Ömrünü Korumak İçin /tmp Dizinini RAM'e Taşıma
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";  # Geçici dosyalar RAM'de çözülür, Phison NVMe SSD'ye yazma yükü binmez
  };

  # Çekirdek Sanal Bellek Davranış Ayarları (Sysctl)
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;         # zRAM optimize çalışması için agresif swap kullanımı
    "vm.vfs_cache_pressure" = 50;  # Sistem dosyası önbelleğini RAM'de daha uzun süre tutar
  };
}
