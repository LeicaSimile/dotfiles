#!/bin/sh

# Starting on ISO
setfont ter-132b
timedatectl

# WARNING: This code block clears the disk and formats new partitions
#sgdisk --zap-all /dev/nvme0n1
#parted --script /dev/nvme0n1 \
#	mklabel gpt \
#	mkpart ESP fat32 1MiB 2049MiB \
#	set 1 esp on \
#	mkpart linuxos btrfs 2050MiB 100%

#mkfs.fat -F 32 /dev/nvme0n1p1
# END of disk clearing block

mount /dev/nvme0n1p2 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot

# Install kernel and base system packages
pacstrap -K /mnt base base-devel linux linux-firmware sudo git gvim

# Generate fstab config
genfstab -U /mnt >> /mnt/etc/fstab

# Switch to new /root disk
arch-chroot /mnt

# Enable multilib repository
sed -i '/\[multilib\]/{s/^#//; n; s/^#//}' /etc/pacman.conf

# Install packages
# TODO: install AUR package manager and AUR repos
# TODO: get packages.txt from git repo
cat packages.txt | grep -v '^#' | cut -d'#' -f1 | pacman -Sy

# Set timezone and sync clock
ln -sf /usr/share/zoneinfo/America/Toronto /etc/localtime
hwclock --systohc

# Set locale
sed -i '/en_CA.UTF-8 UTF-8/s/^#//' /etc/locale.gen
locale-gen

# Set keymap
echo -e 'KEYMAP=us\nFONT=ter-132b\n' > /etc/vconsole.conf

# Set hostname
echo sister-nightingale > /etc/hostname

# Set up user
useradd -mG wheel ashe

# Change /etc/sudoers to let users in wheel group run anything
cp /etc/sudoers /etc/sudoers.new
sed -i '/%wheel ALL=(ALL:ALL) ALL$/s/^# //' /etc/sudoers.new
visudo -c -f /etc/sudoers.new && mv -f /etc/sudoers.new /etc/sudoers && rm -f /etc/sudoers.new

# Set up bootloader
mkdir -p /boot/EFI/limine
cp /usr/share/limine/BOOTX64.EFI /boot/EFI/limine/

efibootmgr --create --disk /dev/nvme0n1 --part 1 --label "Arch Linux Limine Bootloader" --loader '\EFI\limine\BOOTX64.EFI' --unicode

# Get UUID of root disk "/"
ROOT_UUID="$(blkid /dev/nvme0n1p2 | sed -n 's/^.* UUID="//p' | cut -d'"' -f1)"

# Create limine.conf
echo -e "timeout: 10

/Arch Linux
  protocol: linux
  path: boot():/vmlinuz-linux
  cmdline: nvidia-drm.modeset=1 root=UUID=$ROOT_UUID rw rootfstype=btrfs
  module_path: boot():/initramfs-linux.img" > /boot/EFI/limine/limine.conf

# Enable services
systemctl enable NetworkManager
systemctl enable dhcpcd
systemctl enable bluetooth
