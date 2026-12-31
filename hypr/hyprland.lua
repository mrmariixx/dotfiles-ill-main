local dsp = hl.dsp
local terminal = "alacritty"
local desktop = [["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/scripts/desktop.sh"]]

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.7 })
hl.monitor({ output = "HDMI-A-1", mode = "1440x900@59.887", position = "auto", scale = 1 })
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

local white = { active_border = "rgb(dddddd)", inactive_border = "rgb(414141)" }
local cherry = {
    active_border = { colors = { "rgb(d7263d)", "rgb(9b2431)" }, angle = 45 },
    inactive_border = "rgb(4a0d16)",
}

function set_border_theme(theme)
    hl.config({ general = { col = theme == "cherry" and cherry or white } })
end

hl.config({
    general = { gaps_in = 5, gaps_out = 20, border_size = 2, col = white, layout = "dwindle" },
    decoration = {
        rounding = 8, rounding_power = 10, inactive_opacity = 0.94,
        shadow = { enabled = true, range = 25, render_power = 4, color = "rgba(000000aa)" },
        blur = { enabled = true, size = 5, passes = 1, vibrancy = 0.18, vibrancy_darkness = 0.2 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    input = { kb_layout = "fr", follow_mouse = 1, touchpad = { natural_scroll = false } },
    misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
})
hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local curves = {
    easeOutQuint = { {0.23, 1}, {0.32, 1} },
    linear = { {0, 0}, {1, 1} },
    almostLinear = { {0.5, 0.5}, {0.75, 1} },
    quick = { {0.15, 0}, {0.1, 1} },
}
for name, points in pairs(curves) do
    hl.curve(name, { type = "bezier", points = points })
end
for _, animation in ipairs({
    { "border", 5.39, "easeOutQuint" },
    { "windows", 4.79, "easeOutQuint" },
    { "windowsIn", 4.1, "easeOutQuint", "popin 87%" },
    { "windowsOut", 1.49, "linear", "popin 87%" },
    { "fadeIn", 1.73, "almostLinear" },
    { "fadeOut", 1.46, "almostLinear" },
    { "fade", 3.03, "quick" },
    { "layers", 3.81, "easeOutQuint" },
    { "layersIn", 4, "easeOutQuint", "fade" },
    { "layersOut", 1.5, "linear", "fade" },
    { "fadeLayersIn", 1.79, "almostLinear" },
    { "fadeLayersOut", 1.39, "almostLinear" },
    { "workspaces", 2.3, "easeOutQuint", "slidevertfade" },
    { "workspacesIn", 1.21, "almostLinear", "fade" },
    { "workspacesOut", 1.94, "almostLinear", "fade" },
    { "zoomFactor", 7, "quick" },
}) do
    local leaf, speed, bezier, style = table.unpack(animation)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end

hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({
    match = { class = "^org[.]pulseaudio[.]pavucontrol$" },
    float = true, size = "435 270", move = "monitor_w-window_w-20 monitor_h-window_h-20", pin = true,
})
hl.window_rule({
    match = { title = [[^Mode.*PIP \(Picture-in-Picture\)$]] },
    float = true, size = "473 222", move = "23 monitor_h-window_h-20", pin = true,
})
hl.window_rule({ match = { class = "^org[.]kde[.]dolphin.*" }, opacity = 0.8 })
hl.window_rule({ match = { title = "^cava$" }, opacity = 0.8 })
hl.window_rule({ match = { title = "^Sober$" }, float = true, size = "1868 973", move = "18 23" })
hl.window_rule({ match = { class = "^com[.]obsproject[.]Studio$" }, float = true, size = "1880 981" })
hl.window_rule({ match = { title = "^Nouvel onglet – Brave$" }, opacity = 0.8 })
hl.window_rule({
    match = { class = "^Roblox Studio$" }, float = true, center = true, no_max_size = true, size = "1920 1080",
})
hl.layer_rule({ match = { namespace = "^wofi$" }, blur = true, ignore_alpha = 0.5 })

hl.on("hyprland.start", function()
    hl.exec_cmd(terminal)
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd(desktop .. " autostart")
end)

local function snap(side)
    local window = hl.get_active_window()
    local monitor = window and window.monitor
    if not monitor then return end

    local area = monitor.reserved
    local width = monitor.mode.width - area.left - area.right
    local left = math.floor(width / 2)
    local on_right = side == "right"

    hl.dispatch(dsp.window.fullscreen_state({ internal = 0, client = 0, window = window }))
    hl.dispatch(dsp.window.float({ action = "set", window = window }))
    hl.dispatch(dsp.window.resize({
        x = on_right and width - left or left, y = monitor.mode.height - area.top - area.bottom, window = window,
    }))
    hl.dispatch(dsp.window.move({
        x = monitor.x + area.left + (on_right and left or 0), y = monitor.y + area.top, window = window,
    }))
end

local function hide_or_restore()
    local workspace = hl.get_active_workspace()
    if not workspace then return end
    local name = "special:hidden-" .. workspace.id
    local hidden = hl.get_workspace(name)
    local windows = hidden and hidden:get_windows()
    if windows and windows[1] then
        hl.dispatch(dsp.window.move({ workspace = workspace.id, window = windows[1] }))
        hl.dispatch(dsp.focus({ window = windows[1] }))
    else
        local window = hl.get_active_window()
        if window and window.workspace and window.workspace.id == workspace.id and not window.pinned then
            hl.dispatch(dsp.window.move({ workspace = name, follow = false, window = window }))
        end
    end
end

local function scratchpad(send)
    local workspace = hl.get_active_workspace()
    if not workspace then return end
    local name = "magic-" .. workspace.id
    if send then
        hl.dispatch(dsp.window.move({ workspace = "special:" .. name, follow = false }))
    else
        hl.dispatch(dsp.workspace.toggle_special(name))
    end
end

local function bind(key, action, opts)
    hl.bind("SUPER + " .. key, action, opts)
end

bind("Space", dsp.exec_cmd("wofi --show drun"))
bind("W", dsp.exec_cmd(desktop .. " wallpapers"))
bind("P", dsp.exec_cmd(desktop .. " themes"))
bind("C", dsp.exec_cmd(desktop .. " clipboard"))
bind("SHIFT + N", dsp.exec_cmd("swaync-client -t"))
bind("S", dsp.exec_cmd("gsimplecal"))
bind("I", dsp.exec_cmd(desktop .. " media"))

local game_mode = false
bind("G", function()
    game_mode = not game_mode
    hl.config({
        animations = { enabled = not game_mode },
        decoration = { blur = { enabled = not game_mode }, shadow = { enabled = not game_mode } },
    })
    hl.notification.create({ text = game_mode and "Game mode: on" or "Game mode: off", timeout = 1800 })
end)

bind("L", dsp.exec_cmd("swaylock -c 121212"))
bind("Return", dsp.exec_cmd(terminal))
bind("B", dsp.exec_cmd(desktop .. " browser"))
bind("E", dsp.exec_cmd("dolphin"))
bind("N", dsp.exec_cmd(terminal .. " -e nmtui"))
bind("V", dsp.exec_cmd("pavucontrol"))
bind("A", dsp.exec_cmd(terminal .. " -e btop"))
bind("Q", dsp.window.close())
bind("Escape", dsp.window.close())
bind("F", dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
bind("Up", dsp.window.fullscreen_state({ internal = 1, client = 0 }))
bind("Down", dsp.window.fullscreen_state({ internal = 0, client = 0 }))
bind("Left", function() snap("left") end)
bind("Right", function() snap("right") end)
bind("SHIFT + F", dsp.window.float({ action = "toggle" }))
for _, key in ipairs({ "D", "H", "M" }) do
    bind(key, hide_or_restore)
end

-- Physical number row, including the French AZERTY symbols.
for workspace = 1, 10 do
    local key = "code:" .. (workspace + 9)
    bind(key, dsp.focus({ workspace = workspace }))
    bind("SHIFT + " .. key, dsp.window.move({ workspace = workspace }))
end

for direction, step in pairs({ left = {-40, 0}, right = {40, 0}, up = {0, -40}, down = {0, 40} }) do
    bind("CTRL + " .. direction, dsp.window.move({ direction = direction }))
    bind("SHIFT + " .. direction,
        dsp.window.resize({ x = step[1], y = step[2], relative = true }), { repeating = true })
    bind("ALT + " .. direction, dsp.focus({ direction = direction }))
end
hl.bind("Print", dsp.exec_cmd(desktop .. " region"))
bind("SHIFT + S", dsp.exec_cmd(desktop .. " region"))
bind("Print", dsp.exec_cmd(desktop .. " screen"))
bind("R", dsp.exec_cmd(desktop .. " reload"))

bind("J", dsp.layout("togglesplit"))
bind("ALT + P", dsp.window.pseudo())
bind("ALT + S", function() scratchpad(true) end)
bind("ALT + SHIFT + S", function() scratchpad(false) end)
bind("SHIFT + Escape", dsp.exit())
bind("X", dsp.exec_cmd("chromium --app=https://x.com"))
bind("T", dsp.exec_cmd("chromium --app=https://www.tiktok.com"))
bind("ALT + G", dsp.exec_cmd("chromium --app=https://gemini.google.com/app"))
bind("ALT + M", dsp.exec_cmd(terminal .. " -e telnet mapscii.me"))
bind("mouse_down", dsp.focus({ workspace = "e+1" }))
bind("mouse_up", dsp.focus({ workspace = "e-1" }))
bind("mouse:272", dsp.window.drag(), { mouse = true })
bind("mouse:273", dsp.window.resize(), { mouse = true })

for key, command in pairs({
    XF86AudioMute = "pactl set-sink-mute @DEFAULT_SINK@ toggle",
    XF86AudioLowerVolume = "pactl set-sink-volume @DEFAULT_SINK@ -5%",
    XF86AudioRaiseVolume = "pactl set-sink-volume @DEFAULT_SINK@ +5%",
    XF86MonBrightnessUp = "brightnessctl -e4 -n2 set 5%+",
    XF86MonBrightnessDown = "brightnessctl -e4 -n2 set 5%-",
}) do
    hl.bind(key, dsp.exec_cmd(command), { repeating = key ~= "XF86AudioMute", locked = true })
end
for key, command in pairs({
    XF86AudioNext = "next", XF86AudioPrev = "previous",
    XF86AudioPause = "play-pause", XF86AudioPlay = "play-pause",
}) do
    hl.bind(key, dsp.exec_cmd("playerctl " .. command), { locked = true })
end
