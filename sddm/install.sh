#!/usr/bin/env bash
# Style the SDDM login screen: Sequoia theme with this repo's colours.
# Run as your own user; sudo is used for the system files.
# Undo: set Current=breeze again in /etc/sddm.conf (and in sddm.conf.d).
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
theme=/usr/share/sddm/themes/sequoia
if [[ ! -d "$theme" ]]; then
    echo "Sequoia is missing, see https://codeberg.org/minMelody/sddm-sequoia" >&2
    exit 1
fi

picture="$(mktemp --suffix=.png)"
trap 'rm -f "$picture"' EXIT
"$here/../bin/.local/bin/figures" render "$picture" 2560 1440 DP-2 1

sudo install -m 644 "$picture" "$theme/backgrounds/hyprland-dotfile.png"
sudo install -m 644 "$here/theme.conf.user" "$theme/theme.conf.user"

# /etc/sddm.conf wins over sddm.conf.d, so change the theme where it is set.
if grep -qs '^Current=' /etc/sddm.conf; then
    [[ -e /etc/sddm.conf.before-dotfile ]] || sudo cp -a /etc/sddm.conf /etc/sddm.conf.before-dotfile
    sudo sed -i 's/^Current=.*/Current=sequoia/' /etc/sddm.conf
else
    sudo install -d /etc/sddm.conf.d
    printf '[Theme]\nCurrent=sequoia\n' | sudo tee /etc/sddm.conf.d/zz-hyprland-dotfile.conf >/dev/null
fi
