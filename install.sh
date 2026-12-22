#!/usr/bin/env bash
# Link the configs into $HOME with stow. Existing files are moved to a backup.
# Usage: ./install.sh [--packages]
set -euo pipefail

cd "$(dirname "$0")"
modules=(apps bin hypr kde kitty rofi swaync waybar)

if [[ "${1:-}" == --packages ]]; then
    sudo pacman -S --needed - < packages.txt
fi

backup="$HOME/.local/state/hyprland-dotfile/backup-$(date +%Y%m%d-%H%M%S)"
for module in "${modules[@]}"; do
    while IFS= read -r -d '' file; do
        target="$HOME/$file"
        if [[ -e "$target" && "$(realpath "$target")" != "$PWD/$module/$file" ]]; then
            mkdir -p "$backup/$(dirname "$file")"
            mv "$target" "$backup/$file"
            echo "backed up: ~/$file"
        fi
    done < <(cd "$module" && find . -type f -printf '%P\0')
done

stow --no-folding --target "$HOME" --restow "${modules[@]}"
./get-images.sh
# Dolphin and Konsole get the colours; other KDE apps keep their own.
kwriteconfig6 --file dolphinrc --group UiSettings --key ColorScheme AsunaMai
kwriteconfig6 --file konsolerc --group UiSettings --key ColorScheme AsunaMai
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile AsunaMai.profile
echo "Done. Choose \"Hyprland (uwsm-managed)\" on the login screen."
