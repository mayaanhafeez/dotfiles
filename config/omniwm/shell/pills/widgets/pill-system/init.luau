local pill = require("../lib/pill")

local LEVELS = { "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█" }
local BATTERY = { "\u{F008E}", "\u{F007A}", "\u{F007B}", "\u{F007C}", "\u{F007D}", "\u{F007E}",
    "\u{F007F}", "\u{F0080}", "\u{F0081}", "\u{F0082}", "\u{F0079}" }

-- Programs run from init.luau, which registers these command names.
local function flex(name: string)
    return function(_ctx, _event) omniwm.invokeFlexCommand(name) end
end

local function cell(s, props)
    props.h = s.height
    props.gap = 0
    props.hoverOpacity = 0.7
    return ui.row(props)
end

local function labelled(s, props, icon: string, label: string, color: string)
    props[1] = pill.space(s.inset)
    props[2] = pill.icon(s, icon, color)
    props[3] = pill.space(3)
    props[4] = pill.text(s, label, color)
    props[5] = pill.space(s.inset - 3)
    return cell(s, props)
end

local function iconCell(s, props, icon: string, color: string)
    props.w = s.icon
    props.center = true
    props[1] = pill.icon(s, icon, color)
    return cell(s, props)
end

-- Tailscale's mark: a 3x3 grid, middle row and bottom centre solid.
local function tailscale(s, state: string)
    local color = if state == "on" then "cyan" elseif state == "alert" then "red" else "mutedForeground"
    local dot = if s.laptop then 3 else 4
    local column = { gap = dot / 2 }
    for y = 1, 3 do
        local row = { gap = dot / 2 }
        for x = 1, 3 do
            local solid = y == 2 or (y == 3 and x == 2)
            row[x] = ui.box{ w = dot, h = dot, radius = dot / 2, fill = color, opacity = if solid then 1 else 0.35 }
        end
        column[y] = ui.row(row)
    end
    return ui.stack{ key = "tailscale", w = s.icon, h = s.height, hoverOpacity = 0.7, help = "Tailscale",
        onClick = flex("Bar: Tailscale"), onRightClick = flex("Bar: Toggle Tailscale"), ui.column(column) }
end

function render(ctx)
    local s = pill.size(ctx)
    local data = ctx.data
    local vars = data.vars
    local row = {}
    local function add(element) table.insert(row, element) end

    local vpn = vars["bar.tailscale"] or "none"
    if vpn ~= "none" then add(tailscale(s, vpn)); add(pill.space(4)) end

    local awake = vars["bar.coffee"] == "1"
    add(iconCell(s, { key = "coffee", help = "Amphetamine", onClick = flex("Bar: Toggle Coffee"),
        onRightClick = flex("Bar: Coffee Menu") },
        if awake then "\u{F0176}" else "\u{F06CA}", if awake then "cyan" else "mutedForeground"))
    add(pill.space(4))

    local agents = vars["bar.agents"] or "none"
    if agents ~= "none" then
        add(iconCell(s, { key = "agents", help = "Agents", onClick = flex("Bar: Agents") },
            "\u{F06A9}", if agents == "busy" then "cyan" else "purple"))
        add(pill.space(4))
    end

    local volume = data.volume
    local icon, label = "\u{F028}", "--"
    if data.muted then icon, label = "\u{F466}", "mute"
    elseif volume then
        icon = if volume == 0 then "\u{F466}" elseif volume < 34 then "\u{F026}"
            elseif volume < 67 then "\u{F027}" else "\u{F028}"
        label = string.format("%d%%", math.floor(volume + 0.5))
    end
    add(labelled(s, { key = "volume", onClick = "shell toggle pop-volume", onRightClick = flex("Bar: Sound Settings"),
        onScroll = function(_ctx, event)
            if event.dy ~= 0 then omniwm.run(if event.dy > 0 then "volume up" else "volume down") end
        end }, icon, label, "pink"))

    local battery = data.battery
    if battery then
        local plugged = data.charging or (data.power ~= nil and data.power.source == "ac")
        local color = if battery <= 20 and not plugged then "red" else "yellow"
        add(labelled(s, { key = "battery", onClick = "shell toggle pop-battery" },
            if plugged then "\u{F0084}" else BATTERY[math.min(11, math.floor(battery / 10) + 1)],
            string.format("%d%%", math.floor(battery + 0.5)), color))
    end

    local kind = if data.connection then data.connection.kind else "none"
    add(cell(s, { key = "network", onClick = "shell toggle pop-wifi", onRightClick = "wifi settings",
        pill.space(s.inset),
        pill.icon(s, if kind == "none" then "\u{F0920}" elseif kind == "wifi" then "\u{F0922}" else "\u{F0200}",
            "foreground"),
        pill.space(s.inset - 6) }))

    -- Four bars, each the average of a quarter of the cores.
    local graph = ""
    local cores = if data.cpuDetail then data.cpuDetail.cores else {}
    local sums, counts = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }
    for index, load in cores do
        local group = math.floor((index - 1) * 4 / #cores) + 1
        sums[group] += load
        counts[group] += 1
    end
    for group = 1, 4 do
        local load = if counts[group] > 0 then sums[group] / counts[group] else 0
        graph ..= LEVELS[math.clamp(math.floor(load / 100 * 7) + 1, 1, 8)]
    end
    add(labelled(s, { key = "cpu", help = "Open htop", onClick = flex("Bar: htop") }, "\u{F2DB}",
        string.format("%s %3.0f%%", graph, data.cpu or 0), "foreground"))

    -- App + wired + compressed, the same sum the SketchyBar helper used.
    local memory = data.memoryDetail
    local gib = 1073741824
    add(labelled(s, { key = "memory", help = "Open btop", onClick = flex("Bar: btop") }, "\u{EFC5}",
        if memory then string.format("%.1fG/%.1fG", (memory.app + memory.wired + memory.compressed) / gib,
            memory.total / gib) else "--.-G/--.-G", "foreground"))

    return ui.row{ gap = 0, pill.pill(s, row), pill.space(s.edge) }
end
