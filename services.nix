{ config, pkgs, lib, ... }:

{
  # GPU Kontrol Arayüzü (LACT) ve Periyodik SSD TRIM
  services.lact.enable = true;
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };
  # Enable firmware updates.
    services.fwupd.enable = true;

    # Load balancer.
    services.irqbalance.enable = true;

  # KDE Plasma 6 (Wayland Aktif) ve Klavye Düzeni
  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;
  services.displayManager.autoLogin = {
    enable = true;
    user = "hicabi";
  };
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };
  console.keyMap = "trq";

  # Yazdırma ve Ses (PipeWire + Bluetooth Ses Desteği)
  services.printing.enable = false;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true; # Bluetooth kulaklık/hoparlör profilleri (A2DP/HFP) için
  };

  # Bluetooth USB Dongle (ID 33fa:0010 - Barrot BT 5.4) Ayarları
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # Bluetooth cihazlarının pil yüzdesini KDE'de gösterir
      };
    };
  };

  # Barrot BT 5.4 (33fa:0010) dongle'ın USB güç tasarrufu nedeniyle uyumasını/kopmasını önler
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
  '';

  # Kullanıcı Hesabı
  users.users."hicabi" = {
    isNormalUser = true;
    description = "hicabi";
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  # VirtualBox ve Extension Pack
  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };
  users.extraGroups.vboxusers.members = [ "hicabi" ];

  # Flatpak Desteği
  services.flatpak.enable = true;
}
