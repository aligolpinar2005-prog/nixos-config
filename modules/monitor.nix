{ config, lib, pkgs, ... }:

{
  # 1. Erken Aşama (Plymouth / TTY / Wayland) Ekran Çözünürlüğü ve Yenileme Hızı
  # Not: Monitörünüz DP-1 yerine HDMI-A-1 üzerinden bağlıysa 'DP-1' kısmını 'HDMI-A-1' yapın
  boot.kernelParams = [
    "video=DP-1:1920x1080@144"
  ];

  # 2. Donanımsal Monitör Kontrolü (DDC/CI - Parlaklık, Kontrast, Giriş Seçimi)
  # Masaüstünden yazılım üzerinden monitör ayarlarını yönetmenizi sağlar
  hardware.i2c.enable = true;

  # I2C cihazlarına kullanıcı grubu (i2c) için erişim izni
  services.udev.extraRules = ''
    KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
  '';

  # 3. Renk Profili (ICC) ve Ekran Kalibrasyon Servisi
  services.colord.enable = true;

  # 4. Monitör Yönetim, Test ve Kalibrasyon Araçları
  environment.systemPackages = with pkgs; [
    ddcutil     # Komut satırından monitör parlaklık/kontrast kontrolü
    ddccontrol  # Ek DDC/CI araçları
    edid-decode # Monitörün EDID (çözünürlük, VRR aralığı, renk uzayı) bilgisini okur
  ];
}
