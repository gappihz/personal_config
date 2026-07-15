-- Initialize Configuration
local wezterm = require("wezterm")
local config = wezterm.config_builder()
local opacity = 0.95

-- Font Configuration
config.font = wezterm.font_with_fallback({
    {
        family = "JetBrainsMono Nerd Font",
        weight = "Regular",
    },
    "Noto Color Emoji",
})
config.font_size = 12

-- Color Configuration
config.colors = require("colors.cyberdream")
config.force_reverse_video_cursor = true

-- Window Configuration
config.initial_rows = 40
config.initial_cols = 160
config.window_decorations = "RESIZE"
config.window_background_opacity = opacity
config.window_close_confirmation = "NeverPrompt"

-- Performance Settings
config.max_fps = 144
config.animation_fps = 60
config.cursor_blink_rate = 250

-- Tab Bar Configuration
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.show_tab_index_in_tab_bar = false
config.use_fancy_tab_bar = false
config.colors.tab_bar = {
    background = "rgba(22, 24, 26, 1)",
    new_tab = { fg_color = "#16181a", bg_color = "#bd5eff" },
    new_tab_hover = { fg_color = "#16181a", bg_color = "#ffffff" },
}

-- Tab Formatting
wezterm.on("format-tab-title", function(tab, _, _, _, hover)
    local background = "#3c4048"
    local foreground = "#ffffff"

    if tab.is_active then
        background = "#ffffff"
        foreground = "#16181a"
    elseif hover then
        background = "#5ef1ff"
        foreground = "#16181a"
    end

    local title = tostring(tab.tab_index + 1)
    return {
        { Foreground = { Color = background } },
        { Text = "█" },
        { Background = { Color = background } },
        { Foreground = { Color = foreground } },
        { Text = title },
        { Foreground = { Color = background } },
        { Text = "█" },
    }
end)

-- Keybindings
config.keys = {
    { key = "v", mods = "CTRL", action = wezterm.action({ PasteFrom = "Clipboard" }) },
    { key = '"', mods = "ALT", action = wezterm.action.SplitVertical { domain = "CurrentPaneDomain" } },
    { key = "%", mods = "ALT", action = wezterm.action.SplitHorizontal { domain = "CurrentPaneDomain" } },
    { key = "h", mods = "ALT", action = wezterm.action.ActivatePaneDirection "Left" },
    { key = "l", mods = "ALT", action = wezterm.action.ActivatePaneDirection "Right" },
    { key = "k", mods = "ALT", action = wezterm.action.ActivatePaneDirection "Up" },
    { key = "j", mods = "ALT", action = wezterm.action.ActivatePaneDirection "Down" },
}

-- Default Shell (Linux)
config.default_prog = { "bash" }

return config
