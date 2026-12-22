#!/usr/bin/env bash
# SAO-Powermenü für rofi – „Asuna Dark“ (Plasma und Hyprland)
# Aufruf:  ~/.config/rofi/powermenu.sh
# Log Out, Neustart und Herunterfahren fragen vorher nach.

THEME="$HOME/.config/rofi/powermenu.rasi"

# Bild für dieses Menü wählen und zuschneiden (siehe bilder.conf)
"$HOME/.config/rofi/bild.sh" powermenu

lock="󰌾  Sperren"
suspend="󰤄  Bereitschaft"
logout="󰍃  Log Out"
reboot="󰜉  Neustart"
shutdown="󰐥  Herunterfahren"

yes="󰄬  Ja"
no="󰜺  Nein"

# Laufzeit seit dem Boot, z. B. "Spielzeit: 3 h 12 min"
read -r up_seconds _ < /proc/uptime
up_seconds=${up_seconds%.*}
playtime="Spielzeit: $((up_seconds / 3600)) h $((up_seconds % 3600 / 60)) min"

choice=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" \
    | rofi -dmenu -i -no-custom \
        -p "SYSTEM · ${USER^^}" \
        -mesg "$playtime" \
        -theme "$THEME") || exit 0

confirm() {
    local answer
    answer=$(printf '%s\n' "$yes" "$no" \
        | rofi -dmenu -i -no-custom \
            -p "$1" \
            -mesg "Wirklich ausführen?" \
            -theme "$THEME" \
            -theme-str 'listview { lines: 2; }') || return 1
    [[ "$answer" == "$yes" ]]
}

# Plasma beendet Sitzungen über D-Bus, Hyprland über uwsm bzw. systemd.
end_session() {
    if [[ "$XDG_CURRENT_DESKTOP" == *KDE* ]]; then
        qdbus6 org.kde.Shutdown /Shutdown "org.kde.Shutdown.$1"
        return
    fi
    case "$1" in
        logout)
            if uwsm check is-active >/dev/null 2>&1; then
                uwsm stop
            else
                hyprctl dispatch 'hl.dsp.exit()'
            fi ;;
        logoutAndReboot)   systemctl reboot ;;
        logoutAndShutdown) systemctl poweroff ;;
    esac
}

case "$choice" in
    "$lock")     loginctl lock-session ;;
    "$suspend")  systemctl suspend ;;
    "$logout")   confirm "LOG OUT"        && end_session logout ;;
    "$reboot")   confirm "NEUSTART"       && end_session logoutAndReboot ;;
    "$shutdown") confirm "HERUNTERFAHREN" && end_session logoutAndShutdown ;;
esac
