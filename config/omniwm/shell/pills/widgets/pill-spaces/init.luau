local pill = require("../lib/pill")

function render(ctx)
    local s = pill.size(ctx)
    local inset = if s.laptop then 6 else 9
    local row = {}
    for _, workspace in ctx.data.bar.workspaces do
        local number = tonumber(workspace.name)
        -- 1-4 always show; the rest only while focused or holding windows.
        if workspace.focused or #workspace.windows > 0 or (number and number <= 4) then
            local color = if workspace.focused then "cyan" else "purple"
            table.insert(row, ui.row{
                key = workspace.id, gap = if s.laptop then 3 else 4, h = s.height, hoverOpacity = 0.7,
                onClick = "switch-workspace " .. workspace.id,
                pill.space(inset - 4),
                pill.text(s, workspace.name .. ":", color),
                pill.icon(s, if workspace.focused then "\u{F192}" else "\u{F111}", color),
            })
        end
    end
    return ui.row{ gap = 0, pill.space(s.edge), pill.pill(s, row) }
end
