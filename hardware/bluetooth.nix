{ config, pkgs, lib, ... }:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
      };
    };
  };

  # Barrot BT 5.4 USB Dongle (ID 33fa:0010) uyku/kopma engeli
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
  '';
}
