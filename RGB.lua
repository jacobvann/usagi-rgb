local RGB = {}
RGB.__index = RGB

-- palette.png is a 4096x4096 grid of 256x256 tiles: red runs across a tile,
-- green runs down it, and blue picks the tile (16 tiles per row)

-- keep a channel a whole number in 0..255, so math results (like a color
-- multiplied by a shade) are always a valid palette entry
local function channel(v)
    v = math.floor(v + 0.5)
    if v < 0 then return 0 end
    if v > 255 then return 255 end
    return v
end

-- r, g, b (0..255) -> palette index
function RGB.color(r, g, b)
    r, g, b = channel(r), channel(g), channel(b)
    local x = r + (b % 16) * 256
    local y = g + (b // 16) * 256
    return y * 4096 + x + 1
end

-- palette index -> r, g, b (the reverse of RGB.color)
function RGB.toRGB(index)
    local i = index - 1
    local x = i % 4096
    local y = i // 4096
    local r = x % 256
    local g = y % 256
    local b = (y // 256) * 16 + (x // 256)
    return r, g, b
end

-- the standard usagi palette (PICO-8's 16 colors), as RGB palette entries
RGB.COLOR_BLACK       = RGB.color(0, 0, 0)
RGB.COLOR_DARK_BLUE   = RGB.color(29, 43, 83)
RGB.COLOR_DARK_PURPLE = RGB.color(126, 37, 83)
RGB.COLOR_DARK_GREEN  = RGB.color(0, 135, 81)
RGB.COLOR_BROWN       = RGB.color(171, 82, 54)
RGB.COLOR_DARK_GRAY   = RGB.color(95, 87, 79)
RGB.COLOR_LIGHT_GRAY  = RGB.color(194, 195, 199)
RGB.COLOR_WHITE       = RGB.color(255, 241, 232)
RGB.COLOR_RED         = RGB.color(255, 0, 77)
RGB.COLOR_ORANGE      = RGB.color(255, 163, 0)
RGB.COLOR_YELLOW      = RGB.color(255, 236, 39)
RGB.COLOR_GREEN       = RGB.color(0, 228, 54)
RGB.COLOR_BLUE        = RGB.color(41, 173, 255)
RGB.COLOR_INDIGO      = RGB.color(131, 118, 156)
RGB.COLOR_PINK        = RGB.color(255, 119, 168)
RGB.COLOR_PEACH       = RGB.color(255, 204, 170)

-- pure white (gfx.COLOR_TRUE_WHITE in usagi)
RGB.COLOR_TRUE_WHITE  = RGB.color(255, 255, 255)


return RGB
