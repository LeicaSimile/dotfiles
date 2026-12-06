#!/bin/sh
INSTALL_DISK="/dev/nvme0n1"
PART_ROOT="${INSTALL_DISK}p2"
PART_BOOT="${INSTALL_DISK}p1"
MAIN_USER="ashe"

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

# Install kernel and base system packages
pacstrap -K /mnt base base-devel linux linux-firmware

# Enable pacman repositories
sed -i '/\[extra-testing\]/{s/^#//; n; s/^#//}' /mnt/etc/pacman.conf
sed -i '/\[multilib\]/{s/^#//; n; s/^#//}' /mnt/etc/pacman.conf

pacstrap -K /mnt base base-devel linux linux-firmware sudo git nvidia-open amd-ucode arch-install-scripts gvim limine efibootmgr openssh dhcpcd networkmanager bluez pipewire pipewire-pulse wireplumber noctalia noctalia-greeter terminus-font less gvim udiskie alacritty rustup steam

# Init fstab config
genfstab -U /mnt >> /mnt/etc/fstab

# Switch to new root disk "/"
arch-chroot /mnt

# Create user
useradd -mG wheel "$MAIN_USER"


# Mount other drives
USER_ID="$(id -u $MAIN_USER)"
mount --mkdir -o uid=${USER_ID},gid=${USER_ID} /dev/sda2 /mnt/warden
mount --mkdir -o uid=${USER_ID},gid=${USER_ID} /dev/sdb2 /mnt/royeaux
genfstab -U / > /etc/fstab


# Install packages
TO_INSTALL="
# Bootloader
limine
efibootmgr

# Network
openssh
dhcpcd
networkmanager

# Audio
pipewire
pipewire-pulse
wireplumber

# Desktop/themes
niri
noctalia
noctalia-greeter
terminus-font
xwayland-satellite

# System utilities
less
gvim  # vim that allows you to copy to clipboard
udiskie  # Automount drives

# Other apps
alacritty  # terminal
steam
"
# TODO: install AUR package manager and AUR repos
# echo "$TO_INSTALL" | grep -v '^#' | cut -d'#' -f1 | pacman -Sy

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
echo "Hostname $(cat /etc/hostname)"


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
LIMINE_CONF="/boot/EFI/limine/limine.conf"
echo -e "timeout: 10

/Arch Linux
  protocol: linux
  path: boot():/vmlinuz-linux
  cmdline: nvidia-drm.modeset=1 root=UUID=$ROOT_UUID rw rootfstype=btrfs
  module_path: boot():/initramfs-linux.img" > $LIMINE_CONF

if [ -n "$ROOT_UUID" ]; then
  echo "Created limine config successfully at $LIMINE_CONF"
else
  echo "ERROR: could not find root disk UUID. Please set it manually in $LIMINE_CONF"
fi


# Set greetd config
GREETER_CMD="$(command -v noctalia-greeter-session)"
GREETD_CONF="/etc/greetd/config.toml"

if [ -n "$GREETER_CMD" ]; then
  echo -e "[terminal]
  vt = 1
  
  # The default session, also known as the greeter.
  [default_session]
  command = \"$GREETER_CMD\"

  user = \"greeter\"" > $GREETD_CONF
else
  echo "ERROR: could not set greetd config at: $GREETD_CONF"
fi

# Set NVIDIA config
# Helps with GPU spikes with niri - https://github.com/niri-wm/niri/issues/2516
#echo -e "options nvidia_drm modeset=1
#options nvidia NVreg_EnableGpuFirmware=1
#options nvidia NVreg_PreserveVideoMemoryAllocations=1
#options nvidia NVreg_RegistryDwords=\"PowerMizerEnable=0x1; PowerMizerDefault=0x1; PowerMizerDefaultAC=0x1; PerfLevelSrc=0x2222\"" > /etc/modprobe.d/nvidia.conf

#mkinitcpio -P

# Enable services
systemctl enable bluetooth
systemctl enable dhcpcd
systemctl enable greetd
systemctl enable NetworkManager

# Set up userspace
su $MAIN_USER
mkdir ~/src
cd ~/src
git clone https://aur.archlinux.org/paru.git
cd paru
rustup default stable
makepkg -si

paru -Sy brave-bin umbriel-git

# Create shortcuts
ln -s /mnt/royeaux/Pics ~/pics
ln -s /mnt/royeaux/Videos ~/vids
ln -s /mnt/warden/wailmer ~/music

# Clone dotfiles
cd ~
git clone https://github.com/LeicaSimile/dotfiles.git
cp -r dotfiles/arch/.config .


echo "Setup script finished!"
