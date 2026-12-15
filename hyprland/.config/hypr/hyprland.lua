-- Hyprland configuration

-- Monitors
local dell = "Dell Inc. DELL SE2225HM 7X6DWH4"
hl.monitor({
    output = "desc:" .. dell,
    mode = "1920x1080@100",
    position = "1920x0",
    scale = 1,
})
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local function readLine(path)
    local file = io.open(path, "r")
    if not file then return nil end
    local line = file:read("*l")
    file:close()
    return line
end

local lidClosed = (readLine("/proc/acpi/button/lid/LID0/state") or ""):match("closed") ~= nil
local lastPanelMode
local function updatePanel()
    local onAC = readLine("/sys/class/power_supply/ADP1/online") == "1"
    local mode = onAC and "1920x1080@144" or "1920x1080@60"
    if lidClosed then
        for _, monitor in ipairs(hl.get_monitors()) do
            if monitor.name ~= "eDP-1" then
                mode = "off"
                break
            end
        end
    end
    if mode == lastPanelMode then return end
    if mode == "off" then
        hl.monitor({ output = "eDP-1", disabled = true })
    else
        hl.monitor({ output = "eDP-1", mode = mode, position = "0x0", scale = 1 })
    end
    lastPanelMode = mode
end

hl.bind("switch:on:Lid Switch", function()
    lidClosed = true
    updatePanel()
end)
hl.bind("switch:off:Lid Switch", function()
    lidClosed = false
    updatePanel()
end)
updatePanel()
-- Check for charger changes and external display hot-plug without spawning processes.
hl.timer(updatePanel, { timeout = 3000, type = "repeat" })

-- Bind both groups to the remaining display when undocked or using a closed lid.
local function assignWorkspaces()
    local laptop, external
    for _, monitor in ipairs(hl.get_monitors()) do
        if monitor.name == "eDP-1" then
            laptop = monitor.name
        elseif not external or monitor.description == dell then
            external = monitor.name
        end
    end
    if not laptop and not external then return end

    local primary = laptop or external
    local secondary = external or laptop
    for id = 1, 10 do
        local target = id <= 5 and primary or secondary
        hl.workspace_rule({
            workspace = tostring(id),
            monitor = target,
            persistent = false,
            default = id == 1 or (id == 6 and primary ~= secondary),
        })
    end

    -- Existing workspaces may have migrated while a monitor was disconnected.
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.id >= 1 and ws.id <= 10 and ws.monitor then
            local target = ws.id <= 5 and primary or secondary
            if ws.monitor.name ~= target then
                hl.dispatch(hl.dsp.workspace.move({ workspace = ws.id, monitor = target }))
            end
        end
    end
end

local function scheduleWorkspaces()
    hl.timer(assignWorkspaces, { timeout = 250, type = "oneshot" })
end
hl.on("monitor.added", scheduleWorkspaces)
hl.on("monitor.removed", scheduleWorkspaces)
scheduleWorkspaces()

-- Animation presets (disabled globally below)
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 7,
    bezier = "myBezier",
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 7,
    bezier = "default",
    style = "popin 80%",
})
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 10,
    bezier = "default",
})
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 7,
    bezier = "default",
})
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 6,
    bezier = "default",
})

