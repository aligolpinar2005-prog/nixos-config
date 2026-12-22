{ config, lib, pkgs, ... }:

{
  # 1. Donanım kesmelerini gerçek zamanlı (RT) önceliklendirilebilir iş parçacıklarına çevirir
  boot.kernelParams = [
    "threadirqs"
  ];

  # 2. Ağ Kartı (enp6s0) Paket Yükünü Çekirdekler Arası Dağıtma (RPS / RFS)
  boot.kernel.sysctl = {
    "net.core.rps_sock_flow_entries" = 32768;
    "net.core.netdev_max_backlog" = 16384;
    "net.core.netdev_budget" = 600;
  };

  # 3. irqbalance Yapılandırması
  # Çekirdek 1, 2, 3, 4 (CPU 1, 2, 3, 4) maskesini irqbalance yönetiminden çıkarıyoruz (Hex maske: 0x1e -> bit 1,2,3,4)
  # Böylece irqbalance diğer sistem kesmelerini kalan çekirdeklerde dengelerken bizim sabitlediğimiz IRQ'lara dokunamaz
  services.irqbalance = {
    enable = lib.mkForce true;
  };

  systemd.services.irqbalance.environment = {
    IRQBALANCE_BANNED_CPUS = "0000001e";
  };

  # 4. Dinamik IRQ Sabitleme ve Gerçek Zamanlı Öncelik (RT Priority) Servisi
  # Ryzen 5 7600 Fiziksel Çekirdek Eşleşmesi:
  # Çekirdek 0: CPU0 / CPU6  (Sistem zamanlayıcıları ve genel yük)
  # Çekirdek 1: CPU1 / CPU7  -> Ses Kartları (snd_hda_intel)
  # Çekirdek 2: CPU2 / CPU8  -> Ana USB Kontrolcüsü (0000:0d:00.0 - Fare & Klavye)
  # Çekirdek 3: CPU3 / CPU9  -> Ethernet (enp6s0)
  # Çekirdek 4: CPU4 / CPU10 -> NVIDIA RTX 4060 (nvidia)
  # Çekirdek 5: CPU5 / CPU11 -> Boşta (Oyun ve masaüstü ana izlekleri için temiz)
  systemd.services.irq-affinity-tuning = {
    description = "Optimize Hardware IRQ Affinity and Real-Time Priorities";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "display-manager.service" "irqbalance.service" ];
    path = [ pkgs.util-linux pkgs.gawk pkgs.gnugrep pkgs.coreutils ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "optimize-irqs" ''
        pin_and_prioritize() {
          local pattern="$1"
          local target_cpu="$2"
          local rt_prio="$3"

          for irq in $(grep -E "$pattern" /proc/interrupts | awk -F: '{print $1}' | tr -d ' '); do
            # Çekirdek sabitleme
            if [ -f "/proc/irq/$irq/smp_affinity_list" ]; then
              echo "$target_cpu" > "/proc/irq/$irq/smp_affinity_list" 2>/dev/null || true
            fi

            # threadirqs aktifse ilgili irq/<num>-* çekirdek iş parçacığına RT öncelik ver
            for pid in $(pgrep -f "^\[irq/$irq-"); do
              chrt -f -p "$rt_prio" "$pid" 2>/dev/null || true
            done
          done
        }

        # 1. USB Fare/Klavye (0000:0d:00.0) -> CPU2 (En yüksek giriş tepkiselliği için RT 85)
        pin_and_prioritize "0000:0d:00.0" "2" "85"

        # 2. Ses Kartları (Realtek ALC897 & NVIDIA HDMI) -> CPU1 (Cızırtısız ses için RT 80)
        pin_and_prioritize "snd_hda_intel" "1" "80"

        # 3. NVIDIA RTX 4060 -> CPU4 (Kare zamanlaması kararlılığı için RT 75)
        pin_and_prioritize "nvidia" "4" "75"

        # 4. Ethernet (enp6s0) -> CPU3 (Düşük ağ gecikmesi için RT 70)
        pin_and_prioritize "enp6s0" "3" "70"

        # 5. enp6s0 Receive Packet Steering (RPS) - Ağ paket işleme yükünü tüm 12 izleğe yayar
        for rps in /sys/class/net/enp6s0/queues/rx-*/rps_cpus; do
          [ -f "$rps" ] && echo "fff" > "$rps" 2>/dev/null || true
        done
      '';
    };
  };
}
