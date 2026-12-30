-- OmniWM port of ~/.config/hyprspace/config.toml.
-- Plain shortcuts, gaps and app rules live in settings.luau; this file holds the
-- bindings that need logic. Saving either file reloads it.

local wm = omniwm

-- alt-h/j/k/l: focus, then move the mouse to the window ("window-lazy-center").
-- The warp is armed only here, so workspace switches never move the cursor.
local WARP = [[
function run(a) {
  ObjC.import("CoreGraphics"); ObjC.import("AppKit");
  const [x, y, w, h] = a.map(Number);
  const top = $.NSScreen.screens.objectAtIndex(0).frame.size.height - (y + h);
  const m = $.CGEventGetLocation($.CGEventCreate(null));
  if (m.x >= x && m.x <= x + w && m.y >= top && m.y <= top + h) return;
  $.CGWarpMouseCursorPosition({ x: x + w / 2, y: top + h / 2 });
}
]]
local warpArmedAt = 0

for key, direction in { H = "left", J = "down", K = "up", L = "right" } do
    wm.keymap.set("Option+" .. key, function(_ctx)
        warpArmedAt = os.time()
        wm.dispatch(wm.cmd.focus(direction :: any))
    end, { label = "Focus " .. direction })
end

wm.on("window.active", function(event)
    if os.time() - warpArmedAt > 1 then return end
    warpArmedAt = 0
    for _, window in event.windows or {} do
        local f = window.frame
        if window.id == event.id and f then
            wm.launch({
                "/usr/bin/osascript", "-l", "JavaScript", "-e", WARP,
                tostring(f.x), tostring(f.y), tostring(f.width), tostring(f.height),
            })
        end
    end
end, { reads = { "windows", "frames" } })

-- alt -/= width, alt shift -/= height. Floating windows change by 50pt around their
-- center. Tiled windows move their split by dwindle.resizeStepPercent (2% of the
-- split, about 50pt of a 2560pt-wide screen); height takes two steps to match.
local function resize(axis: "horizontal" | "vertical", grow: boolean)
    return function(ctx)
        for _, window in ctx.windows or {} do
            local f = window.frame
            if window.id == ctx.windowId and window.floating and f then
                local delta = if grow then 50 else -50
                if axis == "horizontal" then
                    local width = math.max(100, f.width + delta)
                    wm.dispatch("window", "set-floating-frame", window.id,
                        { x = f.x - (width - f.width) / 2, width = width })
                else
                    local height = math.max(100, f.height + delta)
                    wm.dispatch("window", "set-floating-frame", window.id,
                        { y = f.y - (height - f.height) / 2, height = height })
                end
                return
            end
        end
        local step = wm.cmd.resize(axis, if grow then "grow" else "shrink")
        wm.dispatch(step)
        if axis == "vertical" then wm.dispatch(step) end
    end
end
local resizeReads = { reads = { "windows", "frames" } }
wm.keymap.set("Option+Minus", resize("horizontal", false), resizeReads)
wm.keymap.set("Option+Equal", resize("horizontal", true), resizeReads)
wm.keymap.set("Option+Shift+Minus", resize("vertical", false), resizeReads)
wm.keymap.set("Option+Shift+Equal", resize("vertical", true), resizeReads)

-- A tiled window that becomes floating is centered at 62.5% of its screen, like Hyprspace.
wm.on("window.update_state", function(event)
    if not event.floating then return end
    for _, window in event.windows or {} do
        if window.id == event.id then
            for _, monitor in event.monitors or {} do
                local area = monitor.visibleFrame
                if monitor.id == window.monitor and area then
                    local width, height = area.width * 0.625, area.height * 0.625
                    wm.dispatch("window", "set-floating-frame", window.id, {
                        x = area.x + (area.width - width) / 2, y = area.y + (area.height - height) / 2,
                        width = width, height = height,
                    })
                end
            end
        end
    end
end, { reads = { "windows", "monitors", "frames", "details" } })

-- alt-0 / alt-shift-0: second monitor, counted left to right like Hyprspace.
local function secondMonitor(ctx)
    local monitors = {}
    for _, monitor in ctx.monitors or {} do
        if monitor.frame then table.insert(monitors, monitor) end
    end
    table.sort(monitors, function(a, b)
        if a.frame.x ~= b.frame.x then return a.frame.x < b.frame.x end
        return a.frame.y > b.frame.y
    end)
    return monitors[2]
