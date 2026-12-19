-- FeatherShell: Hyprland integration (Hyprland 0.57+, which only reads Lua configs).
-- Load it from ~/.config/hypr/hyprland.lua (install.sh --hypr does this for you):
--   dofile(os.getenv("HOME") .. "/projects/feathershell/hypr/feathershell.lua")
-- Load it last, so its look-and-feel settings override yours.

local here = debug.getinfo(1, "S").source:match("^@(.*/)") or ""

---- Start the shell ---------------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c feathershell")
end)

---- Keybinds (handled by GlobalShortcut in shell.qml) -------------------------
hl.bind("SUPER + SPACE", hl.dsp.global("feathershell:launcher"))
hl.bind("SUPER + A",     hl.dsp.global("feathershell:controlcenter"))
hl.bind("SUPER + N",     hl.dsp.global("feathershell:notifications"))
-- Show what the yellow traffic light minimized
hl.bind("SUPER + SHIFT + M", hl.dsp.workspace.toggle_special("minimized"))

---- Blur behind the shell's translucent surfaces -------------------------------
hl.layer_rule({
    name         = "feathershell-blur",
    match        = { namespace = "^(feathershell-.*)$" },
    blur         = true,
    ignore_alpha = 0.3,
})

---- Mac-like windows ------------------------------------------------------------
hl.config({
    general = {
        border_size = 0,
        gaps_in     = 6,
        gaps_out    = 12,
    },
    decoration = {
        rounding = 8,   -- also how far the title bar overlaps the window (see hyprbars.lua)
        shadow = {
            enabled        = true,
            range          = 30,
            render_power   = 3,
            offset         = { 0, 10 },
            color          = "rgba(00000055)",
            color_inactive = "rgba(00000030)",
        },
    },
})

---- Traffic-light window buttons (hyprbars plugin) ------------------------------
local bars = here .. "hyprbars.lua"
local f = io.open(bars, "r")
if f then
    f:close()
    dofile(bars)
end
