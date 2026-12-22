{ config, pkgs, ... }:

{
  # 1. USB Cihazları İçin Güç Tasarrufu (Autosuspend) ve Uyanma Kuralları
  services.udev.extraRules = ''
    # Xenta 2.4GHz Wireless Optical Mouse (1d57:130f) - Takılma ve gecikmeyi önler
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="1d57", ATTR{idProduct}=="130f", TEST=="power/control", ATTR{power/control}="on"
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="1d57", ATTR{idProduct}=="130f", TEST=="power/autosuspend", ATTR{power/autosuspend}="-1"
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="1d57", ATTR{idProduct}=="130f", TEST=="power/wakeup", ATTR{power/wakeup}="enabled"

    # USB Klavye (c0f4:0ff5) - Tuş gecikmesini önler ve uykudan uyandırmayı açar
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="c0f4", ATTR{idProduct}=="0ff5", TEST=="power/control", ATTR{power/control}="on"
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="c0f4", ATTR{idProduct}=="0ff5", TEST=="power/wakeup", ATTR{power/wakeup}="enabled"

    # ITE Tech RGB LED Controller (048d:5702) - OpenRGB kullanıcı erişimi ve kararlılık
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="048d", ATTR{idProduct}=="5702", MODE="0666", TEST=="power/control", ATTR{power/control}="on"

    # Bluetooth Dongle (33fa:0010) - Bağlantı kopmalarını önlemek için autosuspend kapalı
    ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", TEST=="power/control", ATTR{power/control}="on"
  '';

  # 2. Bluetooth Donanım Desteği (33fa:0010 adaptörü için)
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Pil yüzdesi göstergesi gibi modern özellikleri açar
        FastConnectable = true;
      };
    };
  };

  # Masaüstü Bluetooth yöneticisi
  services.blueman.enable = true;

  # 3. USB Tanı ve Kontrol Araçları (lsusb vb.)
  environment.systemPackages = with pkgs; [
    usbutils
  ];
}
