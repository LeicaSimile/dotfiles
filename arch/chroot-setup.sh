#!/bin/sh
INSTALL_DISK="/dev/nvme0n1"
MAIN_USER="ashe"

setfont ter-132b

# Enable pacman repositories
sed -i '/\[extra-testing\]/{s/^#//; n; s/^#//}' /etc/pacman.conf
sed -i '/\[multilib\]/{s/^#//; n; s/^#//}' /etc/pacman.conf

# Create user
useradd -mG wheel "$MAIN_USER"

# Create snapper config
snapper -c root --no-dbus create-config /
sed -i '/TIMELINE_CREATE=/s/"yes"/"no"/' /etc/snapper/configs/root

# Mount other drives
USER_ID="$(id -u $MAIN_USER)"
mount --mkdir -o uid=${USER_ID},gid=${USER_ID} /dev/sda2 /mnt/warden
mount --mkdir -o uid=${USER_ID},gid=${USER_ID} /dev/sdb2 /mnt/royeaux
genfstab -U / > /etc/fstab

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

efibootmgr --create --disk $INSTALL_DISK --part 1 --label "Arch Linux Limine Bootloader" --loader '\EFI\limine\BOOTX64.EFI' --unicode

# Get UUID of root disk "/"
ROOT_UUID="$(blkid /dev/nvme0n1p2 | sed -n 's/^.* UUID="//p' | cut -d'"' -f1)"

# Create limine.conf
LIMINE_CONF="/boot/EFI/limine/limine.conf"
echo -e "timeout: 10

/Arch Linux
  protocol: linux
  path: boot():/vmlinuz-linux
  cmdline: nvidia-drm.modeset=1 root=UUID=$ROOT_UUID rw rootflags=subvol=@ rootfstype=btrfs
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

sed -i '/MODULES=()/s/()$/(nvidia nvidia_modeset nvidia_uvm nvidia_drm)' /etc/mkinitcpio.conf
mkinitcpio -P

echo "Enabling services..."
systemctl enable bluetooth
systemctl enable dhcpcd
systemctl enable greetd
systemctl enable NetworkManager
systemctl enable ufw

SCRIPT_DEST=/home/$MAIN_USER/user-setup.sh
echo "Cloning user setup script to: $SCRIPT_DEST"
curl -o $SCRIPT_DEST https://raw.githubusercontent.com/LeicaSimile/dotfiles/refs/heads/main/arch/user-setup.sh
chmod +x $SCRIPT_DEST
chown ${MAIN_USER}:${MAIN_USER} $SCRIPT_DEST

echo "Set root password:"
passwd
echo "Set password for ${MAIN_USER}:"
passwd $MAIN_USER

echo "chroot setup script finished! You just need to run one more script as your regular user: $SCRIPT_DEST"
