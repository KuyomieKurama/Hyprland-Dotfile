#!/usr/bin/env bash
# Startet den rofi-Launcher und setzt vorher das Bild (siehe bilder.conf).
# Ohne Argumente öffnet sich der Apps-Tab, sonst gehen die Argumente an rofi,
# z. B.  launcher.sh -show run

"$HOME/.config/rofi/bild.sh" launcher

(( $# )) || set -- -show drun

# Beschriftung aus bilder.conf (von bild.sh erzeugt, eine Theme-Regel pro Zeile)
caption="${XDG_CACHE_HOME:-$HOME/.cache}/rofi-bilder/launcher.theme"
theme_args=()
if [[ -r "$caption" ]]; then
    while IFS= read -r rule; do
        [[ -n "$rule" ]] && theme_args+=( -theme-str "$rule" )
    done < "$caption"
fi

exec rofi "${theme_args[@]}" "$@"
