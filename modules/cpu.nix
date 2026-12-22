{ config, lib, pkgs, ... }:

{
  # 1. AMD Zen 4 (Ryzen 5 7600) Çekirdek ve Güç Yönetimi Parametreleri
  boot.kernelParams = [
    "amd_pstate=active" # Zen 4 için en verimli donanımsal frekans ölçekleme sürücüsü
  ];

  # Ryzen 5 7600 (Zen 4) için optimize edilmiş CachyOS çekirdeği
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-zen4;


  # Sıcaklık sensörü (k10temp) ve sanallaştırma (KVM/AMD-V) modülleri
  boot.kernelModules = [
    "k10temp"
    "kvm-amd"
  ];

  # 2. İşlemci Mikrokod Güncellemeleri (Kararlılık ve Güvenlik)
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # 3. Frekans Yöneticisi ve Boost Aktivasyonu
  powerManagement = {
    enable = true;
    cpuFreqGovernor = "schedutil"; # veya saf performans için "performance"
  };

  # Çıktıda 'disabled' görünen Frequency Boost'u sistem açılışında aktif eder
  systemd.services.amd-cpu-boost = {
    description = "Enable AMD CPU Frequency Boost and EPP Balance Performance";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "enable-amd-boost" ''
        if [ -f /sys/devices/system/cpu/cpufreq/boost ]; then
          echo 1 > /sys/devices/system/cpu/cpufreq/boost
        fi
        for epp in /sys/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
          if [ -f "$epp" ]; then
            echo "balance_performance" > "$epp"
          fi
        done
      '';
    };
  };

  # 4. Masaüstü Tepkiselliği ve Zamanlayıcı (Scheduler) İyileştirmeleri
  services.ananicy = {
    enable = true;
    package = pkgs.ananicy-cpp;
    rulesProvider = pkgs.ananicy-rules-cachyos; # Oyun ve masaüstü önceliklendirmesi
  };
}
