-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.config.default — framework defaults               │
-- │  Never edit this to change behaviour. Override it from   │
-- │  init.lua via require('forge').setup { config = {...} }. │
-- ╰─────────────────────────────────────────────────────────╯

---@param conf table|nil user config, read before defaults are built
return function(conf)
    local util = require('forge.util')
    local symbol = require('forge.config.symbol')
    local Colors = require('forge.colors')

    return {
        -- `;` keeps `,` free for the built-in f/t repeat motion.
        leaderKey = ';',

        -- Sanatana Linux base16 palette. `space` selects srgb or display-p3.
        colors = Colors.load(conf and conf.colors and conf.colors.space),

        symbolMap = symbol.symbolMap,
        kindSymbolMap = symbol.kindSymbolMap,

        theme = { use = 'sanatana', base = 'monokai-pro' },

        -- Global handle: `:lua Forge.CM.config` from anywhere.
        global = 'Forge',

        pluginManager = {
            use = 'lazy', -- 'lazy' | 'local'
            lazy = require('forge.config.lazy'),
            ['local'] = {
                pluginDir = util.dataPath('forge', 'plugins'),
            },
        },

        ignore = {
            fileSearch = {
                directories = { 'node_modules', '.git' },
                files = {},
            },
            fileTypesForSomePlugs = {
                'TelescopePrompt',
                'TelescopeResults',
                'lazy',
                'mason',
                'notify',
                'noice',
                'alpha',
                'qf',
                'gitcommit',
            },
        },
    }
end
