local pill = require("../lib/pill")

function render(ctx)
    local s = pill.size(ctx)
    local pad = if s.laptop then 10 else 16
    local _ = ctx.data.clock -- redraw every minute
    local text = os.date(if ctx.state.weekday then "%a %d - %H:%M" else "%d - %H:%M")
    return pill.pill(s, {
        onClick = function(c, _event) c.state.weekday = not c.state.weekday end,
        onRightClick = "shell toggle pop-calendar",
        pill.space(pad), pill.text(s, text, "blue"), pill.space(pad),
    })
end
