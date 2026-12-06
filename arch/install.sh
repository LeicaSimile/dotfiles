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
mount --mkdir "$PART_BOOT" /mnt/boot

# Enable pacman repositories
sed -i '/\[extra-testing\]/{s/^#//; n; s/^#//}' /etc/pacman.conf
sed -i '/\[multilib\]/{s/^#//; n; s/^#//}' /etc/pacman.conf

pacstrap -K /mnt base base-devel linux linux-firmware sudo git curl nvidia-open amd-ucode arch-install-scripts gvim limine efibootmgr openssh dhcpcd networkmanager bluez pipewire pipewire-pulse wireplumber noctalia noctalia-greeter terminus-font less gvim udiskie alacritty rustup steam

# Init fstab config
genfstab -U /mnt > /mnt/etc/fstab

# Pull chroot-setup script
curl -o /mnt/chroot-setup.sh https://raw.githubusercontent.com/LeicaSimile/dotfiles/refs/heads/main/arch/chroot-setup.sh
chmod +x /mnt/chroot-setup.sh

echo "ISO install script finished! Run `arch-chroot /mnt` and `./chroot-setup.sh` to continue setup..."
