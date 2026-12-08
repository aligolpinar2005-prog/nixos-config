{ config, pkgs, lib, ... }:

{
  # Ücretli/Kapalı kaynak paketlere izin ver (NVIDIA sürücüleri için zorunlu)
  nixpkgs.config.allowUnfree = true;

  # Ekran Kartı Sürücü Tanımlaması
  services.xserver.videoDrivers = [ "nvidia" ];

  # Donanım Donanım Yazılımları (Firmware)
  hardware.firmware = [ pkgs.linux-firmware ];
  hardware.enableRedistributableFirmware = true;

  # Grafik ve Donanım Hızlandırma Sürücüleri (VA-API / VDPAU)
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # 32-bit oyunlar ve Steam uyumluluğu için
    extraPackages = with pkgs; [
      nvidia-vaapi-driver    # NVIDIA RTX 4060 VA-API desteği (Tarayıcıda video hızlandırma)
      libvdpau-va-gl         # VDPAU -> OpenGL/VA-API köprüsü
      libva-vdpau-driver     # Güncel VDPAU sürücüsü
      libva                  # Video Acceleration API ana kütüphanesi
      libva-utils            # 'vainfo' ile doğrulama yapabilmek için araçlar
      mesa                   # Ryzen 5 7600 dahili Radeon iGPU (Apu) temel desteği
    ];
  };

  # Detaylı NVIDIA Sürücü Ayarları
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = true;             # RTX 4060 (Ada Lovelace) için resmi açık kaynak çekirdek modülü
    nvidiaSettings = true;   # nvidia-settings kontrol paneli uygulaması
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
}
