#!/bin/sh

# Install AUR helper, paru
mkdir ~/src
cd ~/src
git clone https://aur.archlinux.org/paru.git
cd paru
rustup default stable
makepkg -si

# Install AUR packages
paru -Sy brave-bin umbriel-git
