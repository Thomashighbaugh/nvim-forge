-- ╭──────────────────────────────────────────────────────────╮
-- │  keymaps.describe — labels for keys we do not own        │
-- │                                                          │
-- │  Plugin defaults arrive without a description, so which- │
-- │  key cannot display them and the generated cheatsheet    │
-- │  shows a blank label. One table here feeds both:         │
-- │    • which-key, via which-key.add()                      │
-- │    • .documentation/keybindings.md, via desc()           │
-- ╰──────────────────────────────────────────────────────────╯

local M = {}

-- Only keys the user actually presses. <Plug>(...) targets are internal and
-- are filtered out of the cheatsheet entirely.
M.maps = {
    n = {
        ['%'] = 'Jump to matching bracket',
        ['g%'] = 'Jump to matching bracket (backward)',
        ['[%'] = 'Jump to previous unmatched bracket',
        [']%'] = 'Jump to next unmatched bracket',
    },
    o = {
        ['%'] = 'Jump to matching bracket',
        ['g%'] = 'Jump to matching bracket (backward)',
        ['[%'] = 'Jump to previous unmatched bracket',
        [']%'] = 'Jump to next unmatched bracket',
    },
    x = {
        ['%'] = 'Jump to matching bracket',
        ['g%'] = 'Jump to matching bracket (backward)',
        ['[%'] = 'Jump to previous unmatched bracket',
        [']%'] = 'Jump to next unmatched bracket',
        ['a%'] = 'Select matching bracket (textobject)',
    },
}
M.maps.v = M.maps.x

---@param mode string
---@param lhs string
---@return string|nil
function M.desc(mode, lhs)
    local by_mode = M.maps[mode]
    return by_mode and by_mode[lhs] or nil
end

local applied = false

--- Register the descriptions with which-key. Safe to call more than once.
---@return boolean whether which-key was available
function M.apply()
    if applied then
        return true
    end

    local ok, wk = pcall(require, 'which-key')
    if not ok then
        return false
    end

    local spec = {}
    for mode, entries in pairs(M.maps) do
        for lhs, desc in pairs(entries) do
            spec[#spec + 1] = { lhs, desc = desc, mode = mode }
        end
    end

    local added = pcall(wk.add, spec)
    applied = added
    return added
end

return M
