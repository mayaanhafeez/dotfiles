local config_file = os.getenv("REX_CONFIG")
local config_dir = (config_file and config_file:match("^(.*)/[^/]+$"))
  or ((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/rex")

require("rex-sessionizer").setup{
  work_dir = "~/work",
  picker = "native",
  script = config_dir .. "/project-picker.sh",
}

rex.bind("ctrl+f", "sessionizer")
require("tmux-keys")
