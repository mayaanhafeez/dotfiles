-- Rex equivalents of the shortcuts in ~/.config/tmux/tmux.conf.
local prefix_bindings = {
  { "ctrl+a",     "pane.send_key", { key = "ctrl+a" } },
  { "ctrl+space", "pane.send_key", { key = "ctrl+a" } },
  { "ctrl+s",     "pane.send_key", { key = "ctrl+s" } },
  { "q",          "client.config.reload" },
  { "shift+/",    "client.palette.toggle" },
  { "[",          "pane.copy_mode.enter" },
  { "s",          "pane.split", { direction = "down" } },
  { "v",          "pane.split", { direction = "right" } },
  { "x",          "pane.close" },
  { "e",          "pane.new_floating" },
  { "r",          "client.tab.rename" },
  { "c",          "client.tab.new" },
  { "shift+x",    "client.tab.close" },
  { "shift+6",    "client.navigate.back" }, -- Rex's history includes panes and sessions.
  { "shift+r",    "session.rename" },
  { "shift+c",    "session.new" },
  { "shift+k",    "session.close" },
  { "shift+p",    "session.previous" },
  { "shift+n",    "session.next" },
  { "f",          "sessionizer" },
}

local directions = {
  { "h", "left" },
  { "j", "down" },
  { "k", "up" },
  { "l", "right" },
}

-- Vim-style pane focus after a prefix, with direct arrow shortcuts too.
for _, pane in ipairs(directions) do
  local key, direction = pane[1], pane[2]
  table.insert(prefix_bindings, { key, "pane.focus", { direction = direction } })
  rex.bind("ctrl+alt+" .. direction, "pane.focus", { direction = direction })
  rex.bind("ctrl+alt+shift+" .. direction, "pane.resize", { direction = direction, amount = 5 })
end

for index = 1, 9 do
  local key = tostring(index)
  table.insert(prefix_bindings, { key, "client.tab.goto", { index = index } })
  rex.bind("alt+" .. key, "client.tab.goto", { index = index })
end

for _, prefix in ipairs{ "ctrl+a", "ctrl+space", "ctrl+s" } do
  for _, binding in ipairs(prefix_bindings) do
    rex.bind(prefix .. ">" .. binding[1], binding[2], binding[3])
  end
end

rex.bind("alt+enter", "pane.split", { direction = "down" })
rex.bind("alt+shift+enter", "pane.split", { direction = "right" })
rex.bind("alt+escape", "pane.close")
rex.bind("alt+left", "client.tab.previous")
rex.bind("alt+right", "client.tab.next")
rex.bind("alt+shift+left", "client.tab.move", { direction = "backward" })
rex.bind("alt+shift+right", "client.tab.move", { direction = "forward" })
rex.bind("alt+up", "session.previous")
rex.bind("alt+down", "session.next")
