#!/bin/sh
INSTALL_DISK="/dev/nvme0n1"
PART_ROOT="${INSTALL_DISK}p2"
PART_BOOT="${INSTALL_DISK}p1"

# Starting on ISO
setfont ter-132b
timedatectl

# WARNING: This code block clears the disk and formats new partitions
#sgdisk --zap-all "$INSTALL_DISK"
#parted --script "$INSTALL_DISK" \
#	mklabel gpt \
#	mkpart ESP fat32 1MiB 2049MiB \
#	set 1 esp on \
#	mkpart linuxos btrfs 2050MiB 100%

#mkfs.fat -F 32 "$PART_BOOT"
#mkfs.btrfs -L "linuxos" "$PART_ROOT"
# END of disk clearing block

mount "$PART_ROOT" /mnt

btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@var_log
btrfs subvolume create /mnt/@var_cache
#btrfs subvolume create /mnt/@snapshots

umount /mnt
mount -o compress=zstd:1,noatime,subvol=@ $PART_ROOT /mnt
mount --mkdir -o noatime,subvol=@home $PART_ROOT /mnt/home
mount --mkdir -o compress=zstd:1,noatime,subvol=@var_log $PART_ROOT /mnt/var/log
mount --mkdir -o compress=zstd:1,noatime,subvol=@var_cache $PART_ROOT /mnt/var/cache
#mount --mkdir -o compress=zstd:1,noatime,subvol=@snapshots $PART_ROOT /mnt/.snapshots
mount --mkdir "$PART_BOOT" /mnt/boot

# Enable pacman repositories
#sed -i '/\[extra-testing\]/{s/^#//; n; s/^#//}' /etc/pacman.conf
sed -i '/\[multilib\]/{s/^#//; n; s/^#//}' /etc/pacman.conf

pacstrap -K /mnt base base-devel linux linux-firmware linux-firmware-nvidia linux-headers sudo git curl nvidia-open-dkms nvidia-utils amd-ucode arch-install-scripts gvim limine efibootmgr snapper snap-pac btrfs-assistant openssh dhcpcd networkmanager bluez pipewire pipewire-pulse pipewire-jack pipewire-alsa gst-plugin-pipewire gst-plugins-good wireplumber ufw umbriel noctalia noctalia-greeter terminus-font less gvim udiskie alacritty rustup luciole wine wine-mono flatpak gpu-screen-recorder mpv libinput libwacom quodlibet

# Init fstab config
genfstab -U /mnt > /mnt/etc/fstab

# Pull chroot-setup script
curl -o /mnt/chroot-setup.sh https://raw.githubusercontent.com/LeicaSimile/dotfiles/refs/heads/main/arch/chroot-setup.sh
chmod +x /mnt/chroot-setup.sh

echo "ISO install script finished! Run ./chroot-setup.sh as arch-chroot on /mnt to continue setup..."
