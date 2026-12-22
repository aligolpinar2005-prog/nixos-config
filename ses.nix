{ config, pkgs, ... }:

{
  # 1. Eski PulseAudio'yu kapatıp gerçek zamanlı (RTKit) PipeWire ses sunucusunu açar
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # 32-bit oyunlar ve Wine/Proton için gerekli
    pulse.enable = true;      # PulseAudio uyumluluk katmanı (pactl, tarayıcılar, Discord vb.)
    jack.enable = true;       # JACK ses uygulamaları desteği
    wireplumber.enable = true;

    # Çıktınızdaki 48kHz / düşük gecikme ve gerçek zamanlı öncelik ayarları
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.allowed-rates" = [ 44100 48000 96000 ];
        "default.clock.quantum" = 1024;
        "default.clock.min-quantum" = 32;
        "default.clock.max-quantum" = 2048;
      };
      "context.modules" = [
        {
          name = "libpipewire-module-rt";
          args = {
            "nice.level" = -11;
            "rt.prio" = 88;
            "rtportal.enabled" = false;
          };
          flags = [ "ifexists" "nofail" ];
        }
      ];
    };

    # Realtek ALC897 ve NVIDIA HDMI ses kartlarının bekleme moduna girip
    # ilk seste patlama/gecikme yapmasını (pause-on-idle) önler
    wireplumber.extraConfig."51-disable-suspension" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            { "node.name" = "~alsa_output.*"; }
            { "node.name" = "~alsa_input.*"; }
          ];
          actions = {
            update-props = {
              "session.suspend-timeout-seconds" = 0;
            };
          };
        }
      ];
    };
  };

  # Ses kontrol ve tanı araçları
  environment.systemPackages = with pkgs; [
    pavucontrol
    pulseaudio # Yalnızca pactl komut satırı aracı için
  ];
}
