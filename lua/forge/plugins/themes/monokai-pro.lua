return {
    'loctvl842/monokai-pro.nvim',
    lazy = false,
    priority = 1000,
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
        transparent_background = true,
        devicons = true,
        filter = 'spectrum',
        inc_search = 'underline', -- underline | background
        background_clear = {
            'nvim-tree',
            'bufferline',
            'telescope',
        },
        plugins = {
            bufferline = {
                underline_selected = true,
                underline_visible = false,
                underline_fill = false,
                bold = true,
            },
            indent_blankline = {
                context_highlight = 'default', -- default | pro
                context_start_underline = true,
            },
        },
    },
    config = function(_, opts)
        local monokai = require('monokai-pro')
        monokai.setup(opts)
        monokai.load()
    end,
}
