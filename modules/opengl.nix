{ config, pkgs, ... }:

{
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

  environment.sessionVariables = {
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";

    # Oyun ve 3D uygulamalarda takılmaları önlemek için disk üzerinde sınırsız shader önbelleği
    __GL_SHADER_DISK_CACHE = "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";

    # V-Sync ve G-Sync/VRR uyumluluğu
    __GL_GSYNC_ALLOWED = "1";
    __GL_VRR_ALLOWED = "1";
  };

  environment.systemPackages = with pkgs; [
    mesa-demos
    vulkan-tools
  ];
}
