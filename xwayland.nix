{ config, pkgs, ... }:

{
  # 1. XWayland Sunucusunu Aktif Etme
  programs.xwayland.enable = true;

  # 2. XWayland Donanım Hızlandırma (DRI3 / GLX) ve Ölçekleme Ayarları
  environment.sessionVariables = {
    DISPLAY = ":0";

    # XWayland üzerinde çalışan Wine/Proton ve eski oyunların NVIDIA GPU kullanmasını sağlar
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";

    # XWayland uygulamalarında DRI3 ve Present uzantılarıyla yırtılmayı/gecikmeyi azaltır
    __GL_SYNC_TO_VBLANK = "0";
  };

  # 3. XWayland / X11 Tanı, Klavye ve Pencere Araçları
  environment.systemPackages = with pkgs; [
    xorg.xdpyinfo  # XWayland ekran ve uzantı bilgilerini doğrular
    xorg.xrandr    # XWayland sanal ekran çözünürlüklerini yönetir
    xorg.xwininfo  # Hangi pencerenin XWayland, hangisinin doğal Wayland olduğunu tespit eder
    xclip          # X11 <-> Wayland pano uyumluluğu için
  ];
}
