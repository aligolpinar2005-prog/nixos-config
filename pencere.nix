{ config, pkgs, ... }:

{
  # 1. X11 / XWayland ve Wayland Ekran Sunucusu Temeli
  services.xserver.enable = true;

  # 2. Görüntü Yöneticisi (SDDM - Doğal Wayland Modunda)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # 3. Masaüstü Ortamı ve Pencere Yöneticisi (KDE Plasma 6 / KWin Wayland)
  services.desktopManager.plasma6.enable = true;

  # 4. Wayland Uygulama Uyumluluğu ve XDG Portal Entegrasyonu
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  # Qt, GTK ve Electron uygulamalarının doğal Wayland kullanmasını sağlar
  environment.sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    XDG_SESSION_TYPE = "wayland";
  };

  # 5. Wayland Pano (Clipboard), Ekran Görüntüsü ve Pencere Araçları
  environment.systemPackages = with pkgs; [
    wl-clipboard
    wayland-utils # wayland-info komutu ile Wayland protokollerini doğrular
  ];
}
