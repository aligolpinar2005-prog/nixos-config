{ config, pkgs, ... }:

{
  # 1. XWayland Sunucusunu Aktif Etme
  programs.xwayland.enable = true;

  # 2. XWayland Performans Değişkenleri
  # (__GLX_VENDOR_LIBRARY_NAME opengl.nix üzerinden devralınır; DISPLAY dinamik bırakıldı)
  environment.sessionVariables = {
    __GL_SYNC_TO_VBLANK = "0";
  };

  # 3. XWayland / X11 Tanı, Klavye ve Pencere Araçları
  environment.systemPackages = with pkgs; [
    xorg.xdpyinfo
    xorg.xrandr
    xorg.xwininfo
    xclip
  ];
}
