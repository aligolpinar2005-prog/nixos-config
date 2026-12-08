{ config, pkgs, lib, ... }:

{
  # =========================================================================
  # 1. SİSTEM OPTİMİZASYONLARI VE DONANIM SERVİSLERİ
  # =========================================================================

  # LACT: Linux AMD/NVIDIA Ekran Kartı Kontrol ve Hız Aşırtma (Overclock) Arayüzü Servisi
  services.lact.enable = true;

  # SSD Sağlığı İçin Haftalık TRIM İşlemi (Phison ve Diğer SSD Ömrünü Uzatır)
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # Anakart ve Donanım Donanım Yazılımı (Firmware) Güncelleme Servisi
  services.fwupd.enable = true;

  # irqbalance: Donanım kesmelerini (IRQ) Ryzen 5 7600 çekirdeklerine dengeli dağıtarak yükü hafifletir
  services.irqbalance.enable = true;

  # Otomatik Çöp Toplama (Garbage Collection) ve Disk Temizliği
  nix.gc = {
    automatic = true;
    dates = "weekly"; # Haftada bir eski sistem kalıntılarını temizler
    options = lib.mkForce "--delete-older-than 7d"; # 7 günden eski NixOS nesillerini siler
  };

  # Nix Deposu Optimizasyonu (Aynı dosyaları linkleyerek disk alanı kazanır)
  nix.optimise.automatic = true;

  # Yeni Nesil Nix Özelliklerini Aktif Et
  nix.settings.experimental-features = [ "nix-command" ];

  # =========================================================================
  # 2. GÖRÜNTÜ YÖNETİCİSİ VE MASAÜSTÜ ORTAMI (KDE PLASMA 6)
  # =========================================================================

  # X11 / XServer Temel Servisi
  services.xserver.enable = true;

  # SDDM Giriş Yöneticisi ve Saf Wayland Desteği
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true; # KDE Plasma 6'nın Wayland üzerinde çalışmasını sağlar
  };

  # KDE Plasma 6 Masaüstü Ortamı Aktivasyonu
  services.desktopManager.plasma6.enable = true;

  # Otomatik Giriş (Auto-Login) Ayarları
  services.displayManager.autoLogin = {
    enable = true;
    user = "hicabi";
  };

  # Sistem Genelinde Türkçe Klavye Düzeni (KDE ve X11)
  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };

  # TTY / Saf Terminal (Console) Türkçe Klavye Düzeni
  console.keyMap = "trq";

  # Yazıcı Servisi (Kullanılmadığı için sistem yükünü azaltmak adına kapalı)
  services.printing.enable = false;

  # =========================================================================
  # 3. SES ALTYAPISI (PIPEWIRE)
  # =========================================================================

  # Eski ve Hantal PulseAudio'yu Kapat
  services.pulseaudio.enable = false;

  # Gerçek zamanlı ses işleme için yetkilendirme servisi (PipeWire için zorunlu)
  security.rtkit.enable = true;

  # Modern PipeWire Ses Sunucusu Ayarları
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # 32-bit eski oyunların ses desteği için
    pulse.enable = true;      # PulseAudio protokolü kullanan uygulamalarla uyumluluk
    wireplumber.enable = true; # Bluetooth kulaklık/hoparlör gelişmiş ses profilleri (A2DP/HFP) için
  };

  # =========================================================================
  # 4. BLUETOOTH VE GÜÇ YÖNETİMİ OPTİMİZASYONLARI
  # =========================================================================

  # Global Bluetooth Ayarları
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true; # Sistem açıldığında Bluetooth'u otomatik aktif et
    settings = {
      General = {
        Experimental = true; # Bağlı Bluetooth cihazların (Kulaklık/Mouse) pil yüzdesini KDE'de gösterir
      };
    };
  };

  # Barrot BT 5.4 USB Dongle (ID 33fa:0010) Kopma ve Uyku Önleme Kuralı (UDEV)
  # Linux'un USB güç tasarrufu modunun dongle'ı uyutarak bağlantıyı koparmasını tamamen engeller.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="33fa", ATTR{idProduct}=="0010", ATTR{power/autosuspend}="-1", ATTR{power/control}="on"
  '';

  # Flatpak Evrensel Paket Desteği
  services.flatpak.enable = true;

  # =========================================================================
  # 5. SANALLAŞTIRMA (VIRTUALBOX)
  # =========================================================================
  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true; # USB 2.0/3.0 ve gelişmiş donanım sürücüleri paketi
  };

  # =========================================================================
  # 6. KULLANICI HESABI VE YETKİLENDİRME GRUPLARI
  # =========================================================================
  users.users."hicabi" = {
    isNormalUser = true;
    description = "hicabi";
    # Kullanıcının dahil olduğu yetki grupları (Network, Sudo, Ekran, GameMode vb.)
    extraGroups = [ "networkmanager" "wheel" "video" "gamemode" ];
  };

  # 'hicabi' kullanıcısını VirtualBox yönetim grubuna dahil et
  users.extraGroups.vboxusers.members = [ "hicabi" ];
}
