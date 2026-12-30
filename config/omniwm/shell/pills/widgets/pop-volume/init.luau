-- Takes no room on the bar; it only makes "shell toggle pop-volume" available to the pills and shortcuts.
local source = require("../lib/audio")
local look = require("../lib/look")

function render(_ctx)
    return ui.box{ w = 0, h = 0 }
end

function popout(ctx)
    return look.panel(ctx, { w = look.width + 28, source.content(ctx, nil, source.model(ctx)) })
end
