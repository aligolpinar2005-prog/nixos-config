{ config, pkgs, ... }:

{
  # 1. OpenCL ICD Yükleyicisi, NVIDIA OpenCL ve CPU Yedek (PoCL) Platformu
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      ocl-icd # OpenCL ICD Loader
      pocl    # Ryzen 5 7600 için CPU tabanlı OpenCL 3.0 desteği (NULL platform & fallback çözer)
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      ocl-icd
    ];
  };

  # 2. OpenCL Tanı ve Geliştirme Araçları
  environment.systemPackages = with pkgs; [
    clinfo
    opencl-headers
  ];

  # 3. ICD Dizinini Sistem Genelinde Tanımlama (Hem NVIDIA hem PoCL ICD dosyalarını kapsar)
  environment.variables = {
    OCL_ICD_VENDORS = "/run/opengl-driver/etc/OpenCL/vendors";
  };
}
