{ config, pkgs, ... }:

{
  # 1. Wayland Protokolleri, DMA-BUF ve NVIDIA Köprü Paketleri
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      egl-wayland          # Wayland <-> NVIDIA EGL tampon paylaşımı (zwp_linux_dmabuf)
      wayland-protocols    # wp_tearing_control, wp_fractional_scale, wp_color_manager desteği
    ];
  };

  # 2. Doğal Wayland, Kesirli Ölçekleme (%125) ve Oyun Gecikme Değişkenleri
  environment.sessionVariables = {
    XDG_SESSION_TYPE = "wayland";

    # Qt, GTK, SDL ve Electron uygulamalarını XWayland yerine doğal Wayland'de çalıştırır
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";

    # NVIDIA + KWin Wayland kare zamanlaması ve yırtılma kontrolü (Tearing / VRR)
    KWIN_DRM_ALLOW_NVIDIA_COLORSPACE = "1";
  };

  # 3. XDG Desktop Portal (Wayland ekran paylaşımı, dosya seçici ve ekran görüntüsü)
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  # 4. Wayland Tanı, Pano ve Ekran Araçları
  environment.systemPackages = with pkgs; [
    wayland-utils # wayland-info komutu
    wl-clipboard  # wl-copy / wl-paste pano araçları
    wev           # Wayland klavye ve fare olaylarını (wp_pointer_warp vb.) test eder
  ];
}
