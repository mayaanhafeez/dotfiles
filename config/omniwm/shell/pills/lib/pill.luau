-- Shared look: sizes for the desktop monitor and the laptop screen, text and pills.
local M = {}
M.font = "JetBrainsMono Nerd Font"

function M.size(ctx)
    local laptop = string.find(ctx.select("bar", "monitor") or "", "Built-in", 1, true) ~= nil
    if laptop then
        return { laptop = true, font = 16, height = 28, inset = 8, icon = 26, edge = 2 }
    end
    return { laptop = false, font = 16, height = 24, inset = 11, icon = 26, edge = 1 }
end

function M.text(s, text: string, color: string, extra)
    local props = { text = text, font = M.font, size = s.font, color = color, lines = 1 }
    for key, value in extra or {} do props[key] = value end
    return ui.text(props :: any)
end

-- Nerd Font icons are wider than their one-cell advance and get clipped to it, so
-- they carry a trailing space, which also serves as the gap before a label.
function M.icon(s, glyph: string, color: string)
    return M.text(s, glyph .. " ", color)
end

function M.space(width: number)
    return ui.box{ w = width, h = 1 }
end

function M.pill(s, children)
    children.h = s.height
    children.radius = 5
    children.fill = "background"
    children.gap = 0
    return ui.row(children)
end

return M
