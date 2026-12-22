{ config, pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver
      libva-utils
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

 hardware.nvidia = {
  open = true; # RTX 4060 (Ada Lovelace) için açık kaynak çekirdek modülü
  modesetting.enable = true;
  powerManagement.enable = true;
  nvidiaSettings = true;
  package = config.boot.kernelPackages.nvidia_x11;
};


  # VA-API ve Wayland tarayıcı değişkenleri
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    MOZ_DISABLE_RDD_SANDBOX = "1";
  };
}
