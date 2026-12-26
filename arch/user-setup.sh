# Create shortcuts
ln -s /mnt/royeaux/Pics ~/pics
ln -s /mnt/royeaux/Videos ~/vids
ln -s /mnt/warden/wailmer ~/music
ln -s /mnt/warden/docs ~/docs
mkdir ~/downloads
mkdir ~/apps
mkdir ~/src

# Clone dotfiles
cd ~
git clone https://github.com/LeicaSimile/dotfiles.git
cp -r dotfiles/arch/.config .

# Configure git
git config --global user.name "LeicaSimile"
git config --global user.email "leicasimile@gmail.com"
git config --global push.autoSetupRemote true
