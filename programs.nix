{ config, pkgs, lib, ... }:

{
  # Firefox ve Donanım Hızlandırma Politikaları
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

  # Oyun Performans Optimizasyonu ve AppImage Desteği
  programs.gamemode.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Donanım Hızlandırma ve Wayland Ortam Değişkenleri
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";           # RTX 4060 için doğrudan bellek erişimi
    MOZ_DISABLE_RDD_SANDBOX = "1";    # Firefox'ta VA-API video çözme için gerekli
    VDPAU_DRIVER = "nvidia";
    NIXOS_OZONE_WL = "1";
  };

  environment.etc."yt-dlp.conf".text = ''
    --embed-thumbnail
    --embed-metadata
    --remux-video mp4
    -o "%(title)s [%(id)s].%(ext)s"
  '';

  # Sistem Paketleri
  environment.systemPackages = with pkgs; [
    git
    usbutils               # lsusb komutu için
    nvme-cli
    smartmontools
    lm_sensors             # Ryzen 5 7600 (k10temp) sıcaklık sensörleri
    gearlever              # AppImage yöneticisi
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
    handbrake
    converseen
    hunspellDicts.tr_TR
    telegram-desktop
    bat
    net-tools
    dnslookup
    python3
    ripgrep
    (lutris.override {
      extraLibraries = pkgs: [
        pkgs.libadwaita
        pkgs.gtk3
      ];
    })
    protonup-qt
    mangohud
    kdePackages.kasts
    # Medya Codecleri ve Donanım Hızlandırma Araçları
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    nvtopPackages.nvidia   # GPU video motoru ve kullanım takibi
    mpv
    vlc
  ];
}
