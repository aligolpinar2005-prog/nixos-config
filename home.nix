{ config, pkgs, ... }:

{
  imports = [
    ./browsers.nix
  ];

  home.username = "hicabi";
  home.homeDirectory = "/home/hicabi";

  # Kullanıcı düzeyinde temel uygulamalar
  home.packages = with pkgs; [
    vlc
    obs-studio
    mangohud
  ];

  # Git temel ayarları
  programs.git = {
    enable = true;
  };

  # NixOS stateVersion ile aynı tutulmalıdır
  home.stateVersion = "26.11";
}
