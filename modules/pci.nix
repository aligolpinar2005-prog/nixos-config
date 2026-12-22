{ config, lib, pkgs, ... }:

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

  # 3. Masaüstü Sistemlerde PCIe Ses Kartı / USB / Wi-Fi Uyku Kopmalarını Önleme
  powerManagement.powertop.enable = false;
}
