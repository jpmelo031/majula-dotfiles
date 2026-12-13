-- Majula: theme and session extras.
-- Loaded by the last line of hyprland.lua; comment out require("majula") to turn it all off.

local c = {
    background = "0E1114",
    surface    = "171C20",
    border     = "465056",
    accent     = "D1A35C",
    ember      = "E0783E",
}

local function rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

local mainMod = "SUPER"
local scripts = "~/.config/hypr/scripts/"

-------------------
----- SCREENS -----
-------------------

-- The LG W1943 sits to the left of the laptop. Its panel is 1366x768 like the laptop's (its EDID
-- asks for 1360x768, which the monitor has to stretch), so the two line up pixel for pixel.
-- Without the LG the laptop goes back to 0x0 on its own (auto-right of nothing).
-- cm = "edid": colors are converted for each panel's own primaries, read from its EDID, so they
-- look alike on both. White balance and the LG's brightness: scripts/screens and screens.conf.
hl.monitor({ output = "desc:LG Electronics W1943", mode = "1366x768@59.79", position = "0x0",        scale = 1, cm = "edid" })
hl.monitor({ output = "eDP-1",                     mode = "preferred",      position = "auto-right", scale = 1, cm = "edid" })

-- Workspaces 1-5 live on the laptop and 6-10 on the monitor, as numbered in each Waybar.
for ws = 1, 10 do
    hl.workspace_rule({
        workspace = tostring(ws),
        monitor   = ws <= 5 and "eDP-1" or "HDMI-A-1",
        default   = ws == 1 or ws == 6,
    })
end

-------------------
------ LOOK -------
-------------------

hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { rgba(c.ember), rgba(c.accent) }, angle = 45 },
            inactive_border = rgba(c.border, "99"),
        },
        resize_on_border = true,
    },

    decoration = {
        rounding = 8,

        shadow = {
            enabled        = true,
            range          = 14,
            render_power   = 3,
            color          = rgba("000000", "88"),
            color_inactive = rgba("000000", "44"),
        },

        blur = {
            enabled  = true,
            size     = 6,
            passes   = 2,
            vibrancy = 0.15,
            noise    = 0.02,
            popups   = true,
        },
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = rgba(c.background),
    },

    -- The HD 620 is shared with games: when a frame of the desktop is late, Hyprland switches
    -- to triple buffering instead of waiting a whole refresh for it.
    render = {
        new_render_scheduling = true,
    },
})

-- Num Lock always on, and the keypad covers the broken 5 and 6 keys:
-- Shift + keypad 1..0 types ! @ # $ % ¨ & * ( ). See ~/.config/xkb/symbols/majula.
-- Touchpad scrolling at half speed (raise scroll_factor if it feels too slow).
hl.config({
    input = {
        kb_layout  = "br",
        kb_options = "majula:keypad",
        numlock_by_default = true,
        touchpad = {
            scroll_factor = 0.5,
        },
    },
})

-- Blur behind the bar and notifications.
hl.layer_rule({
    name  = "majula-blur",
    match = { namespace = "^(waybar|notifications)$" },
    blur  = true,
    ignore_alpha = 0.2,
})

hl.window_rule({
    name   = "majula-float-tools",
    match  = { class = "^(org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager|qt6ct)$" },
    float  = true,
    size   = "760 480",
    center = true,
})

-- scrcpy (the phone mirror) floats in the middle at the phone's own size instead of being
-- stretched into a tile.
hl.window_rule({
    name   = "scrcpy-float",
    match  = { class = "^scrcpy$" },
    float  = true,
    center = true,
})

-- OBS lives on workspace 10 (the LG): the main window and every dialog open there, and none of
-- them take focus on their own, so OBS never pulls the mouse out of a game on the laptop.
-- Hover a dialog to focus it (follow_mouse = 1).
hl.window_rule({
    name  = "obs-own-workspace",
    match = { class = "^com\\.obsproject\\.Studio$" },
    workspace        = "10 silent",
    no_initial_focus = true,
})

-------------------
---- AUTOSTART ----
-------------------

-- nm-applet and blueman-applet start on their own (XDG autostart).
-- blueman's own tray icon is turned off by install.sh; Waybar's bluetooth module replaces it.
hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm app -- swaync")   -- notifications, styled like the game's messages
    hl.exec_cmd("uwsm app -- waybar")
    hl.exec_cmd("uwsm app -- hyprpaper")
    hl.exec_cmd("uwsm app -- hypridle")
    hl.exec_cmd("uwsm app -- wl-paste --watch cliphist store")
    -- Sound effects in the background: mono + EQ for the headset, flat for the speakers.
    -- Started without its window; open it from Attune spells or the app list.
    hl.exec_cmd("command -v easyeffects >/dev/null && uwsm app -- easyeffects --service-mode --hide-window")
    hl.exec_cmd("uwsm app -- /usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("uwsm app -- " .. scripts .. "screens")   -- the monitor dims with the laptop
    -- A copy of Hyprland's log on disk, so a crash leaves a trail (~/.local/state/hypr-crashlogs).
    hl.exec_cmd(scripts .. "keep-log")
end)

------------------
---- KEYBINDS ----
------------------

-- Super+R opens the bonfire menu (Dark Souls II style): Travel (apps), Attune spells (sound),
-- Burn (session) and Item box (clipboard). Pressing it again closes the menu.
hl.unbind(mainMod .. " + R")
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(scripts .. "bonfire"))

hl.bind(mainMod .. " + B",          hl.dsp.exec_cmd("zen-browser"))
hl.bind(mainMod .. " + F",          hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + L",          hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mainMod .. " + ESCAPE",     hl.dsp.exec_cmd(scripts .. "bonfire burn"))
hl.bind(mainMod .. " + SHIFT + V",  hl.dsp.exec_cmd(scripts .. "bonfire items"))
hl.bind("PRINT",                    hl.dsp.exec_cmd(scripts .. "screenshot area"))
hl.bind("SHIFT + PRINT",            hl.dsp.exec_cmd(scripts .. "screenshot full"))
hl.bind("F9",                       hl.dsp.exec_cmd(scripts .. "obs-clip"))   -- OBS: save the last 30 s as a clip
hl.bind(mainMod .. " + SHIFT + R",  hl.dsp.exec_cmd(scripts .. "rice"))   -- rice showcase (again = close)

-- Broken F2 and F5: AltGr + the key to their left sends them to the active window.
hl.bind("MOD5 + F1", hl.dsp.send_shortcut({ mods = "", key = "F2" }))
hl.bind("MOD5 + F4", hl.dsp.send_shortcut({ mods = "", key = "F5" }))

-- Super + keypad 1..9 and 0 (= 10) switch workspaces; with Shift, the window goes along.
-- Uses the physical key codes, so it works with Num Lock on or off.
local keypad = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }

for workspace, code in ipairs(keypad) do
    hl.bind(mainMod .. " + code:" .. code,             hl.dsp.focus({ workspace = workspace }))
    hl.bind(mainMod .. " + SHIFT + code:" .. code,     hl.dsp.window.move({ workspace = workspace }))
end
