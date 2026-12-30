-- Takes no room on the bar; it only makes "shell toggle pop-calendar" available to the pills and shortcuts.
local source = require("../lib/calendar")

function render(_ctx)
    return ui.box{ w = 0, h = 0 }
end

function popout(ctx)
    return source.popout(ctx)
end
