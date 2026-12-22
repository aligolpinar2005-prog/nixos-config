{ config, lib, pkgs, ... }:

{
  # 1. Konum ve Saat Dilimi (Türkiye / İstanbul)
  time.timeZone = "Europe/Istanbul";

  # 2. Otomatik Tarih ve Saat Senkronizasyonu (NTP)
  services.timesyncd = {
    enable = true;
    servers = [
      "0.tr.pool.ntp.org"
      "1.tr.pool.ntp.org"
      "2.tr.pool.ntp.org"
      "3.tr.pool.ntp.org"
    ];
  };

  # 3. Sistem Dili ve Bölgesel Biçimler (Türkçe UTF-8)
  i18n = {
    defaultLocale = "tr_TR.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "tr_TR.UTF-8";
      LC_IDENTIFICATION = "tr_TR.UTF-8";
      LC_MEASUREMENT = "tr_TR.UTF-8";
      LC_MONETARY = "tr_TR.UTF-8";
      LC_NAME = "tr_TR.UTF-8";
      LC_NUMERIC = "tr_TR.UTF-8";
      LC_PAPER = "tr_TR.UTF-8";
      LC_TELEPHONE = "tr_TR.UTF-8";
      LC_TIME = "tr_TR.UTF-8";
    };
  };

  # 4. Konsol (TTY) ve Masaüstü (X11 / Wayland) Türkçe Q Klavye Düzeni
  console = {
    font = "Lat2-Terminus16";
    keyMap = "trq";
  };

  services.xserver.xkb = {
    layout = "tr";
    variant = ""; # Türkçe Q düzeni için boş bırakılır (F klavye için "f")
  };
}
