{ config, pkgs, lib, ... }:

{
  services.lact.enable = true;
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  networking.networkmanager.enable = true;

  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.autoLogin = {
    enable = true;
    user = "hicabi";
  };
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };
  console.keyMap = "trq";

  services.printing.enable = false;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
      };
    };
  };
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
  '';

  users.users."hicabi" = {
    isNormalUser = true;
    description = "hicabi";
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };
  users.extraGroups.vboxusers.members = [ "hicabi" ];

  services.flatpak.enable = true;
}