end
wm.keymap.set("Option+0", function(ctx)
    local monitor = secondMonitor(ctx)
    if not monitor then return end
    for _, workspace in ctx.workspaces or {} do
        if workspace.visible and workspace.monitor == monitor.id then
            wm.dispatch("workspace", "focus-name", { id = workspace.id })
        end
    end
end, { reads = { "monitors", "workspaces", "frames", "details" }, label = "Focus monitor 2" })
wm.keymap.set("Option+Shift+0", function(ctx)
    local monitor = secondMonitor(ctx)
    if monitor and ctx.windowId then
        wm.dispatch("window", "move-to-workspace", ctx.windowId, { display = monitor.id })
    end
end, { reads = { "monitors", "frames" }, label = "Move window to monitor 2" })

-- Rebuild the workspace either as one tab group (the closest thing to an accordion)
-- or as a fresh, evenly split dwindle layout.
local function rebuild(ctx, grouped: boolean)
    local tree = ctx.dwindle
    if not tree then return end
    local windows, active = {}, 1
    for _, node in tree.nodes do
        if node.kind == "leaf" then
            for _, id in node.members do
                table.insert(windows, id)
                if id == ctx.windowId then active = #windows end
            end
        end
    end
    if #windows < 2 then return end
    local nodes = {}
    if grouped then
        nodes = { { kind = "leaf", members = windows, active = active } }
    else
        for index, id in windows do
            if index < #windows then
                local orientation = if index % 2 == 1 then "horizontal" else "vertical"
                table.insert(nodes, { kind = "split", orientation = orientation, ratio = 1 })
            end
            table.insert(nodes, { kind = "leaf", members = { id }, active = 1 })
        end
    end
    wm.dispatch("dwindle", "replace",
        { workspaceId = tree.workspaceId, revision = tree.revision, nodes = nodes } :: any)
end

-- alt-, : toggle between one tab group and tiles.
local function toggleGroup(ctx)
    local tree = ctx.dwindle
    if tree then rebuild(ctx, #tree.nodes > 1) end
end
wm.keymap.set("Option+Comma", toggleGroup, { reads = { "dwindle" }, label = "Toggle tab group" })
wm.keymap.set("Option+Shift+Comma", toggleGroup, { reads = { "dwindle" }, label = "Toggle tab group" })

-- Service mode: alt-shift-; then r (reset sizes), f (toggle floating), or Escape.
local service = wm.keymap.mode("service", { oneShot = true })
local inService = false
wm.on("keybinds.submap", function(event) inService = event.name == "service" end)
wm.keymap.set("Option+Shift+Semicolon", function(_ctx)
    wm.dispatch(if inService then wm.cmd.exitKeyboardMode() else service)
end, { label = "Service mode" })
wm.keymap.set("R", function(ctx) rebuild(ctx, false) end, { mode = "service", label = "Reset layout", reads = { "dwindle" } })
wm.keymap.set("F", wm.cmd.toggleFocusedWindowFloating(), { mode = "service", label = "Toggle floating" })

-- Tell SketchyBar about workspace changes (same event Hyprspace sends).
wm.on("workspace.active", function(event)
    if event.name then
        wm.launch({
            "/opt/homebrew/bin/sketchybar", "--trigger", "hyprspace_workspace_change",
            "FOCUSED_WORKSPACE=" .. event.name,
        })
    end
end)

-- Shifted twin of alt-/ from the Hyprspace config.
wm.keymap.set("Option+Shift+Slash", wm.cmd.toggleSplit())

-- Pills bar (shell/pills): publish states its widgets can't read, and run its clicks.
local HOME = "/Users/ayaanhafeez"
local barState: { [string]: string } = {}
local function refreshBar()
    wm.launch({ HOME .. "/.config/omniwm/bin/bar-status" }, function(result)
        for key, value in string.gmatch(result.stdout, "(%w+)=(%w+)") do
            if barState[key] ~= value then
                barState[key] = value
                wm.dispatch("shell", "set", "bar." .. key, value)
            end
        end
    end)
end
wm.timer({ afterSeconds = 1 }, refreshBar)
wm.timer({ everySeconds = 5 }, refreshBar)

for name, action in {
    ["Bar: Agents"] = "agents",
    ["Bar: Tailscale"] = "tailscale",
    ["Bar: Toggle Tailscale"] = "tailscale-toggle",
    ["Bar: Toggle Coffee"] = "coffee",
    ["Bar: Coffee Menu"] = "coffee-menu",
    ["Bar: btop"] = "btop",
    ["Bar: htop"] = "htop",
    ["Bar: Sound Settings"] = "sound-settings",
} do
    wm.command(name, function(_ctx)
        wm.launch({ HOME .. "/.config/omniwm/bin/bar-action", action }, function(_result) refreshBar() end)
    end, { fromWidgets = true })
end
