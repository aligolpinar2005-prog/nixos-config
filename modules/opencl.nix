{ config, pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      ocl-icd
      pocl
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      ocl-icd
    ];
  };

  environment.systemPackages = with pkgs; [
    clinfo
    opencl-headers
  ];

  environment.variables = {
    OCL_ICD_VENDORS = "/run/opengl-driver/etc/OpenCL/vendors";
  };
}
