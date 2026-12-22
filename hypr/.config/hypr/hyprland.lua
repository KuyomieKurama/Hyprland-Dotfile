-- Hyprland config (0.55+, Lua). Asuna on DP-2, Mai on DP-1.
-- Colours come from palette.toml, figures per monitor from figures.toml.

local colors = require("colors")

local terminal = "kitty"
local browser = "brave"
local fileManager = "dolphin"
local bin = os.getenv("HOME") .. "/.local/bin/"
local rofi = os.getenv("HOME") .. "/.config/rofi/"

---- Monitors ----

-- HDR; sdr_max_luminance sets how bright normal content is, in nits.
hl.monitor({
    output = "DP-2",
    mode = "2560x1440@144",
    position = "0x0",
    scale = 1,
    bitdepth = 10,
    cm = "hdr",
    sdr_max_luminance = 480,
})
hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "2560x0", scale = 1 })
-- Anything else that gets plugged in.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

for i = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(i),
        monitor = i <= 5 and "DP-2" or "DP-1",
        default = i == 1 or i == 6,
    })
end

---- Environment ----

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
-- Lets Dolphin find the Plasma application menu for "Open with".
hl.env("XDG_MENU_PREFIX", "plasma-")

---- Autostart ----

hl.on("hyprland.start", function()
    -- Unlock KWallet with the login password. Plasma does this itself, Hyprland does not.
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh -c 'until awww query >/dev/null 2>&1; do sleep 0.1; done; " .. bin .. "figures apply'")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

---- Look and feel ----

local borders = {
    asuna = { colors = { colors.asuna, colors.asuna_light }, angle = 45 },
    mai = { colors = { colors.mai, colors.mai_light }, angle = 45 },
}

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = { active_border = borders.asuna, inactive_border = colors.inactive },
        resize_on_border = true,
        layout = "dwindle",
    },
    dwindle = { preserve_split = true },
    decoration = {
        rounding = 12,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(00000066)" },
        blur = { enabled = true, size = 5, passes = 2 },
    },
    animations = { enabled = true },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = colors.base,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
    },
    input = {
        kb_layout = "de",
        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity = 0,
    },
})

-- The active border takes the colour of the monitor's character.
hl.on("monitor.focused", function(monitor)
    local border = monitor.name == "DP-1" and borders.mai or borders.asuna
    hl.config({ general = { col = { active_border = border } } })
end)

hl.curve("out", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "out" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "out", style = "popin 95%" })
hl.animation({ leaf = "layers", enabled = true, speed = 1.5, bezier = "out", style = "fade" })
-- Switched by keyboard many times a day, so without animation.
hl.animation({ leaf = "workspaces", enabled = false })

---- Rules ----

hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})
hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({
    name = "float-dialogs",
    match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol|nm-connection-editor|blueman-manager|org.kde.kcalc|kcm_networkmanagement|org.kde.kcmshell6|kcmshell6)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "translucent-dolphin",
    match = { class = "^org.kde.dolphin$" },
    opacity = "0.95 override 0.92 override",
})

---- Key bindings ----

local function run(keys, command, description)
    hl.bind(keys, hl.dsp.exec_cmd(command), { description = description })
end

run("SUPER + RETURN", terminal, "Terminal")
run("SUPER + B", browser, "Browser")
run("SUPER + E", fileManager, "Dateimanager")
run("SUPER + SPACE", rofi .. "launcher.sh", "App-Starter")
run("SUPER + CTRL + RETURN", rofi .. "launcher.sh", "App-Starter")
run("SUPER + V", bin .. "clipboard-menu", "Zwischenablage")
run("SUPER + I", "systemsettings", "Einstellungen")
run("SUPER + SHIFT + I", "hyprmod", "Hyprland-Einstellungen")
run("SUPER + N", "swaync-client -t -sw", "Mitteilungen")
run("SUPER + L", "loginctl lock-session", "Sperren")
run("SUPER + CTRL + Q", rofi .. "powermenu.sh", "Powermenü")
run("SUPER + SHIFT + S", bin .. "screenshot area", "Bildschirmfoto: Bereich")
run("SUPER + PRINT", bin .. "screenshot area", "Bildschirmfoto: Bereich")
run("PRINT", bin .. "screenshot monitor", "Bildschirmfoto: Monitor")
run("SUPER + CTRL + W", bin .. "figures cycle", "Anzahl der Figuren wechseln")
run("SUPER + SHIFT + W", bin .. "figures reset", "Anzahl der Figuren zurücksetzen")
run("SUPER + SHIFT + B", "sh -c 'pkill -x waybar; sleep 0.2; exec waybar'", "Leiste neu starten")

hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Fenster schließen" })
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { description = "Vollbild" })
hl.bind("SUPER + M", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Maximieren" })
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }), { description = "Schwebend" })
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"), { description = "Teilung drehen" })
hl.bind("SUPER + K", hl.dsp.layout("swapsplit"), { description = "Teilung tauschen" })
hl.bind("SUPER + G", hl.dsp.group.toggle(), { description = "Gruppe" })
hl.bind("ALT + TAB", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end, { repeating = true, description = "Nächstes Fenster" })

local step = {
    left = { x = -100, y = 0 },
    right = { x = 100, y = 0 },
    up = { x = 0, y = -100 },
    down = { x = 0, y = 100 },
}
for direction, delta in pairs(step) do
    hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind("SUPER + ALT + " .. direction, hl.dsp.window.swap({ direction = direction }))
    hl.bind("SUPER + SHIFT + " .. direction,
        hl.dsp.window.resize({ x = delta.x, y = delta.y, relative = true }), { repeating = true })
end

for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"), { description = "Ablagefläche" })
hl.bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "special:magic" }), { description = "Auf Ablagefläche" })
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

-- HyprMod (settings window) writes this file. It stays last so its values win.
require("hyprland-gui")
