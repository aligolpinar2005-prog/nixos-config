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

  # 2. NVIDIA Vulkan ICD ve Shader Önbellek Değişkenleri
  environment.sessionVariables = {
    # Uygulamaların doğrudan NVIDIA Vulkan sürücüsünü kullanmasını sağlar
    VK_ICD_FILENAMES = "/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.x86_64.json";

    # DXVK / VKD3D oyunlarında gölgelendirici derleme takılmalarını (stutter) azaltır
    __GL_SHADER_DISK_CACHE = "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  # 3. Vulkan Test ve Bilgi Araçları (vulkaninfo, vkcube vb.)
  environment.systemPackages = with pkgs; [
    vulkan-tools
    vulkan-headers
  ];
}
