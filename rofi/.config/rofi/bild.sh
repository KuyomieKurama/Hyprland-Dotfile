#!/usr/bin/env bash
# Wählt ein Bild aus ~/.config/rofi/images/ und schneidet es für das Theme zu.
#
# Aufruf:   bild.sh launcher|powermenu
# Ergebnis: ~/.cache/rofi-bilder/<ziel>.jpg – darauf verweisen die .rasi-Dateien.
#           ~/.cache/rofi-bilder/launcher.theme – Beschriftung (nur Launcher)
#
# Einstellungen: ~/.config/rofi/bilder.conf
# Zuschnitte werden zwischengespeichert; nur neue oder geänderte Bilder
# werden (einmalig, mit vips) neu berechnet.

ROFI_DIR="$HOME/.config/rofi"
IMAGE_DIR="$ROFI_DIR/images"
CONF_FILE="$ROFI_DIR/bilder.conf"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/rofi-bilder"

case "$1" in
    launcher|powermenu) target=$1 ;;
    *) echo "Aufruf: ${0##*/} launcher|powermenu" >&2; exit 2 ;;
esac

# Pixelwert einer Größen-Variable aus dem Theme lesen, z. B. "bild-breite: 320px;"
theme_px() {
    local value
    value=$(sed -n "s/^[[:space:]]*$1:[[:space:]]*\([0-9]\+\)px[[:space:]]*;.*/\1/p" \
        "$ROFI_DIR/$target.rasi" 2>/dev/null | head -n 1)
    printf '%s' "${value:-$2}"
}

# Zuschnitt = exakte Panelgröße, doppelt aufgelöst für scharfe Darstellung
panel_width=$(theme_px bild-breite 320)
panel_height=$(( $(theme_px fenster-hoehe 580) - 2 * $(theme_px rahmen 2) ))
width=$(( panel_width * 2 ))
height=$(( panel_height * 2 ))

# Wert aus bilder.conf lesen ("schluessel = wert"). Fehlt der Schlüssel,
# kommt der Standardwert ($2); ein vorhandener, leerer Wert bleibt leer.
setting() {
    if [[ ! -r "$CONF_FILE" ]]; then
        printf '%s' "$2"
        return
    fi
    awk -v key="$1" -v fallback="$2" '
        /^[[:space:]]*#/ { next }
        (eq = index($0, "=")) {
            k = substr($0, 1, eq - 1)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", k)
            if (k == key) {
                v = substr($0, eq + 1)
                gsub(/^[[:space:]]+|[[:space:]]+$/, "", v)
                found = 1
            }
        }
        END { printf "%s", (found ? v : fallback) }
    ' "$CONF_FILE"
}