-- Touchpad gestures
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- Keybindings
local mainMod = "SUPER"
local wallpaperCommand = [[swaybg -i "$HOME/Documents/998 wallpapers/wall2.jpeg"]]
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + code:36", hl.dsp.exec_cmd("ghostty"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("wlogout"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("zen-beta"))
hl.bind(mainMod .. " + SHIFT + code:65", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("/home/ram/.config/rofi/launchers/type-2/launcher.sh"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("nwg-drawer"))
hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + C", hl.dsp.group.toggle())
hl.bind("ALT + Tab", hl.dsp.group.next())
hl.bind("XF86Launch2", hl.dsp.exec_cmd("dbus-send --session --dest=org.keepassxc.KeePassXC.MainWindow --type=method_call /keepassxc org.keepassxc.KeePassXC.MainWindow.lockAllDatabases; swaylock -f -i '/home/ram/Documents/998 wallpapers/Garuda-TilliDie-cube-105.png'"))

hl.window_rule({
    match = {
        class = "^(clipse)$",
    },
    float = true,
    size = "622 652",
})

hl.bind("SUPER + V", hl.dsp.exec_cmd("alacritty --class clipse -e 'clipse'"))

hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("swaync-client -t"))
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("floorp"))
hl.bind(mainMod .. " + F2", hl.dsp.exec_cmd("thunderbird"))
hl.bind(mainMod .. " + F3", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + F4", hl.dsp.exec_cmd("geany"))
hl.bind(mainMod .. " + F5", hl.dsp.exec_cmd("github-desktop"))
hl.bind(mainMod .. " + F6", hl.dsp.exec_cmd("gparted"))
hl.bind(mainMod .. " + F7", hl.dsp.exec_cmd("inkscape"))
hl.bind(mainMod .. " + F8", hl.dsp.exec_cmd("blender"))
hl.bind(mainMod .. " + F9", hl.dsp.exec_cmd("meld"))
hl.bind(mainMod .. " + F10", hl.dsp.exec_cmd("joplin-desktop"))
hl.bind(mainMod .. " + F11", hl.dsp.exec_cmd("snapper-tools"))
hl.bind(mainMod .. " + F12", hl.dsp.exec_cmd("galculator"))
hl.bind("XF86Calculator", hl.dsp.exec_cmd("pypr toggle qalc"))
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Number keys select workspaces; 0 selects workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind("ALT + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace, follow = false }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.bind(mainMod .. " + N", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + M", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mainMod .. " + comma", hl.dsp.focus({ monitor = "l" }))
hl.bind(mainMod .. " + period", hl.dsp.focus({ monitor = "r" }))
hl.bind(mainMod .. " + SHIFT + comma", hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + period", hl.dsp.window.move({ monitor = "r" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())

hl.layer_rule({
    name = "waybar-blur",
    match = {
        namespace = "waybar",
    },
    blur = true,
})

hl.bind("code:122", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 5%-"), { repeating = true })
hl.bind("code:123", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 5%+"), { repeating = true })
hl.bind("code:121", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 0%"), { locked = true })
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("pypr toggle obsidian"))
hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("pypr toggle chatgpt"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("code:232", hl.dsp.exec_cmd("brightnessctl -c backlight set 5%-"), { repeating = true })
hl.bind("code:233", hl.dsp.exec_cmd("brightnessctl -c backlight set +5%"), { repeating = true })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(
    [[pkill -TERM -u "$(id -u)" -x 'swaybg|[.]swaybg-wrapped'; exec ]] .. wallpaperCommand
))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("kill $(pgrep waybar) ; waybar"))
-- Screenshots: all outputs, selected area, focused window, focused output.
hl.bind("Print", hl.dsp.exec_cmd("grimblast save screen && notify-send Screenshot captured"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast save area && notify-send Selected\\ area captured"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd("grimblast save active && notify-send Active\\ window captured"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("grimblast save output && notify-send Output captured"))

-- Resize mode: hold arrow keys to resize; Escape returns to normal bindings.
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    hl.bind("right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
    hl.bind("left", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
    hl.bind("up", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
    hl.bind("down", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })

    hl.bind("escape", hl.dsp.submap("reset"))
end)

hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "d" }))
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "r" }))

hl.layer_rule({
    name = "launcher-blur",
    match = { namespace = "^(wofi|gtk-layer-shell)$" },
    blur = true,
})

hl.window_rule({
    match = {
        float = true,
    },
    opacity = "0.85 0.85",
})

hl.window_rule({
    match = {
        title = "^(KeePassXC - Passkey credentials)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        class = "^(org.keepassxc.KeePassXC)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        title = "^(ghostty-dropterm)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        title = "^(ghostty-dropterm-qalc)$",
    },
    float = true,
})

hl.window_rule({
    match = {
        class = "^(net\\.sapples\\.LiveCaptions)$",
    },
    pin = true,
    opacity = 0.6,
})

hl.bind("code:172", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("code:171", hl.dsp.exec_cmd("playerctl next"))
hl.bind("code:173", hl.dsp.exec_cmd("playerctl previous"))

hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("pypr toggle term"))

-- Desktop settings
hl.config({
    misc = {
        vrr = 1,
        disable_hyprland_logo = true,
    },
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        numlock_by_default = true,
        follow_mouse = 1,
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
        },
        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
    },
    general = {
        gaps_in = 2,
        gaps_out = 0,
        gaps_workspaces = 20,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(8f00ffee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 10,
        blur = {
            enabled = true,
            size = 5,
            passes = 1,
        },
    },
    animations = {
        enabled = false,
    },
    dwindle = {
        preserve_split = true,
    },
})

-- Session startup
hl.on("hyprland.start", function()
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("clipse -listen")
    hl.exec_cmd(wallpaperCommand)
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("copyq")
    hl.exec_cmd("pypr")
    hl.exec_cmd("eval $(gnome-keyring-daemon --start --components=secrets,pkcs11,ssh)")
end)

