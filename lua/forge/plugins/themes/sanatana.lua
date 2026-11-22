-- ╭──────────────────────────────────────────────────────────╮
-- │  themes.sanatana — the primary palette                  │
-- │                                                         │
-- │  Sanatana Linux base16 (external/base16_monokai_pro/     │
-- │  base16-sanatana-linux.yml). monokai-pro stays the base  │
-- │  engine for full coverage; this overlays the semantic    │
-- │  groups so the UI is driven by the sanatana palette.     │
-- │                                                         │
-- │  Highlights are applied at LazyDone, i.e. after the      │
-- │  colorscheme has loaded, and re-applied on ColorScheme.  │
-- │  Neovim highlights are sRGB, so this always reads the    │
-- │  srgb palette even when config.colors.space is p3.       │
-- ╰──────────────────────────────────────────────────────────╯

local function build()
    local c = require('forge.colors.srgb')

    return {
        -- base
        Normal = { fg = c.base05, bg = c.base00 },
        NormalFloat = { fg = c.base05, bg = c.base01 },
        FloatBorder = { fg = c.base02, bg = c.base01 },
        Cursor = { fg = c.base00, bg = c.base05 },
        CursorLine = { bg = c.base01 },
        CursorLineNr = { fg = c.base0A, bold = true },
        ColorColumn = { bg = c.base01 },
        LineNr = { fg = c.base03 },
        SignColumn = { bg = c.base00 },
        Folded = { fg = c.base04, bg = c.base01 },
        VertSplit = { fg = c.base02 },
        WinSeparator = { fg = c.base02 },
        StatusLine = { fg = c.base05, bg = c.base01 },
        StatusLineNC = { fg = c.base04, bg = c.base01 },
        TabLine = { fg = c.base04, bg = c.base01 },
        TabLineSel = { fg = c.base05, bg = c.base02 },
        TabLineFill = { bg = c.base01 },
        Pmenu = { fg = c.base05, bg = c.base01 },
        PmenuSel = { fg = c.base00, bg = c.base0D },
        PmenuSbar = { bg = c.base01 },
        PmenuThumb = { bg = c.base02 },
        Visual = { bg = c.base02 },
        VisualNOS = { bg = c.base02 },
        Search = { fg = c.base00, bg = c.base0A },
        IncSearch = { fg = c.base00, bg = c.base09 },
        CurSearch = { fg = c.base00, bg = c.base09 },
        MatchParen = { fg = c.base0A, bold = true },
        Directory = { fg = c.base0D },
        Title = { fg = c.base0D, bold = true },
        NonText = { fg = c.base03 },
        SpecialKey = { fg = c.base03 },
        Whitespace = { fg = c.base02 },

        -- syntax
        Comment = { fg = c.base03, italic = true },
        Constant = { fg = c.base09 },
        String = { fg = c.base0B },
        Character = { fg = c.base0B },
        Number = { fg = c.base09 },
        Boolean = { fg = c.base09 },
        Float = { fg = c.base09 },
        Identifier = { fg = c.base08 },
        Function = { fg = c.base0D },
        Statement = { fg = c.base0E },
        Conditional = { fg = c.base0E },
        Repeat = { fg = c.base0E },
        Label = { fg = c.base0E },
        Keyword = { fg = c.base0E },
        Exception = { fg = c.base0E },
        Operator = { fg = c.base0C },
        Type = { fg = c.base0A },
        StorageClass = { fg = c.base0A },
        Structure = { fg = c.base0A },
        Typedef = { fg = c.base0A },
        PreProc = { fg = c.base0E },
        Include = { fg = c.base0C },
        Define = { fg = c.base0E },
        Macro = { fg = c.base08 },
        Special = { fg = c.base0C },
        SpecialChar = { fg = c.base09 },
        Debug = { fg = c.base08 },
        Delimiter = { fg = c.base04 },
        Error = { fg = c.base08 },
        ErrorMsg = { fg = c.base08 },
        WarningMsg = { fg = c.base0A },
        Todo = { fg = c.base0A, bold = true },
        Underlined = { underline = true },

        -- diagnostics
        DiagnosticError = { fg = c.base08 },
        DiagnosticWarn = { fg = c.base0A },
        DiagnosticInfo = { fg = c.base0D },
        DiagnosticHint = { fg = c.base0C },
        DiagnosticOk = { fg = c.base0B },
        DiagnosticVirtualTextError = { fg = c.base08, bg = c.base01 },
        DiagnosticVirtualTextWarn = { fg = c.base0A, bg = c.base01 },
        DiagnosticVirtualTextInfo = { fg = c.base0D, bg = c.base01 },
        DiagnosticVirtualTextHint = { fg = c.base0C, bg = c.base01 },
        DiagnosticUnderlineError = { undercurl = true, sp = c.base08 },
        DiagnosticUnderlineWarn = { undercurl = true, sp = c.base0A },
        DiagnosticUnderlineInfo = { undercurl = true, sp = c.base0D },
        DiagnosticUnderlineHint = { undercurl = true, sp = c.base0C },

        -- diff / git
        DiffAdd = { fg = c.base0B },
        DiffChange = { fg = c.base0A },
        DiffDelete = { fg = c.base08 },
        DiffText = { fg = c.base0C },
        Added = { fg = c.base0B },
        Changed = { fg = c.base0A },
        Removed = { fg = c.base08 },
        GitSignsAdd = { fg = c.base0B },
        GitSignsChange = { fg = c.base0A },
        GitSignsDelete = { fg = c.base08 },
    }
end

local M = {
    id = 'themes.sanatana',
    desc = 'Sanatana Linux base16 palette over monokai-pro',

    highlights = function(config)
        _ = config
        return build()
    end,

    -- Re-apply if another colorscheme is loaded later.
    autocmds = {
        ColorScheme = {
            pattern = '*',
            callback = function()
                local groups = build()
                for name, spec in pairs(groups) do
                    vim.api.nvim_set_hl(0, name, spec)
                end
            end,
        },
    },
}

return M
