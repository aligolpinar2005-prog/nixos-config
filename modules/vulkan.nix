{ config, pkgs, ... }:

{
  # 1. 64-bit ve 32-bit Vulkan ICD Yükleyici ve Doğrulama Katmanları
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-validation-layers
      vulkan-extension-layer
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      vulkan-loader
      vulkan-validation-layers
    ];
  };

  # 2. Hem 64-bit hem 32-bit (Steam/Proton) NVIDIA Vulkan ICD Tanımı
  # (Shader önbellek değişkenleri opengl.nix üzerinden devralınır)
  environment.sessionVariables = {
    VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.x86_64.json:/run/opengl-driver-32/share/vulkan/icd.d/nvidia_icd.i686.json";
  };

  # 3. Vulkan Test ve Bilgi Araçları
  environment.systemPackages = with pkgs; [
    vulkan-tools
    vulkan-headers
  ];
}
