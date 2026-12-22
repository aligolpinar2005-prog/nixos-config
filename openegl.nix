{ config, pkgs, ... }:

{
  # 1. 64-bit ve 32-bit EGL / OpenGL ES 3.2 Kütüphaneleri
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libglvnd
      egl-wayland # Wayland compositor (KWin/GNOME) ile NVIDIA EGL köprüsü
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      libglvnd
    ];
  };

  # 2. NVIDIA EGL & OpenGL ES Oturum Değişkenleri
  environment.sessionVariables = {
    # EGL uygulamalarının Mesa yerine doğrudan NVIDIA sürücüsünü kullanmasını sağlar
    __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json";

    # Wayland üzerinde EGL/DMA-BUF tampon paylaşımını zorunlu kılar
    GBM_BACKEND = "nvidia-drm";

    # OpenGL ES / ANGLE tabanlı uygulamalar için shader önbellekleme
    __GL_SHADER_DISK_CACHE = "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  # 3. EGL ve OpenGL ES Tanı / Test Araçları
  environment.systemPackages = with pkgs; [
    mesa-demos # eglinfo ve es2_info komutları için
  ];
}
