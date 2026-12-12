{ config, pkgs, lib, ... }:

{
  imports = [
    ./programs/bash.nix
    ./programs/firefox.nix
  ];

  home.username = "hicabi";
  home.homeDirectory = "/home/hicabi";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
    programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };
    };
  };


  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user = {
        name = "aligolpinar2005-prog";
        email = "aligolpinar2005@gmail.com";
      };
    };
  };


  xdg.configFile."yt-dlp/config".text = ''
    --embed-thumbnail
    --embed-metadata
    --remux-video mp4
    -o "%(title)s [%(id)s].%(ext)s"
  '';

  home.packages = with pkgs; [
    google-chrome
    telegram-desktop
    yt-dlp
    rclone
  ];
}
