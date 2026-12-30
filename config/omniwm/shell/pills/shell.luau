-- Port of ~/.config/sketchybar. Colours come from themes/current.luau, which
-- ~/.config/omniwm/bin/bar-status regenerates whenever set-theme changes the theme.
return {
    theme = "current",
    leading = { "pill-spaces" },
    center = { "pill-clock" },
    trailing = { "pop-calendar", "pop-volume", "pop-battery", "pop-wifi", "pill-system" },
    priority = { "pill-spaces", "pill-system", "pill-clock" },
    widgets = { ["pill-system"] = { interval = 2 } },
    monitorBarOverrides = {
        {
            height = 37, -- the laptop's menu bar is taller (37.5)
            id = "5B0E6C52-3F0B-4E0C-9C1D-7A5C2E9D4F10",
            monitorDisplayUUID = "37D8832A-2D66-02CA-B9F7-8F30A301B230",
            monitorName = "Built-in Retina Display",
        },
    },
    workspaceBar = {
        position = "overlappingMenuBar",
        height = 30, -- same as the macOS menu bar
        windowLevel = "normal", -- under the macOS menu bar, so that one covers this when it slides down
        fullWidth = true,
        reserveLayoutSpace = false, -- the top gap in settings.luau already clears the bar
        transparentBackground = true,
        backgroundOpacity = 0,
        showItemBackgrounds = false,
        solidBlackBackground = false,
        systemStatsButton = false,
        xOffset = 0,
        yOffset = 0,
    },
}
