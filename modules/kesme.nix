{ config, lib, pkgs, ... }:

{
  # 1. Donanım kesmelerini gerçek zamanlı (RT) önceliklendirilebilir iş parçacıklarına çevirir
  boot.kernelParams = [
    "threadirqs"
  ];

  # 2. Ağ Kartı (enp6s0) Paket Yükünü Çekirdekler Arası Dağıtma (RPS / RFS)
  # (bellek.nix ve wall.nix sysctl anahtarlarıyla çakışmaz, otomatik birleşir)
  boot.kernel.sysctl = {
    "net.core.rps_sock_flow_entries" = 32768;
    "net.core.netdev_max_backlog" = 16384;
    "net.core.netdev_budget" = 600;
  };

  # 3. irqbalance Yapılandırması
  # Çekirdek 1, 2, 3, 4 (CPU 1, 2, 3, 4) maskesini irqbalance yönetiminden çıkarır (Hex: 0x1e)
  services.irqbalance.enable = true;

  systemd.services.irqbalance.environment = {
    IRQBALANCE_BANNED_CPUS = "0000001e";
  };

  # 4. Dinamik IRQ Sabitleme ve Gerçek Zamanlı Öncelik (RT Priority) Servisi
  systemd.services.irq-affinity-tuning = {
    description = "Optimize Hardware IRQ Affinity and Real-Time Priorities";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "display-manager.service" "irqbalance.service" ];
    path = [ pkgs.util-linux pkgs.gawk pkgs.gnugrep pkgs.coreutils pkgs.procps ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "optimize-irqs" ''
        pin_and_prioritize() {
          local pattern="$1"
          local target_cpu="$2"
          local rt_prio="$3"

          for irq in $(grep -E "$pattern" /proc/interrupts | awk -F: '{print $1}' | tr -d ' '); do
            if [ -f "/proc/irq/$irq/smp_affinity_list" ]; then
              echo "$target_cpu" > "/proc/irq/$irq/smp_affinity_list" 2>/dev/null || true
            fi

            for pid in $(pgrep -f "^\[irq/$irq-"); do
              chrt -f -p "$rt_prio" "$pid" 2>/dev/null || true
            done
          done
        }

        # 1. USB Fare/Klavye (0000:0d:00.0) -> CPU2 (RT 85)
        pin_and_prioritize "0000:0d:00.0" "2" "85"

        # 2. Ses Kartları (Realtek ALC897 & NVIDIA HDMI) -> CPU1 (RT 80)
        pin_and_prioritize "snd_hda_intel" "1" "80"

        # 3. NVIDIA RTX 4060 -> CPU4 (RT 75)
        pin_and_prioritize "nvidia" "4" "75"

        # 4. Ethernet (enp6s0) -> CPU3 (RT 70)
        pin_and_prioritize "enp6s0" "3" "70"

        # 5. enp6s0 Receive Packet Steering (RPS) - Tüm 12 izleğe (0xfff) ağ yükü dağıtımı
        for rps in /sys/class/net/enp6s0/queues/rx-*/rps_cpus; do
          [ -f "$rps" ] && echo "fff" > "$rps" 2>/dev/null || true
        done
      '';
    };
  };
}
