{ config, pkgs, lib, ... }:

{
  home.username = "hicabi";
  home.homeDirectory = "/home/hicabi";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  programs.firefox = {
    enable = true;
    profiles.default = {
      isDefault = true;
      settings = {
        "media.ffmpeg.vaapi.enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
        "media.av1.enabled" = true;
        "gfx.webrender.all" = true;
      };
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "aligolpinar2005-prog";
        email = "aligolpinar2005@gmail.com";
      };
    };
  };

  programs.bash = {
    enable = true;
    initExtra = ''
      fastfetch
    '';
    shellAliases = {
      ll = "ls -la";
      nixos-apply = "cd /etc/nixos && sudo nixos-rebuild switch --flake .#nixos";
      nixos-update = "cd /etc/nixos && nix flake update && sudo nixos-rebuild switch --flake .#nixos";
      nixos-push = "cd /etc/nixos && git add . && git commit -m 'NixOS guncelleme' && git push";
      nixos-clean = "sudo nix-collect-garbage --delete-older-than 7d";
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
  ];
}
