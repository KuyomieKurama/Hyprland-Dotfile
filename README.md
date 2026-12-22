# Hyprland-Dotfile

Hyprland-Konfiguration mit Asuna Yuuki (Sword Art Online) auf dem linken und Sakurajima Mai (Bunny Girl Senpai) auf dem rechten Monitor. Gebaut für Arch Linux und Hyprland ab 0.55 (Lua-Config).

## Installation

```bash
git clone git@github.com:KuyomieKurama/Hyprland-Dotfile.git ~/dotfile
cd ~/dotfile
./install.sh --packages   # ohne --packages, wenn die Pakete schon da sind
./sddm/install.sh         # optional: Asuna-Hintergrund im Login (Breeze-Theme von Plasma)
```

Danach im Login-Bildschirm „Hyprland (uwsm-managed)“ wählen. Vorhandene Configs landen in `~/.local/state/hyprland-dotfile/`.

Rückgängig: `stow -D --no-folding -t ~ apps bin hypr kde kitty rofi swaync waybar`, dann die Sicherung zurückkopieren.

## Bilder

Die Bilder liegen nicht im Repo, weil die Rechte bei den Urhebern liegen. `get-images.sh` lädt, was in `images.tsv` steht. Eigene Bilder kommen nach `~/Bilder/Hyprland/asuna/` und `~/Bilder/Hyprland/mai/` und werden nach Namen sortiert verwendet.

`~/.config/hypr/figures.toml` legt fest, wer auf welchem Monitor steht, wie viele Figuren nebeneinander erscheinen (1 bis 3) und wo die Figur im Bild sitzt.

```bash
figures count 3 DP-1   # drei Figuren auf DP-1
figures cycle          # 1, 2, 3 auf dem aktiven Monitor durchschalten
figures reset          # zurück zu figures.toml
```

## Farben

Alle Farben stehen in `hypr/.config/hypr/palette.toml`. Nach einer Änderung `theme/build.py` ausführen. Das Skript schreibt die Farbdateien für Hyprland, hyprlock, waybar, swaync, kitty, rofi, Dolphin, Konsole und SDDM.

## Leiste

- Klick auf das Datum öffnet den Kalender, Escape oder ein Klick daneben schließt ihn.
- Die Symbole links zeigen die offenen Programme des Monitors. Klick holt das Fenster nach vorn, Mittelklick schließt es.

## Hyprland-Einstellungen mit Oberfläche

`Super+Umschalt+I` öffnet [HyprMod](https://github.com/BlueManCZ/hyprmod) (AUR-Paket `hyprmod`, nicht in `packages.txt`). Es speichert nur in `hyprland-gui.lua`. Diese Datei wird zuletzt geladen, ihre Werte gehen also vor. Der linke Monitor steht dort schon drin, weil HyprMod HDR-Werte aus `hyprland.lua` sonst beim ersten Speichern verliert. Zum Zurücksetzen den Inhalt löschen und `hyprctl reload` ausführen.

## Schlüsselbund

Hyprland nutzt denselben KWallet wie Plasma. Er wird beim Login über SDDM mit dem Anmeldepasswort entsperrt, solange beide Passwörter gleich sind. Die Dateien in `apps/` sagen Brave, Vesktop und Electron-Programmen, dass sie ihn verwenden sollen.

## Tasten

| Kürzel | Aktion |
|---|---|
| Super + Enter / B / E | Terminal / Browser / Dateien |
| Super + Leertaste | App-Starter |
| Super + Q / F / M / T | Schließen / Vollbild / Maximieren / Schwebend |
| Super + Pfeile | Fokus |
| Super + Umschalt + Pfeile | Größe ändern |
| Super + Alt + Pfeile | Fenster tauschen |
| Super + 1 bis 0 | Arbeitsfläche (1 bis 5 links, 6 bis 10 rechts) |
| Super + Umschalt + 1 bis 0 | Fenster dorthin verschieben |
| Super + I | Einstellungen (Netzwerk: Klick auf LAN in der Leiste) |
| Super + V / N / L | Zwischenablage / Mitteilungen / Sperren |
| Super + Umschalt + S, Druck | Bildschirmfoto Bereich, Monitor |
| Super + Strg + W | Anzahl der Figuren wechseln |
| Super + Strg + Q | Powermenü |
