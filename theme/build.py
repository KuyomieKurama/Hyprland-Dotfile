#!/usr/bin/env python3
"""Render theme/templates/* with the colours from palette.toml.

Placeholders: {{group.name}} gives #rrggbb, {{group.name|hex}} rrggbb,
{{group.name|rgb}} "r, g, b".
"""

import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PALETTE = ROOT / "hypr/.config/hypr/palette.toml"
TARGETS = {
    "hypr.lua": "hypr/.config/hypr/colors.lua",
    "hyprlock.conf": "hypr/.config/hypr/colors.conf",
    "waybar.css": "waybar/.config/waybar/colors.css",
    "swaync.css": "swaync/.config/swaync/colors.css",
    "kitty.conf": "kitty/.config/kitty/colors.conf",
    "rofi.rasi": "rofi/.config/rofi/asuna-dark.rasi",
    "kde.colors": "kde/.local/share/color-schemes/AsunaMai.colors",
    "konsole.colorscheme": "kde/.local/share/konsole/AsunaMai.colorscheme",
    "sddm.conf": "sddm/theme.conf.user",
}
PLACEHOLDER = re.compile(r"\{\{(\w+)\.(\w+)(?:\|(hex|rgb))?\}\}")


def main() -> None:
    palette = tomllib.loads(PALETTE.read_text())

    def colour(match: re.Match) -> str:
        value = palette[match[1]][match[2]]
        if match[3] == "hex":
            return value[1:]
        if match[3] == "rgb":
            return ", ".join(str(int(value[i : i + 2], 16)) for i in (1, 3, 5))
        return value

    for template, target in TARGETS.items():
        source = (ROOT / "theme/templates" / template).read_text()
        (ROOT / target).write_text(PLACEHOLDER.sub(colour, source))
        print(f"{template} -> {target}")


if __name__ == "__main__":
    main()
