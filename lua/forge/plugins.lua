-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.plugins — the manifest                           │
-- │                                                         │
-- │  Order is load order. Keep the noted constraints:       │
-- │   • theme and snacks first (priority 1000)              │
-- │   • blink before lsp-config (client capabilities)       │
-- │   • trouble after lsp + treesitter                      │
-- │   • mini-suite after VeryLazy plugins it decorates      │
-- │                                                         │
-- │  Each Load is one module in lua/forge/plugins/.         │
-- │  A module returns one spec table. Disable or override a │
-- │  plug from init.lua:                                    │
-- │    plugins = { { 'numToStr/Comment.nvim', disable = true } } │
-- ╰─────────────────────────────────────────────────────────╯

---@param Plug fun(repo: string|table, opts: table|nil)
---@param Load fun(path: string)
---@param config table
return function(Plug, Load, config) -- luacheck: ignore
    _ = Plug
    _ = config

    ------ Local customizations (no repo) ------
    Load('extras')
    Load('keymaps')

    ------ Theme & core UI ------
    Load('themes.monokai-pro') -- base engine, full coverage
    Load('themes.sanatana') -- primary palette overlay (applied at LazyDone)
    Load('ui.web-devicons')
    Load('ui.mini-icons')
    Load('ui.snacks') -- priority 1000; provides picker/explorer/notifier
    Load('ui.which-key')
    Load('ui.noice')
    Load('ui.cmdline')
    Load('ui.dressing')
    Load('ui.bufferline')
    Load('ui.treesitter')
    Load('ui.rainbow-delimiters')
    Load('ui.symbols')
    Load('ui.colorizer')
    Load('ui.color-picker')
    Load('ui.ccc')
    Load('ui.nerdy')
    Load('ui.neovim-tips')
    Load('ui.flash')

    ------ LSP / completion / diagnostics ------
    Load('lsp.blink') -- before lsp-config: contributes capabilities
    Load('lsp.lazydev')
    Load('lsp.schemastore')
    Load('lsp.mason')
    Load('lsp.lsp-config')
    Load('lsp.glance')
    Load('lsp.nvim-navic')
    Load('lsp.outline')
    Load('lsp.trouble') -- after lsp + treesitter
    Load('lsp.jdtls')

    ------ Text editing ------
    Load('text.comments')
    Load('text.conform')
    Load('text.mini-suite')
    Load('text.mini-ai')
    Load('text.mini-align')
    Load('text.scissors')
    Load('text.yamlmatter')
    Load('text.fastaction')
    Load('text.yanky')

    ------ Git ------
    Load('git.git')

    ------ AI ------
    Load('ai.ollama')
    Load('ai.codecompanion')
    Load('ai.llama-copilot')

    ------ Notes & markdown ------
    Load('notes.project-notes')
    Load('markdown.table-mode')
    Load('markdown.render-markdown')

    ------ Misc ------
    Load('misc.kitty')
    Load('misc.codesnap')

    ------ Debug ------
    Load('debug.dap')
    Load('debug.dap-ui')
end
