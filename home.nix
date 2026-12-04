{ config, pkgs, ... }:

{
  home.username = "hicabi";
  home.homeDirectory = "/home/hicabi";
  home.stateVersion = "26.11";

  # Kullanıcı Paketleri
  home.packages = with pkgs; [
    kdePackages.kate
    kdePackages.ark        # KDE arşiv yöneticisi (unzip/7z/rar entegrasyonu için)
    unzip
    p7zip
    fastfetch
    btop                   # Modern terminal sistem/RAM/CPU izleyicisi

    # Oyun & Lutris Araçları
    (lutris.override {
      extraLibraries = pkgs: [
        pkgs.libadwaita
        pkgs.gtk3
      ];
    })
    protonup-qt            # GE-Proton ve Wine-GE sürümlerini yönetmek için grafik arayüz
    mangohud               # Oyun içi FPS, CPU/GPU sıcaklık ve kullanım göstergesi
  ];

  # Google Chrome (RTX 4060 Wayland + VA-API Donanım Hızlandırmalı)
  programs.google-chrome = {
    enable = true;
    commandLineArgs = [
      "--ozone-platform-hint=auto"                # KDE Plasma 6 Wayland üzerinde keskin görüntü
      "--enable-features=VaapiVideoDecodeLinuxGL" # RTX 4060 GPU video hızlandırma
      "--use-gl=angle"
      "--use-angle=vulkan"
    ];
  };

  # Git Yapılandırması
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "aligolpinar2005-prog";
        email = "aligolpinar2005@gmail.com";
      };
    };
  };

  # Bash Kabuk Kısayolları (/etc/nixos üzerinde çalışır)
  programs.bash = {
    enable = true;

    # Terminal açıldığında otomatik olarak fastfetch çalıştırır
    initExtra = ''
      fastfetch
    '';

    shellAliases = {
      nixos-apply = "cd /etc/nixos && sudo nixos-rebuild switch";
      nixos-update = "cd /etc/nixos && sudo nix-channel --update && sudo nixos-rebuild switch";
      nixos-push = "cd /etc/nixos && git add . && git commit -m 'NixOS guncelleme' && git push";
      ll = "ls -la";
    };
  };

  programs.home-manager.enable = true;
  programs.yt-dlp = {
    enable = true;
    settings = {
      embed-thumbnail = true;
      embed-metadata = true;
      remux-video = "mp4";
      output = "%(title)s [%(id)s].%(ext)s";
    };
  };
}
