{ config, pkgs, lib, inputs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;

  # flake.nix içindeki 'cachyos' girdisiyle eşleşen Zen 4 + LTO çekirdeği
  boot.kernelPackages = inputs.cachyos.legacyPackages.x86_64-linux.linuxPackages-cachyos-latest-lto-zen4;

  boot.kernelParams = [
    "amd_pstate=active"
  ];

  # Gigabyte A620M H sensör ve fan kontrol modülleri
  boot.kernelModules = [ "it87" "k10temp" ];
  boot.extraModprobeConfig = ''
    options it87 ignore_resource_conflict=1
  '';

  powerManagement.enable = true;
  powerManagement.cpuFreqGovernor = "schedutil";


    # Hazır derlenmiş CachyOS çekirdeklerini indirmek için güncel binary cache
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [ "https://cache.lantian.pub/lantian" ];
    extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
  };


  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = lib.mkForce "--delete-older-than 7d";
  };

  nix.optimise.automatic = true;
}
