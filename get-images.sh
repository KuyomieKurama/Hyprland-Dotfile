#!/usr/bin/env bash
# Download the wallpapers listed in images.tsv. Existing files are kept.
set -euo pipefail

root="$(xdg-user-dir PICTURES)/Hyprland"
list="$(cd "$(dirname "$0")" && pwd)/images.tsv"
mkdir -p "$root/asuna" "$root/mai"

while IFS=$'\t' read -r target page url; do
    [[ -z "$target" || "$target" == \#* ]] && continue
    file="$root/$target"
    [[ -e "$file" ]] && { echo "present: $target"; continue; }
    echo "fetching $target from $page"
    curl --fail --location --silent --show-error -o "$file.part" "$url"
    mv "$file.part" "$file"
done < "$list"

if [[ -z "$(ls -A "$root/asuna")" ]]; then
    echo "Put at least one image into $root/asuna"
fi
