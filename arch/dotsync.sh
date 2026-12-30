#!/bin/bash
watch_paths=(
  "$HOME/.config/alacritty"
  "$HOME/.config/brave-flags.conf"
  "$HOME/.config/gtk-3.0/settings.ini"
  "$HOME/.config/gtk-4.0/settings.ini"
  "$HOME/.config/niri"
  "$HOME/.config/noctalia"
  "$HOME/.config/xdg-desktop-portal"
  "$HOME/.config/umbriel"
  "$HOME/.config/user-dirs.dirs"
  "$HOME/.bashrc"
)
base_dir="$(dirname -- "$( readlink -f -- "$0"; )"; )"
for x in "${watch_paths[@]}"
do
  if [[ $x == $HOME* ]]; then
    extract_dir="$(dirname $x)"
    if [[ $extract_dir == $HOME ]]; then
      target_dir="$base_dir"
    else
      target_dir="$base_dir/${extract_dir//"$HOME/"/}"
    fi
    echo "Copying ${x} to ${target_dir}/"
    mkdir -p $target_dir
    cp -r "$x" "$target_dir"
  fi
done
