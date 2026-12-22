{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    # Donanım ve Sistem Modülleri
    ./modules/bellek.nix
    ./modules/dil.nix
    ./modules/disk.nix
    ./modules/cpu.nix
    ./modules/gpu.nix
    ./modules/kesme.nix
    ./modules/monitor.nix
    ./modules/opencl.nix
    ./modules/openegl.nix
    ./modules/opengl.nix
    ./modules/pci.nix
    ./modules/pencere.nix
    ./modules/ses.nix
    ./modules/usb.nix
    ./modules/vulkan.nix
    ./modules/wall.nix
    ./modules/wayland.nix
    ./modules/xwayland.nix
  ];

  # Önyükleyici (UEFI / systemd-boot)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Ağ ve Yerelleştirme (Türkiye / İzmir)
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;


  # Flake ve Nix Ayarları
    nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    substituters = [
      "https://nixos.org"
      "https://xuyh0120.win"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc="
    ];
  };

  nixpkgs.config.allowUnfree = true;

  # Kullanıcı Tanımı (hicabi)
  # Not: monitor.nix (i2c), ses.nix (audio/rtkit) ve gpu.nix (video/render) için gerekli tüm gruplar eklendi
  users.users.hicabi = {
    isNormalUser = true;
    description = "Hicabi";
    extraGroups = [ "wheel" "networkmanager" "video" "render" "audio" "i2c" "input" ];
    shell = pkgs.bash;
  };

  # Alt modüllerdeki (gpu, opengl, openegl, vulkan, wayland, xwayland) ortak değişkenlerin
  # "attribute already defined" hatası vermemesi için güvenli varsayılanlar:
  environment.sessionVariables = {
    __GLX_VENDOR_LIBRARY_NAME = lib.mkForce "nvidia";
    __EGL_VENDOR_LIBRARY_FILENAMES = lib.mkForce "/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json";
    GBM_BACKEND = lib.mkForce "nvidia-drm";
    __GL_SHADER_DISK_CACHE = lib.mkForce "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = lib.mkForce "1";
    XDG_SESSION_TYPE = lib.mkForce "wayland";
    QT_QPA_PLATFORM = lib.mkForce "wayland;xcb";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = lib.mkForce "1";
    GDK_BACKEND = lib.mkForce "wayland,x11";
    SDL_VIDEODRIVER = lib.mkForce "wayland";
    CLUTTER_BACKEND = lib.mkForce "wayland";
  };

  # Temel Sistem Paketleri
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    htop
    btop
    fastfetch
  ];

  # Kurulu NixOS sürümünüze göre değiştirin (genellikle 24.11, 25.05 veya 26.11)
  system.stateVersion = "26.11";
}
