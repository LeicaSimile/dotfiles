#!/bin/bash
watch_paths=(
  "~/.config/alacritty"
  "~/.config/brave-flags.conf"
  "~/.config/niri"
  "~/.config/noctalia"
  "~/.config/umbriel"
)
target_dir="$(dirname -- "$( readlink -f -- "$0"; )"; )"
for x in "${watch_paths[@]}"
do
  if [[ "${x:0:2}" == "~/" ]]; then
    echo "Copying ${x} to ${target_dir}/"
    cp -r "$x" "$target_dir/"
  fi
done
