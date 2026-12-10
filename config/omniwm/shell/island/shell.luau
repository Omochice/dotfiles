return {
    theme = "island",
    leading = { "omniwm", "workspaces", "scratchpads" },
    center = {},
    trailing = { "claude-usage", "battery", "clock" },
    workspaceBar = {
        position = "belowMenuBar",
        windowLevel = "normal",
        height = 32,
        fullWidth = true,
        reserveLayoutSpace = false,
        transparentBackground = true,
        backgroundOpacity = 0,
        showItemBackgrounds = true,
        showAccentHighlights = true,
        solidBlackBackground = false,
        showLabels = true,
        -- The app settings still carry the offset tuned for the old floating bar, which would push a full-width bar sideways.
        xOffset = 0,
        yOffset = 28,
        -- The app-level switch re-adds system-stats to the trailing lane whenever it is on.
        systemStatsButton = false,
    },
}
