#!/usr/bin/env bash
# Give the SDDM login screen the Asuna wallpaper, using Plasma's Breeze theme.
# Run as your own user; sudo is used for the system files.
# Undo: sudo rm /usr/share/sddm/themes/breeze/theme.conf.user
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
theme=/usr/share/sddm/themes/breeze
if [[ ! -d "$theme" ]]; then
    echo "The Breeze login theme is missing, install plasma-desktop" >&2
    exit 1
fi

picture="$(mktemp --suffix=.png)"
trap 'rm -f "$picture"' EXIT
"$here/../bin/.local/bin/figures" render "$picture" 2560 1440 DP-2 1

sudo install -D -m 644 "$picture" /usr/local/share/backgrounds/hyprland-dotfile.png
sudo install -m 644 "$here/theme.conf.user" "$theme/theme.conf.user"

if ! grep -qsx 'Current=breeze' /etc/sddm.conf /etc/sddm.conf.d/*.conf; then
    echo "Set Current=breeze under [Theme] in /etc/sddm.conf to use it."
fi
