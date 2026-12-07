{ config, pkgs, lib, ... }:

{
  programs.firefox = {
    enable = true;
    preferences = {
      "media.ffmpeg.vaapi.enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
      "media.av1.enabled" = true;
      "gfx.webrender.all" = true;
    };
  };

  programs.git = {
    enable = true;
    config = {
      user.name = "aligolpinar2005-prog";
      user.email = "aligolpinar2005@gmail.com";
    };
  };

  programs.bash = {
    interactiveShellInit = ''
      fastfetch
    '';
    shellAliases = {
      nixos-apply = "cd /etc/nixos && sudo nixos-rebuild switch";
      nixos-update = "cd /etc/nixos && sudo nix-channel --update && sudo nixos-rebuild switch";
      nixos-push = "cd /etc/nixos && git add . && git commit -m 'NixOS guncelleme' && git push";
      nixos-clean = "sudo nix-collect-garbage --delete-older-than 7d";
      ll = "ls -la";
    };
  };

  programs.gamemode.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    VDPAU_DRIVER = "nvidia";
    NIXOS_OZONE_WL = "1";
  };

  environment.etc."yt-dlp.conf".text = ''
    --embed-thumbnail
    --embed-metadata
    --remux-video mp4
    -o "%(title)s [%(id)s].%(ext)s"
  '';

  environment.systemPackages = with pkgs; [
    git
    usbutils
    nvme-cli
    smartmontools
    lm_sensors
    gearlever
    android-tools
    kdePackages.filelight
    kdePackages.kate
    kdePackages.ark
    kdePackages.partitionmanager
    unzip
    p7zip
    fastfetch
    btop
    google-chrome
    video-downloader
    libreoffice-qt
    rclone
    obsidian
    nix-index
    comma
    alejandra
    manix
    pciutils
    wget
    aria2
    yt-dlp
    (lutris.override {
      extraLibraries = pkgs: [
        pkgs.libadwaita
        pkgs.gtk3
      ];
    })
    protonup-qt
    mangohud
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    pkgs.nvtopPackages.nvidia
    mpv
    vlc
  ];
}
