-- Traffic-light window buttons on the left, via the hyprbars plugin.
-- Build the plugin first with ./scripts/build-hyprbars.sh.
-- feathershell.lua loads this file.

local so = os.getenv("HOME") .. "/.local/lib/hyprland/hyprbars.so"
local f = io.open(so, "r")
if not f then return end
f:close()

hl.plugin.load(so)

hl.config({
    plugin = {
        hyprbars = {
            enabled                    = true,
            bar_height                 = 24,   -- visible height is this + decoration.rounding
            bar_color                  = "rgb(ececec)",
            ["col.text"]               = "rgb(4d4d4d)",
            bar_text_size              = 10,
            bar_text_font              = "Inter",
            bar_text_weight            = "semibold",
            bar_text_align             = "center",
            bar_buttons_alignment      = "left",
            bar_part_of_window         = true,
            bar_precedence_over_border = true,
            -- FeatherShell patch: draw the bar over the window's rounded top
            -- corners so bar and content meet on a straight edge (hides the
            -- top `decoration.rounding` px of each window)
            bar_cover_corners          = true,
            bar_padding                = 12,
            bar_button_padding         = 8,
            icon_on_hover              = true,
            inactive_button_color      = "rgb(d0d0d0)",
            on_double_click            = "hyprctl dispatch \"hl.dsp.window.fullscreen({ mode = 'maximized' })\"",
        },
    },
})

-- With left alignment, the first button declared sits leftmost: close, minimize, zoom.
local buttons = {
    { bg = "rgb(ff5f57)", icon = "×", action = "hl.dsp.window.close()" },
    { bg = "rgb(febc2e)", icon = "–", action = "hl.dsp.window.move({ workspace = 'special:minimized', follow = false })" },
    { bg = "rgb(28c840)", icon = "+", action = "hl.dsp.window.fullscreen({ mode = 'maximized' })" },
}

for _, b in ipairs(buttons) do
    hl.plugin.hyprbars.add_button({
        bg_color = b.bg,
        fg_color = "rgb(4d0000)",
        size     = 13,
        icon     = b.icon,
        action   = "hyprctl dispatch \"" .. b.action .. "\"",
    })
end
