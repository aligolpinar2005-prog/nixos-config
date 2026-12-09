{ config, pkgs, lib, ... }:

{
  imports = [
    ../../hardware/gpu.nix
    ../../hardware/bluetooth.nix
    ../../hardware/storage-power.nix

    ../../modules/boot-kernel.nix
    ../../modules/desktop-plasma.nix
    ../../modules/audio-pipewire.nix
    ../../modules/virtualization.nix
    ../../modules/framewidge.nix
    ../../programs/system-packages.nix
    ../../programs/overlays.nix
  ];

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Istanbul";

  i18n.defaultLocale = "tr_TR.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "tr_TR.UTF-8";
    LC_IDENTIFICATION = "tr_TR.UTF-8";
    LC_MEASUREMENT = "tr_TR.UTF-8";
    LC_MONETARY = "tr_TR.UTF-8";
    LC_NAME = "tr_TR.UTF-8";
    LC_NUMERIC = "tr_TR.UTF-8";
    LC_PAPER = "tr_TR.UTF-8";
    LC_TELEPHONE = "tr_TR.UTF-8";
    LC_TIME = "tr_TR.UTF-8";
  };

  fileSystems."/run/media/hicabi/Ventoy" = {
    device = "/dev/disk/by-uuid/3751-A5CF";
    fsType = "exfat";
    options = [
      "users"
      "nofail"
      "uid=1000"
      "gid=100"
      "dmask=000"
      "fmask=111"
    ];
  };

  users.users."hicabi" = {
    isNormalUser = true;
    description = "hicabi";
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  system.stateVersion = "26.11";
}
