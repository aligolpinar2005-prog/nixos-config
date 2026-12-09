{ config, pkgs, lib, ... }:

{
  services.flatpak.enable = true;

  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };

  users.extraGroups.vboxusers.members = [ "hicabi" ];
}
