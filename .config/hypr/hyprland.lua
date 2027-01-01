-- Hyprland Lua config (migrated from hyprland.conf)
-- https://wiki.hypr.land/configuring/

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
    supports_wide_color = false,
})

-- Desk monitor connected -> it becomes the only (primary) screen, laptop off.
-- Otherwise any other display (TV, projector) mirrors the laptop screen.
local LAPTOP = "eDP-1"
local DESK_MONITORS = { "PA278CV RCLMQS049586" } -- substrings of `hyprctl monitors` description

local function is_desk(m)
    for _, id in ipairs(DESK_MONITORS) do
        if m.description:find(id, 1, true) then return true end
    end
    return false
end

local function apply_monitor_layout()
    local laptop, desk, others = nil, nil, {}
    for _, m in ipairs(hl.get_monitors({ all = true })) do
        if m.name == LAPTOP then
            laptop = m
        elseif m.name ~= "FALLBACK" and m.enabled then -- FALLBACK: Hyprland's placeholder when no screen is left
            if not desk and is_desk(m) then desk = m else others[#others + 1] = m end
        end
    end
    if not laptop then return end -- laptop output not known yet

    if desk then
        if desk.x ~= 0 or desk.y ~= 0 then
            hl.monitor({ output = desk.name, mode = "preferred", position = "0x0", scale = 1, supports_wide_color = false })
        end
        if laptop.enabled then hl.monitor({ output = LAPTOP, disabled = true }) end
        return
    end

    if not laptop.enabled then
        -- disabled = false must be explicit: monitor rules merge, so the earlier disabled = true would stick
        hl.monitor({ output = LAPTOP, disabled = false, mode = "preferred", position = "0x0", scale = 1 })
    end
    for _, m in ipairs(others) do
        if not m.is_mirror then
            hl.monitor({ output = m.name, mode = "preferred", position = "auto", scale = 1, mirror = LAPTOP })
        end
    end
end

apply_monitor_layout()
hl.on("hyprland.start", function() apply_monitor_layout() end)
hl.on("monitor.added", function() apply_monitor_layout() end)
hl.on("monitor.removed", function() apply_monitor_layout() end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start graphical-session.target")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("avizo-service")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("brave --restore-last-session", { workspace = 1 })
    hl.exec_cmd("slack", { workspace = "9 silent" })
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 0,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "dwindle",
    },

    decoration = {
        rounding = 8,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        dim_inactive = true,
        dim_strength = 0.3,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            size     = 8,
            passes   = 3,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        numlock_by_default = true,

        touchpad = {
            natural_scroll       = false,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- 3-finger swipe to switch workspaces
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------

local alt   = "ALT"
local ctrl  = "CTRL"
local super = "SUPER"

hl.bind(alt .. " + return", hl.dsp.exec_cmd("alacritty"))
hl.bind(alt .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(super .. " + M", hl.dsp.exit())
hl.bind(ctrl .. " + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(super .. " + R", hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(super .. " + P", hl.dsp.window.pseudo())
hl.bind(alt .. " + F", hl.dsp.window.fullscreen({ mode = 1 }))
hl.bind(super .. " + L", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
hl.bind("PRINT",                  hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh area"))
hl.bind("SHIFT + PRINT",          hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh full"))
hl.bind(alt .. " + PRINT",        hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window"))

-- Workspaces
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(alt .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(alt .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Focus window
hl.bind(alt .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(alt .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(alt .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(alt .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Special workspace (scratchpad)
hl.bind(super .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(super .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind(super .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(super .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mouse
hl.bind(alt .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(alt .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh up"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh down"),     { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh mute"),     { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh mic-mute"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("lightctl -d up"),                            { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("lightctl -d down"),                          { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name  = "android-emulator",
    match = { initial_class = "Emulator" },

    tag   = "+androidemulator",
    float = true,
})

-- Ignore maximize requests from apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix XWayland drag issues
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- File pickers and dialogs: float, centered
hl.window_rule({
    name  = "float-file-dialogs",
    match = { title = "^(Open File|Open Files|Open Folder|Save File|Save As|Select a File|File Upload|Choose Files?)(.*)$" },
    float  = true,
    center = true,
    size   = "960 640",
})

hl.window_rule({
    name  = "float-portal-dialogs",
    match = { class = "^(xdg-desktop-portal-gtk|org.freedesktop.impl.portal.desktop.gtk|hyprpolkitagent|org.hyprland.polkitagent)$" },
    float  = true,
    center = true,
})

-- Picture-in-picture: small, pinned to the bottom-right corner
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture|Picture in picture)$" },
    float             = true,
    pin               = true,
    keep_aspect_ratio = true,
    size              = "480 270",
    move              = "monitor_w-490 monitor_h-280",
})

-- Frosted blur behind rofi (Launchpad)
hl.layer_rule({
    name  = "rofi-blur",
    match = { namespace = "^rofi$" },
    blur         = true,
    ignore_alpha = 0,
})
