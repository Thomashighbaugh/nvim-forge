return {
    'uga-rosa/ccc.nvim',
    keys = {
        { '<leader>Cp', '<cmd>CccPick<cr>', desc = 'Color Picker' },
        { '<leader>Cc', '<cmd>CccConvert<cr>', desc = 'Color Convert' },
    },
    opts = {
        highlighter = {
            auto_enable = true,
            lsp = true,
        },
    },
}
