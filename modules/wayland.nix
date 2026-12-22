{ config, pkgs, ... }:

{
  # 1. Wayland Protokolleri ve NVIDIA Köprü Paketleri
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      egl-wayland
      wayland-protocols
    ];
  };

  # 2. Doğal Wayland, Kesirli Ölçekleme (%125) ve Oyun Gecikme Değişkenleri
  environment.sessionVariables = {
    XDG_SESSION_TYPE = "wayland";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    GDK_BACKEND = "wayland,x11";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    KWIN_DRM_ALLOW_NVIDIA_COLORSPACE = "1";
  };

  # 3. XDG Desktop Portal (Wayland ekran paylaşımı ve dosya seçici)
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  # 4. Wayland Tanı, Pano ve Ekran Araçları
  environment.systemPackages = with pkgs; [
    wayland-utils
    wl-clipboard
    wev
  ];
}
