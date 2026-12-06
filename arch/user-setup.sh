# Install AUR helper, paru
mkdir ~/src
cd ~/src
git clone https://aur.archlinux.org/paru.git
cd paru
rustup default stable
makepkg -si

# Install AUR packages
paru -Sy brave-bin umbriel-git

# Create shortcuts
ln -s /mnt/royeaux/Pics ~/pics
ln -s /mnt/royeaux/Videos ~/vids
ln -s /mnt/warden/wailmer ~/music

# Clone dotfiles
cd ~
git clone https://github.com/LeicaSimile/dotfiles.git
cp -r dotfiles/arch/.config .
