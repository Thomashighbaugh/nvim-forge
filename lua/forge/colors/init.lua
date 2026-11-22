-- ╭──────────────────────────────────────────────────────────╮
-- │  forge.colors — palette loader                           │
-- │                                                          │
-- │  base16 keys (base00..base0F) plus semantic aliases.     │
-- │  Picked by config.colors.space: 'srgb' (default) or      │
-- │  'display-p3'. Unknown spaces fall back to srgb.         │
-- ╰──────────────────────────────────────────────────────────╯

local M = {}

local ALIASES = {
    white = 'base05',
    black = 'base00',
    cursorLine = 'base01',
    gray = 'base03',
    darkGray = 'base0F',
    red = 'base08',
    orange = 'base09',
    yellow = 'base0A',
    green = 'base0B',
    cyan = 'base0C',
    blue = 'base0D',
    magenta = 'base0E',
}

---@param space string|nil 'srgb' | 'display-p3'
---@return table
function M.load(space)
    space = type(space) == 'string' and space or 'srgb'

    local ok, palette = pcall(require, 'forge.colors.' .. space)
    if not ok then
        space = 'srgb'
        palette = require('forge.colors.srgb')
    end

    local colors = { space = space }
    for key, value in pairs(palette) do
        colors[key] = value
    end
    for alias, base in pairs(ALIASES) do
        colors[alias] = palette[base]
    end

    return colors
end

return M
