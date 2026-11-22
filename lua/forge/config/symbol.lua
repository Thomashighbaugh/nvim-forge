-- ╭──────────────────────────────────────────────────────────╮
-- │  forge.config.symbol — one source of icon truth         │
-- │                                                         │
-- │  This is the DEFAULT glyph source. Anything the config   │
-- │  draws itself (diagnostic signs, git signs, DAP signs)   │
-- │  reads from here, so changing a glyph is one edit.       │
-- │                                                         │
-- │  Icon *providers* keep their own tables by design:       │
-- │  mini.icons / blink.cmp / snacks resolve file and kind   │
-- │  icons internally, and overriding them wholesale means   │
-- │  maintaining several hundred glyphs. `kindSymbolMap` is  │
-- │  available for anything that accepts an explicit map.    │
-- │                                                         │
-- │  Codepoints are written as nr2char(0x…) because LuaJIT   │
-- │  has no \u{} escape.                                    │
-- ╰──────────────────────────────────────────────────────────╯

local nr2char = vim.fn.nr2char

local M = {}

---@type table<string, table>
M.symbolMap = {
    diagnostic = {
        error = nr2char(0xf467) .. ' ',
        warn = nr2char(0xea6c) .. ' ',
        info = nr2char(0xf449) .. ' ',
        hint = nr2char(0xf0336) .. ' ',
    },

    git = {
        add = nr2char(0xf457),
        change = nr2char(0xf459),
        delete = nr2char(0xf458),
        top = nr2char(0xf0aa),
        middle = nr2char(0xf0a9),
        bottom = nr2char(0xf0ab),
    },

    dap = {
        breakpoint = nr2char(0xf461),
        stopped = nr2char(0xf462),
        log = nr2char(0xf45c),
        paused = nr2char(0xf462),
    },
}

--- LSP kind -> nerd-font glyph. Consumed by anything that accepts an explicit
--- kind map; mini.icons and blink keep their own unless pointed here.
M.kindSymbolMap = {
    Text = nr2char(0xf031),
    Method = nr2char(0xf08a),
    Function = nr2char(0xf08a),
    Constructor = nr2char(0xf0ad),
    Field = nr2char(0xf0ae),
    Variable = nr2char(0xf0ae),
    Class = nr2char(0xf0e8),
    Interface = nr2char(0xf0e8),
    Module = nr2char(0xf0c9),
    Property = nr2char(0xf02b),
    Unit = nr2char(0xf0c9),
    Value = nr2char(0xf0ae),
    Enum = nr2char(0xf0e8),
    Keyword = nr2char(0xf084),
    Snippet = nr2char(0xf0c9),
    Color = nr2char(0xf0d9),
    File = nr2char(0xf15b),
    Reference = nr2char(0xf0c1),
    Folder = nr2char(0xf07b),
    EnumMember = nr2char(0xf0ae),
    Constant = nr2char(0xf0ae),
    Struct = nr2char(0xf0e8),
    Event = nr2char(0xf0e7),
    Operator = nr2char(0xf084),
    TypeParameter = nr2char(0xf0e8),
}

return M
