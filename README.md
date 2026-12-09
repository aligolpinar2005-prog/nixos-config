# NixOS Moduler Flake + Home Manager Yapilandirmasi

AMD Ryzen 5 7600, NVIDIA RTX 4060, KDE Plasma 6 (Wayland), PipeWire ve Barrot BT 5.4 donanimlari icin hazirlanmis moduler NixOS Flake yapilandirmasi.

## Dizin Yapisi

```text
/etc/nixos/
├─ flake.nix                    # Flake girdileri (nixpkgs, home-manager) ve sistem ciktisi
├─ flake.lock                   # Sabitlenmis paket ve modul surumleri
├─ hardware-configuration.nix   # Hedef makineye ozel disk UUID ve cekirdek modulleri
├─ hosts/nixos/default.nix      # Ana sistem ayarlari, yerellestirme, Ventoy baglama
├─!hardware/                    # GPU, Bluetooth ve depolama/guc surucu modulleri
✜─ modules/                     # Cekirdek, KDE Plasma 6, PipeWire ve sanallastirma
├─ programs/                    # Sistem geneli paketler ve overlay ozellestirmeleri
✔─ home/hicabi.nix              # Home Manager kullanici ortami ve uygulamalari
```

---

## Sifir Kurulum Adimlari (NixOS Minimal ISO)

### 1. M.2 NVMe SSD Hizali Bolumleme ve Bicimlendirme

> **Uyari:** Asagidaki komutlar hedef diskteki tum verileri siler. `lsblk` ile dogru NVMe diski (`/dev/nvme0nX1` veya `/dev/nvme1nX1`) dogrulayin.

```bash
sudo -i
lsblk
wipefs -a /dev/nvme0n1

parted -a optimal /dev/nvme0nX1 -- mklabel gpt
parted -a optimal /dev/nvme0n1 -- mkpart ESP fat32 1MiB 1025MiB
parted -a optimal /dev/nvme0nX1 -- set 1 esp on
parted -a optimal /dev/nvme0nX1 -- mkpart root ext4 1025MiB 100%

# Hizalama dogrulamasi ("1 aligned" ve "2 aligned" donmelidir)
parted /dev/nvme0n1 align-check optimal 1 && parted /dev/nvme0n1 align-check optimal 2

mkfs.fat -F 32 -n boot /dev/nvme0nX1p1
mkfs.ext4 -b 4096 -L nixos /dev/nvme0n1p2

mount /dev/disk/by-label/nixos /mnt
mkdir -p /mnt/boot
mount -o umask=077 /dev/disk/by-label/boot /mnt/boot
```

### 2. Donanim Dosyasini Uretme ve Depoyu Klonlama

```bash
nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix /tmp/hardware-configuration.nix

rm -rf /mnt/etc/nixos/*
nix-shell -p git --run "git clone https://github.com/aligolpinar2005-prog/nixos-config.git /mnt/etc/nixos"

cp /tmp/hardware-configuration.nix /mnt/etc/nixos/hardware-configuration.nix
```

### 3. `nano` ile Yapilandirma Kontrolu ve Duzenleme

Kurulum oncesinde yeni diskin UUID degerlerini ve gerekirse kullanici/host ayarlarini `nano` ile kontrol edin:

```bash
# 1. Yeni diskin UUID degerlerini dogru geldigini kontrol edin
nano /mnt/etc/nixos/hardware-configuration.nix

# 2. (Istege bagli) Ventoy disk UUID'si veya kullanici ayarlarini duzenleyin
nano /mnt/etc/nixos/hosts/nixos/default.nix

# 3. (Istege bagli) Home Manager ayarlarini duzenleyin
nano /mnt/etc/nixos/home/hicabi.nix
```
*(Kaydetmek icin `Ctrl + O` ve `Enter`, cikmak icin `Ctrl + X` tuslarini kullanin.)*

### 4. Sisteme Kurulum (`nixos-install`)

Flake'in guncel dosyalari okuyabilmesi icin `hardware-configuration.nix` dosyasini Git'e ekleyip kurulumu baslatin:

```bash
cd /mnt/etc/nixos
nix-shell -p git --run "git add hardware-configuration.nix"
nixos-install --flake /mnt/etc/nixos#nixos
```

Kurulum tamamlandiktan sonra `hicabi` kullanicisi icin parola belirleyip sistemi yeniden baslatin:

```bash
nixos-enter --root /mnt -c "passwd hicabi"
reboot
```

---

## Kurulum Sonrasi Gunluk Kullanim ve Dogrulama

### Sistem Guncelleme ve Duzenleme (`nano`)

```bash
# Herhangi bir modulu nano ile duzenlemek icin:
sudo nano /etc/nixos/programs/system-packages.nix

# Degisiklikleri uygulamak icin:
cd /etc/nixos && sudo git add . && sudo nixos-rebuild switch --flake .#nixos

# Flake girdilerini ve tum sistemi guncellemek icin:
cd /etc/nixos && sudo nix flake update && sudo git add . && sudo nixos-rebuild switch --flake .#nixos
```

### Donanim ve Surucu Dogrulama Komutlari

* **NVIDIA RTX 4060:** `nvidia-smi` ve `vainfo`
* **PipeWire Ses:** `pipewire --version` ve `pactl info | grep -E "Server Name|Server Version"`
* **Bluetooth ve Dongle:** `bluetoothctl --version` ve `systemctl status bluetooth`
