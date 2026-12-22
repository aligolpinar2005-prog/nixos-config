{ config, pkgs, ... }:

{
  # 1. PCIe / IOMMU ve Güç Yönetimi Çekirdek Parametreleri
  # wall.nix içindeki güvenlik ayarları ve RTX 4060 ile tam uyumludur
  boot.kernelParams = [
    "amd_iommu=on"        # AMD Donanımsal IOMMU / DMA korumasını aktif tutar
    "iommu=pt"            # Yerel cihazlar (RTX 4060 ve NVMe) için gecikmeyi sıfıra indirir (Pass-Through)
    "pcie_aspm=default"   # BIOS'un belirlediği kararlı PCIe güç yönetimini korur
  ];

  # 2. PCI Donanım Tanımlama Veritabanı ve Yönetim Araçları (lspci vb.)
  environment.systemPackages = with pkgs; [
    pciutils
  ];

  # 3. Çok Çekirdekli İşlemcilerde (Ryzen 5 7600) PCIe Kesme (IRQ) Dengelemesi
  # Ağ kartı, NVMe ve GPU kesmelerini 12 izleğe dengeli dağıtarak takılmaları önler
  services.irqbalance.enable = true;

  # 4. NVMe SSD ve PCIe Depolama I/O Zamanlayıcı Optimizasyonu
  # NVMe SSD'ler donanımsal çoklu kuyruk kullandığı için 'none' en hızlı ve kararlı seçenektir
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="nvme[0-9]*n[0-9]*", ATTR{queue/scheduler}="none"
  '';

  # 5. Masaüstü Sistemlerde PCIe Ses Kartı / USB / Wi-Fi Uyku Kopmalarını Önleme
  powerManagement.powertop.enable = false;
}
