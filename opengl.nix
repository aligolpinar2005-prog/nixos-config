{ config, pkgs, ... }:

{
  # 1. 64-bit ve 32-bit (Steam / Wine / Proton) OpenGL & Vulkan Hızlandırma Katmanı
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libglvnd
      mesa
      vulkan-loader
      vulkan-validation-layers
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      libglvnd
      mesa
      vulkan-loader
    ];
  };

  # 2. NVIDIA OpenGL / GLX / Shader Önbellek ve Performans Değişkenleri
  environment.sessionVariables = {
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json";

    # Oyun ve 3D uygulamalarda takılmaları önlemek için disk üzerinde sınırsız shader önbelleği
    __GL_SHADER_DISK_CACHE = "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";

    # V-Sync ve G-Sync/VRR uyumluluğu
    __GL_GSYNC_ALLOWED = "1";
    __GL_VRR_ALLOWED = "1";
  };

  # 3. OpenGL, EGL ve Vulkan Doğrulama / Test Araçları
  environment.systemPackages = with pkgs; [
    mesa-demos   # glxinfo, glxgears, eglinfo komutları için
    vulkan-tools # vulkaninfo ve vkcube testleri için
  ];
}
