{ config, pkgs, lib, ... }:

{
  # =========================================================================
  # 1. SİSTEM VE KULLANICI PROGRAMLARI
  # =========================================================================

  # Firefox Tarayıcı ve Donanım Hızlandırma Sürücü Politikaları
  programs.firefox = {
    enable = true;
    preferences = {
      "media.ffmpeg.vaapi.enabled" = true;          # RTX 4060 VA-API video hızlandırmasını açar
      "media.hardware-video-decoding.force-enabled" = true; # Donanımsal çözmeyi zorlar
      "media.av1.enabled" = true;                   # AV1 video formatı desteği
      "gfx.webrender.all" = true;                    # Arayüzü tamamen ekran kartına çizdirir
    };
  };

  # Git Versiyon Kontrol Sistemi Ayarları
  programs.git = {
    enable = true;
    config = {
      user.name = "aligolpinar2005-prog";
      user.email = "aligolpinar2005@gmail.com";
    };
  };

  # Bash Kabuğu Özelleştirmeleri ve Takma Adlar (Aliases)
  programs.bash = {
    interactiveShellInit = ''
      fastfetch # Terminal her açıldığında sistem özetini gösterir
    '';
    shellAliases = {
      ll = "ls -la";
      nixos-apply = "cd /etc/nixos && sudo nixos-rebuild switch";
      nixos-update = "cd /etc/nixos && sudo nix-channel --update && sudo nixos-rebuild switch";
      nixos-push = "cd /etc/nixos && git add . && git commit -m 'NixOS guncelleme' && git push";
      nixos-clean = "sudo nix-collect-garbage --delete-older-than 7d";
    };
  };

  # Oyun Performansı Optimizasyonu (Feral GameMode)
  programs.gamemode.enable = true;

  # AppImage Paket Desteği (GearLever vb. uygulamalar için binfmt entegrasyonu)
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # =========================================================================
  # 2. ORTAM DEĞİŞKENLERİ (ENVIRONMENT VARIABLES)
  # =========================================================================

  # Donanım Hızlandırma ve Wayland Global Değişkenleri
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";           # RTX 4060 için doğrudan bellek erişimi (Sıfır gecikme)
    MOZ_DISABLE_RDD_SANDBOX = "1";    # Firefox'ta VA-API video çözebilmek için sandbox'ı esnetir
    VDPAU_DRIVER = "nvidia";
    NIXOS_OZONE_WL = "1";             # Tüm Elektron/Chromium uygulamalarını saf Wayland moduna zorlar
  };

  # Global yt-dlp Konfigürasyonu
  environment.etc."yt-dlp.conf".text = ''
    --embed-thumbnail
    --embed-metadata
    --remux-video mp4
    -o "%(title)s [%(id)s].%(ext)s"
  '';

  # =========================================================================
  # 3. SİSTEM GENELİ PAKET LİSTESİ (systemPackages)
  # =========================================================================
  environment.systemPackages = with pkgs; [
    # Temel Sistem ve Donanım Analiz Araçları
    git
    usbutils               # lsusb komutu için
    pciutils               # lspci komutu için
    nvme-cli               # Ana Phison NVMe SSD kontrolü için
    smartmontools          # Disk sağlığı izleme
    lm_sensors             # Ryzen 5 7600 (k10temp) sıcaklık sensörleri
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

    # NixOS Yardımcı ve Arama Araçları
    nix-index              # Sistemde olmayan komutların hangi pakette olduğunu bulur
    comma                  # Paket kurmadan 'nix-shell' mantığıyla komut çalıştırmayı sağlar (, fastfetch gibi)
    alejandra              # Nix kodlarınızı standart biçimde otomatik hizalar/formatlar
    manix                  # NixOS dökümantasyon arama aracı

    # Masaüstü, Ofis ve Kişisel Üretkenlik
    google-chrome
    telegram-desktop
    libreoffice-qt
    rclone                 # Bulut depolama senkronizasyonu
    hunspellDicts.tr_TR    # Ofis ve sistem için Türkçe imla kılavuzu

    # KDE Plasma Entegre Araçları
    kdePackages.filelight       # Disk kullanım görselleştirme
    kdePackages.kate            # Gelişmiş metin editörü
    kdePackages.ark             # Arşiv yöneticisi
    kdePackages.partitionmanager # Grafiksel disk bölümleme aracı
    kdePackages.kasts           # Podcast istemcisi
    kdePackages.plasma-desktop
    # Multimedya ve Video Düzenleme/İndirme Araçları
    video-downloader
    yt-dlp
    handbrake              # Video dönüştürücü
    converseen             # Toplu resim formatı dönüştürücü
    mpv
    vlc

    # Oyun Araçları ve Başlatıcılar
    protonup-qt            # Steam/Lutris için güncel GE-Proton indirme aracı
    mangohud               # Oyun içi FPS, sıcaklık ve GPU/CPU takip arayüzü
    (lutris.override {     # Gerekli GTK kütüphaneleriyle optimize edilmiş Lutris
      extraLibraries = pkgs: [
        pkgs.libadwaita
        pkgs.gtk3
      ];
    })
    gearlever              # AppImage paketlerini sisteme entegre eden harika arayüz
    # Gelişmiş Medya Codecleri ve Sürücü Altyapısı
    ffmpeg-full
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    nvtopPackages.nvidia   # RTX 4060 video motoru ve VRAM kullanımını terminalde izleme aracı
  ];

  # =========================================================================
  # 4. OVERLAYS (UYGULAMA KATMAN ÖZELLEŞTİRMELERİ)
  # =========================================================================
  nixpkgs.overlays = [
    # 1. Katman: Sistem Performansını Etkileyen Gereksiz KDE Akonadi/PIM Servislerini Boşa Çıkarma
    (final: prev:
      let
        pimPackages = [
          "akonadi" "akonadi-calendar" "akonadi-contacts" "akonadi-import-wizard"
          "akonadi-mime" "akonadi-notes" "akonadi-search" "akonadiconsole"
          "akregator" "grantlee-editor" "itinerary" "kaddressbook" "kalarm"
          "kdepim-addons" "kdepim-runtime" "kleopatra" "kmail"
          "kmail-account-wizard" "kontact" "korganizer" "ktnef"
          "mbox-importer" "merkuro" "pim-data-exporter" "pim-sieve-editor"
          "zanshin"
        ];
      in
      {
        kdePackages = prev.kdePackages.overrideScope (kfinal: kprev:
          prev.lib.genAttrs pimPackages (_: prev.emptyDirectory)
        );
      })

    # 2. Katman: Google Chrome'u Saf Wayland ve Vulkan/VA-API Donanım Hızlandırma ile Çalıştırma
    (final: prev: {
      google-chrome = prev.google-chrome.override {
        commandLineArgs = [
          "--ozone-platform-hint=auto"
          "--enable-features=VaapiVideoDecodeLinuxGL"
          "--use-gl=angle"
          "--use-angle=vulkan"
        ];
      };
    })
  ];
}