# Text als rofi-Theme-String ausgeben ("…" mit escapten \ und ")
rasi_string() {
    local s=${1//\\/\\\\}
    printf '"%s"' "${s//\"/\\\"}"
}

# Beschriftung für den Launcher als Theme-Schnipsel schreiben, eine Regel
# pro Zeile. launcher.sh übergibt jede Zeile als eigenes -theme-str –
# mehrere Strings in einem -theme-str verwirren rofi bei escapten Anführungszeichen.
# $1 = Dateiname des gewählten Bildes (leer, wenn es keins gibt)
write_caption() {
    local title subtitle
    local -a rules
    title=$(setting titel "閃光のアスナ")
    subtitle=$(setting untertitel "KNIGHTS OF THE BLOOD OATH")
    if [[ -n "$1" ]]; then
        title=$(setting "titel[$1]" "$title")
        subtitle=$(setting "untertitel[$1]" "$subtitle")
    fi

    if [[ -z "$title" && -z "$subtitle" ]]; then
        rules=( "sao-caption { enabled: false; }" )
    else
        if [[ -n "$title" ]]; then
            rules+=( "textbox-title { content: $(rasi_string "$title"); }" )
        else
            rules+=( "textbox-title { enabled: false; }" )
        fi
        if [[ -n "$subtitle" ]]; then
            rules+=( "textbox-subtitle { content: $(rasi_string "$subtitle"); }" )
        else
            rules+=( "textbox-subtitle { enabled: false; }" )
        fi
    fi
    printf '%s\n' "${rules[@]}" > "$CACHE_DIR/$target.theme"
}

mkdir -p "$CACHE_DIR"
link="$CACHE_DIR/$target.jpg"
last_file="$CACHE_DIR/$target.quelle"

shopt -s nullglob nocaseglob
images=( "$IMAGE_DIR"/*.{jpg,jpeg,png,webp,avif} )
shopt -u nullglob nocaseglob

if (( ${#images[@]} == 0 )); then
    # kein Bild vorhanden – Theme zeigt nur den dunklen Hintergrund
    rm -f "$link"
    [[ "$target" == launcher ]] && write_caption ""
    exit 0
fi

# ---------- Bild auswählen ----------
choice=$(setting "$target" zufall)
[[ -n "$choice" ]] || choice=zufall
if [[ "$choice" != zufall && ! -f "$IMAGE_DIR/$choice" ]]; then
    echo "bilder.conf: \"$choice\" nicht in $IMAGE_DIR gefunden – nehme Zufallsbild" >&2
    choice=zufall
fi

if [[ "$choice" == zufall ]]; then
    # möglichst nicht zweimal hintereinander dasselbe Bild
    last=$(cat "$last_file" 2>/dev/null)
    picked=$last
    while [[ "$picked" == "$last" ]]; do
        picked=${images[RANDOM % ${#images[@]}]}
        (( ${#images[@]} > 1 )) || break
    done
else
    picked="$IMAGE_DIR/$choice"
fi

[[ "$target" == launcher ]] && write_caption "${picked##*/}"

# ---------- Zuschnitt-Einstellungen ----------
crop=$(setting ausschnitt attention)
case "$crop" in
    attention|centre|entropy) ;;
    *) crop=attention ;;
esac

brightness=$(setting helligkeit 0.9)
brightness=${brightness/,/.}
[[ "$brightness" =~ ^[0-9]+([.][0-9]+)?$ ]] || brightness=0.9

# ---------- Zuschneiden (mit Cache) ----------
key=$(printf '%s\n' "$picked" "$(stat -c '%s-%Y' "$picked")" "$width" "$height" "$crop" "$brightness" | sha1sum)
out="$CACHE_DIR/$target-${key:0:16}.jpg"

if [[ ! -f "$out" ]]; then
    if ! command -v vips >/dev/null; then
        echo "bild.sh: 'vips' fehlt (Paket libvips)" >&2
        exit 1
    fi

    tmp=$(mktemp -d "$CACHE_DIR/.tmp.XXXXXX")
    img="$tmp/crop.v"
    if vips thumbnail "$picked" "$img" "$width" --height "$height" --crop "$crop" 2>/dev/null; then
        # Transparenz (PNG/WebP) auf schwarzen Hintergrund legen
        case "$(vipsheader -f bands "$img" 2>/dev/null)" in
            2|4) vips flatten "$img" "$tmp/flat.v" 2>/dev/null && img="$tmp/flat.v" ;;
        esac
        vips linear "$img" "$tmp/out.jpg[Q=90,keep=none]" "$brightness" 0 2>/dev/null \
            && mv -f "$tmp/out.jpg" "$out"
    fi
    rm -rf "$tmp"

    if [[ ! -f "$out" ]]; then
        echo "bild.sh: konnte \"$picked\" nicht verarbeiten" >&2
        exit 1
    fi

    # alte, lange nicht mehr genutzte Zuschnitte aufräumen
    find "$CACHE_DIR" -maxdepth 1 -type f -name '*-*.jpg' -mtime +60 -delete
fi

touch "$out"
ln -sfn "$out" "$link"
printf '%s\n' "$picked" > "$last_file"
