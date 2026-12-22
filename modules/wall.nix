{ config, pkgs, ... }:

{
  # 1. Güvenlik Duvarı (Firewall)
  networking.firewall = {
    enable = true;
    allowPing = false;
  };

  # 2. TPM 2.0 (BIOS'tan fTPM açıldığında HSI-1 seviyesini düzeltir)
  security.tpm2 = {
    enable = true;
    pkcs11.enable = true;
    tctiEnvironment.enable = true;
  };

  # 3. Çekirdek Karantinası (Lockdown) ve Bellek Koruması
  # 'integrity' modu RTX 4060 NVIDIA modüllerini engellemeden koruma sağlar
  boot.kernelParams = [
    "lockdown=integrity"
    "init_on_alloc=1"
    "slab_nomerge"
    "randomize_kstack_offset=on"
  ];

  # 4. Çekirdek ve Ağ Sıkılaştırma (Masaüstü ve tarayıcı uyumlu)
  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    "kernel.yama.ptrace_scope" = 1;
    "kernel.kexec_load_disabled" = 1;
    "kernel.unprivileged_bpf_disabled" = 1;
    "net.core.bpf_jit_harden" = 2;
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
    "net.ipv4.conf.all.accept_redirects" = false;
    "net.ipv4.conf.default.accept_redirects" = false;
    "net.ipv6.conf.all.accept_redirects" = false;
    "net.ipv4.conf.all.send_redirects" = false;
    "fs.protected_hardlinks" = 1;
    "fs.protected_symlinks" = 1;
  };

  # 5. Firmware Güncelleme Servisi ve Yetki Kısıtlamaları
  services.fwupd.enable = true;
  security.protectKernelImage = true;
  security.sudo.execWheelOnly = true;
}
