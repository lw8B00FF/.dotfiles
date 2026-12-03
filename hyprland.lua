-- === Hyprland Configuration (Lua, Hyprland 0.55+) ===
-- Migrated from hyprland.conf

local mainMod = "SUPER"

------------------
---- ENV VARS ----
------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("LC_ALL", "en_US.UTF-8")

-- EXPERIMENTAL START
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("GTK_THEME", "Adwaita-dark")
-- NOTE: the old config set XCURSOR_THEME twice (breeze_cursors, then Bibata-Modern-Ice).
-- The last one won, so that's the one kept here.
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")

hl.bind(mainMod .. " + 2", hl.dsp.exec_cmd("GTK_THEME=Catppuccin-Mocha-Mauve nautilus"))
hl.bind(mainMod .. " + 1", hl.dsp.exec_cmd("QT_STYLE_OVERRIDE=kvantum alacritty"))
-- EXPERIMENTAL STOP

----------------
-- MONITORS ----
----------------

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "auto",
    scale    = 1.3333334,
})

hl.monitor({
    output   = "HDMI-A-2",
    mode     = "1920x1080@60",
    position = "-1920x0",
    scale    = 1,
})

hl.workspace_rule({
    workspace  = "2",
    monitor    = "HDMI-A-2",
    default    = true,
})

--------------
---- CONFIG --
--------------

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})

hl.config({
    render = {
        direct_scanout = 1,
    },
})

hl.config({
    input = {
        kb_layout = "be", -- the old comment said Belgian, but the value was "us"
        kb_options = "caps:escape",

        repeat_delay = 300,
        repeat_rate  = 40,

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll        = true,
            disable_while_typing  = true,
            clickfinger_behavior  = true,
        },
    },

    general = {
        gaps_in     = 1.5,
        gaps_out    = 0,
        border_size = 2,
        col = {
            active_border   = "rgba(6b1010ff)",
            inactive_border = "rgba(3d0101ff)",
        },
    },

    -- These were sitting outside any block in the old file; they belong in misc.
    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
        enable_swallow = true,
        swallow_regex = "^alacritty$",
    },

    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 0.95,

        -- Shadows are expensive on the integrated GPU; disabling them
        -- removes a per-window render pass and makes windows feel snappier.
        shadow = {
            enabled = false,
        },

        blur = {
            enabled            = false,
            size               = 4,
            passes             = 1,
            new_optimizations  = true,
            vibrancy           = 0.1696,
            brightness         = 1,
            contrast           = 1,
            noise              = 0.01,
        },
    },

    animations = {
        enabled = true,
    },
})

-- (Gestures removed - not supported in Hyprland v0.56.2)

------------------
---- ANIMATIONS --
------------------

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

-- Animations (250ms = speed 2.5, since speed is in deciseconds).
hl.animation({ leaf = "windows",          enabled = true, speed = 2.5, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.5, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",           enabled = true, speed = 2.5, bezier = "default" })
hl.animation({ leaf = "borderangle",      enabled = true, speed = 2.5, bezier = "default" })
hl.animation({ leaf = "fade",             enabled = true, speed = 2.5, bezier = "default" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 2.5, bezier = "default" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.5, bezier = "default", style = "slidevert" })

----------------
---- BINDS -----
----------------

-- Launchers
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd("rofi -show drun -show-icons"))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd("dolphin"))
hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + C",         hl.dsp.exec_cmd("google-chrome-stable"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("~/.local/bin/powermenu"))
hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("special"))
hl.bind(mainMod .. " + M",         hl.dsp.exec_cmd("pavucontrol"))

-- Workspace navigation (arrow keys)
hl.bind(mainMod .. " + LEFT",          hl.dsp.focus({ workspace = "-1" }))
hl.bind(mainMod .. " + RIGHT",         hl.dsp.focus({ workspace = "+1" }))
hl.bind(mainMod .. " + SHIFT + LEFT",  hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.move({ workspace = "+1" }))
-- Mouse side buttons: previous / next workspace
hl.bind("mouse:275", hl.dsp.focus({ workspace = "r-1" }), { mouse = true })
hl.bind("mouse:276", hl.dsp.focus({ workspace = "r+1" }), { mouse = true })

-- Move window to workspace 1-10
for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on key 0
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Volume (with slider notification)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(
    [[pamixer -i 5 && dunstify -a "volume" -u low -h int:value:$(pamixer --get-volume) -h string:synchronous:volume "Volume: $(pamixer --get-volume)%"]]))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(
    [[pamixer -d 5 && dunstify -a "volume" -u low -h int:value:$(pamixer --get-volume) -h string:synchronous:volume "Volume: $(pamixer --get-volume)%"]]))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(
    [[pamixer -t && dunstify -a "volume" -u low -h string:synchronous:volume "Volume: $(pamixer --get-volume)%" "$(pamixer --get-mute && echo MUTED || echo UNMUTED)"]]))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))

-- Brightness (with slider notification)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(
    [[brightnessctl set +5% && dunstify -a "brightness" -u low -h int:value:$(( $(brightnessctl get) * 100 / $(brightnessctl max) )) -h string:synchronous:brightness "Brightness: $(( $(brightnessctl get) * 100 / $(brightnessctl max) ))%"]]))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(
    [[brightnessctl set 5%- && dunstify -a "brightness" -u low -h int:value:$(( $(brightnessctl get) * 100 / $(brightnessctl max) )) -h string:synchronous:brightness "Brightness: $(( $(brightnessctl get) * 100 / $(brightnessctl max) ))%"]]))

-- Window management
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.swap({ direction = "right" }))

hl.bind(mainMod .. " + SPACE",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",             hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F",     hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }))

-- Close window
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- Lock screen
hl.bind("CTRL + " .. mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Screenshots (grimblast capture -> Satty annotation editor)
-- SUPER+SHIFT+S: select a region, SUPER+SHIFT+W: active window,
-- CTRL+SUPER+SHIFT+S: whole screen, PRINT: region.
hl.bind(mainMod .. " + SHIFT + S",              hl.dsp.exec_cmd("~/.local/bin/screenshot area"))
hl.bind(mainMod .. " + SHIFT + W",              hl.dsp.exec_cmd("~/.local/bin/screenshot window"))
hl.bind("CTRL + " .. mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("~/.local/bin/screenshot screen"))
hl.bind("PRINT",                                hl.dsp.exec_cmd("~/.local/bin/screenshot area"))

-- System
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprpm reload"))
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd("wlogout"))
-- Switch to desktops 1-7 with the Belgian top-row symbol keys (& é " ' ( § è)
hl.bind(mainMod .. " + ampersand",  hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + eacute",     hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + quotedbl",   hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + apostrophe", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + parenleft",  hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + section",    hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + egrave",     hl.dsp.focus({ workspace = 7 }))

-- Display toggle moved here (was SUPER + &) so SUPER + & can switch desktops
hl.bind(mainMod .. " + CTRL + ampersand", hl.dsp.exec_cmd("~/.local/bin/toggle-display.sh"))

-- Clipboard manager
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("rofi -modi clipboard:cliphist -show clipboard -show-icons"))

-- Mouse: SUPER + left-drag moves, SUPER + right-drag resizes
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-----------------
---- AUTOSTART --
-----------------

hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("env XCURSOR_THEME=breeze_cursors XCURSOR_SIZE=24 waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("polkit-gnome-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
end)

-- === End Configuration ===
