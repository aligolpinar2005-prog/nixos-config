{ config, pkgs, lib, ... }:

let
  # FrameWidge arka plan servisini kaynak kodundan derleyen Nix paketi
  framewidged = pkgs.rustPlatform.buildRustPackage rec {
    pname = "framewidged";
    version = "1.4.1";

    src = pkgs.fetchFromGitHub {
      owner = "shrippen";
      repo = "FrameWidge";
      rev = version; # 1.4.1 etiketi
      hash = "sha256-5cn/ej/0DfAiTKawPkVFpSEpk0bzhyhOxmNTpD/xdFY=";
      # İlk derlemede Nix gerçek hash değerini verip hata verecektir (aşağıdaki nota bakın)

    };

    sourceRoot = "${src.name}/service";

           cargoHash = "sha256-WJ1vJrO5yPpjiyO2nQ5zFXHlHdb04QWRNW8AOYIMGzs=";

    doCheck = false; # Yalıtılmış derleme ortamında dbus/framework_tool testlerini atlar


    # D-Bus ve Polkit yapılandırma dosyalarını Nix paketinin içine yerleştirir
    postInstall = ''
      install -Dm644 data/io.github.shrippen.FrameWidge.conf \
        $out/share/dbus-1/system.d/io.github.shrippen.FrameWidge.conf
      install -Dm644 data/io.github.shrippen.FrameWidge.policy \
        $out/share/polkit-1/actions/io.github.shrippen.FrameWidge.policy
    '';
  };
in
{
  # 1. framework_tool ve derlediğimiz servisi sisteme ekle
  environment.systemPackages = [
    pkgs.framework-tool
    framewidged
  ];

  # 2. D-Bus ve Polkit kurallarını sisteme tanıt
  services.dbus.packages = [ framewidged ];
  security.polkit.enable = true;

  # 3. Arka plan servisini (systemd) tanımla
  systemd.services.framewidged = {
    description = "FrameWidge hardware control daemon";
    wantedBy = [ "multi-user.target" ];
    after = [ "dbus.service" ];
    conflicts = [ "framework-control.service" ];
    path = [ pkgs.framework-tool ]; # Servisin framework_tool'u bulmasını sağlar
    serviceConfig = {
      Type = "dbus";
      BusName = "io.github.shrippen.FrameWidge";
      ExecStart = "${framewidged}/bin/framewidged";
      Restart = "on-failure";
      User = "root";
    };
  };
}
