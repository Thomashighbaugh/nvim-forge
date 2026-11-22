-- ╭──────────────────────────────────────────────────────────╮
-- │  forge.colors.display-p3 — same palette, P3 gamut        │
-- │                                                          │
-- │  sRGB hex converted colorimetrically to Display-P3.      │
-- │  Use when the terminal and Neovim support wide gamut:    │
-- │    require('forge').setup { config = { colors = {        │
-- │      space = 'display-p3' } } }                          │
-- ╰──────────────────────────────────────────────────────────╯

local srgb = require('forge.colors.srgb')

local M = {}

-- sRGB (D65) -> XYZ
local M_SRGB_XYZ = {
    { 0.4123908, 0.3575843, 0.1804808 },
    { 0.2126390, 0.7151687, 0.0721923 },
    { 0.0193308, 0.1191948, 0.9505322 },
}

-- XYZ -> Display-P3
local M_XYZ_P3 = {
    { 2.4934969, -0.9313836, -0.4027108 },
    { -0.8294890, 1.7626641, 0.0236247 },
    { 0.0358458, -0.0761724, 0.9568845 },
}

local function mul(m, v)
    local out = {}
    for i = 1, 3 do
        out[i] = m[i][1] * v[1] + m[i][2] * v[2] + m[i][3] * v[3]
    end
    return out
end

local function srgb_to_linear(c)
    if c <= 0.04045 then
        return c / 12.92
    end
    return ((c + 0.055) / 1.055) ^ 2.4
end

local function linear_to_srgb(c)
    if c <= 0.0031308 then
        return 12.92 * c
    end
    return 1.055 * c ^ (1 / 2.4) - 0.055
end

local function clamp(v)
    if v < 0 then
        return 0
    elseif v > 1 then
        return 1
    end
    return v
end

--- '#rrggbb' -> 'color(display-p3 r g b)'
---@param hex string
---@return string
function M.convert(hex)
    local r = tonumber(hex:sub(2, 3), 16) / 255
    local g = tonumber(hex:sub(4, 5), 16) / 255
    local b = tonumber(hex:sub(6, 7), 16) / 255

    local xyz = mul(M_SRGB_XYZ, { srgb_to_linear(r), srgb_to_linear(g), srgb_to_linear(b) })
    local p3 = mul(M_XYZ_P3, xyz)

    return string.format(
        'color(display-p3 %.4f %.4f %.4f)',
        clamp(linear_to_srgb(p3[1])),
        clamp(linear_to_srgb(p3[2])),
        clamp(linear_to_srgb(p3[3]))
    )
end

local p3 = {}
for key, hex in pairs(srgb) do
    p3[key] = M.convert(hex)
end

return p3
