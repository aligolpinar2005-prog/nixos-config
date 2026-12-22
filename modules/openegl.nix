{ config, pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libglvnd
      egl-wayland
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      libglvnd
    ];
  };

  environment.sessionVariables = {
    __EGL_VENDOR_LIBRARY_FILENAMES = "/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json";
    GBM_BACKEND = "nvidia-drm";
  };
}
