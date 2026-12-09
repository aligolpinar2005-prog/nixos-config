{ config, pkgs, lib, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [
    "amd_pstate=active"
  ];

  # Gigabyte A620M H sensör ve fan kontrol modülleri
  boot.extraModulePackages = [ config.boot.kernelPackages.it87 ];
  boot.kernelModules = [ "it87" "k10temp" ];
  boot.extraModprobeConfig = ''
    options it87 ignore_resource_conflict=1
  '';

  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = "schedutil";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 7d";
  };

  nix.optimise.automatic = true;
}
