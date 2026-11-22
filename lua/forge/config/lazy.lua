-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.config.lazy — plugin-manager settings            │
-- │  `legacyImports` is a migration bridge: batch (b) drops  │
-- │  it once lua/forge/plugins.lua drives every plugin.      │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')

return {
    -- lazy.nvim itself lives one level below the plugin root.
    dist = util.dataPath('lazy', 'lazy.nvim'),
    root = util.dataPath('lazy'),
    src = 'https://github.com/folke/lazy.nvim.git',
    srcBranch = 'stable',

    -- A plugin is eager unless it declares event / cmd / ft / keys.
    defaults = { lazy = false, version = false },

    install = { colorscheme = { 'monokai-pro', 'default' } },

    checker = { enabled = true, notify = false },
    change_detection = { notify = false },
    concurrency = 8,
    git = { timeout = 600, filter = false },
    ui = { border = 'single', icons = { lazy = '💤' } },
    performance = { cache = { enabled = true } },

    legacyImports = nil,
}
