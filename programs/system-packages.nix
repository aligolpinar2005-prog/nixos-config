{ config, pkgs, lib, ... }:

{
  programs.gamemode.enable = true;
  programs.coolercontrol.enable = true;

  # Dışarıdan indirilen hazır Linux binary'lerini çalıştırma desteği
  programs.nix-ld.enable = true;

  # Steam ve oyun kolu udev kuralları
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };
  services.udev.packages = with pkgs; [
    game-devices-udev-rules
  ];

  # Geliştirici ortamı otomasyonu
  programs.direnv.enable = true;

  # XDG Portal ve Secret Service (Flatpak ve masaüstü uygulamaları için)
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;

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

  environment.systemPackages = with pkgs; [
    # Temel Sistem ve Donanım Analizi
    git
    usbutils
    pciutils
    nvme-cli
    smartmontools
    lm_sensors
    p7zip
    unzip
    wget
    aria2
    net-tools
    dnslookup
    ripgrep
    python3
    bat
    btop
    fastfetch
    cava
    antigravity-cli
    opencode
    localsend
    fuse
    ananicy-rules-cachyos
    obs-studio
    vscode
    putty
    whatsie

    # NixOS Araçları
    nix-index
    comma
    alejandra
    manix

    # Masaüstü ve Ofis
    libreoffice-qt
    rclone
    hunspellDicts.tr_TR

    # KDE Plasma Araçları
    kdePackages.filelight
    kdePackages.kate
    kdePackages.ark
    kdePackages.partitionmanager
    kdePackages.kasts
    kdePackages.qtwebsockets
    kdePackages.kdeconnect-kde

    # Multimedya ve Medya Codecleri
    video-downloader
    handbrake
    converseen
    mpv
    vlc
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    nvtop

    # Oyun Araçları
    protonup-qt
    mangohud
    (lutris.override {
      extraLibraries = pkgs: [
        pkgs.libadwaita
        pkgs.gtk3
      ];
    })
    gearlever
  ];
}
