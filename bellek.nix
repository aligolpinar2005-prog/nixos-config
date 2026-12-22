{ config, pkgs, ... }:

{
  # 1. ZRAM (32 GB DDR5 üzerinde sıkıştırılmış, yüksek hızlı bellek takası)
  zramSwap = {
    enable = true;
    algorithm = "zstd"; # En iyi sıkıştırma oranı ve düşük CPU yükü dengesi
    memoryPercent = 25; # 32 GB RAM'in %25'i (yaklaşık 8 GB sıkıştırılmış ZRAM alanı)
    priority = 100;     # Varsa diskteki swap'tan her zaman önce kullanılır
  };

  # 2. Çekirdek Bellek (VM) ve Kararlılık Parametreleri
  boot.kernel.sysctl = {
    # ZRAM aktifken bellek sıkıştırmayı verimli kullanmak için ideal değer
    "vm.swappiness" = 100;

    # ZRAM için sayfa kümelemesini kapatarak rastgele erişim gecikmesini düşürür
    "vm.page-cluster" = 0;

    # 32 GB RAM ve hızlı NVMe SSD için dosya sistemi önbellek dengesi
    "vm.vfs_cache_pressure" = 50;

    # Arka plan yazma (dirty page) limitleri: ani disk/sistem takılmalarını önler
    "vm.dirty_background_bytes" = 67108864; # 64 MB
    "vm.dirty_bytes" = 268435456;           # 256 MB

    # Büyük uygulamalar, oyunlar ve derleme işlemleri için bellek harita limiti
    "vm.max_map_count" = 1048576;

    # Anlık bellek sıçramalarında OOM (Out-of-Memory) kilitlenmelerini önler
    "vm.min_free_kbytes" = 262144; # 256 MB
  };

  # 3. Ağır yük altında sistemin donmasını engelleyen erken OOM koruması
  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;  # Boş RAM %5'in altına inerse sistemi kilitlemeden müdahale eder
    freeSwapThreshold = 10;
  };
}
