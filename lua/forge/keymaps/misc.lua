-- ╭──────────────────────────────────────────────────────────╮
-- │  keymaps.misc — debug, git, sort                          │
-- │  Data only. Registered by forge/plugins/keymaps.lua.      │
-- ╰──────────────────────────────────────────────────────────╯

return {
    keymaps = {
        -- DAP
        {
            'n',
            '<leader>DB',
            '<cmd>lua require"dap".set_breakpoint(vim.fn.input("Breakpoint condition: "))<CR>',
            { desc = 'Add Conditional Breakpoint' },
        },
        { 'n', '<leader>Dc', '<cmd>DapContinue<CR>', { desc = 'Dap Continue' } },
        { 'n', '<leader>Dsi', '<cmd>DapStepInto<CR>', { desc = 'Dap Step Into' } },
        { 'n', '<leader>Dso', '<cmd>DapStepOver<CR>', { desc = 'Dap Step Over' } },
        { 'n', '<leader>Dst', '<cmd>DapStepOut<CR>', { desc = 'Dap Step Out' } },
        { 'n', '<leader>Dt', '<cmd>DapTerminate<CR>', { desc = 'Dap Terminate' } },
        { 'n', '<leader>Dl', '<cmd>DapShowLog<CR>', { desc = 'Dap Show Log' } },
        { 'n', '<leader>Dr', '<cmd>DapToggleRepl<CR>', { desc = 'Dap Toggle Repl' } },

        -- diffview
        {
            'n',
            '<leader>dv',
            function()
                local lib = require('diffview.lib')
                local view = lib.get_current_view()
                if view then
                    vim.cmd.DiffviewClose()
                else
                    vim.cmd.DiffviewOpen()
                end
            end,
            { desc = 'Diffview Toggle' },
        },

        -- sort (built-in :sort, aliased as :Sort)
        { 'n', '<leader>so', ':Sort<CR>', { desc = 'Sort lines' } },
        { 'v', '<leader>so', "'<,'>Sort<CR>", { desc = 'Sort selection' } },
        { 'n', '<leader>si', ':Sort i<CR>', { desc = 'Sort lines (ignore case)' } },
        { 'v', '<leader>si', "'<,'>Sort i<CR>", { desc = 'Sort selection (ignore case)' } },
        { 'n', '<leader>su', ':Sort u<CR>', { desc = 'Sort lines (unique)' } },
        { 'v', '<leader>su', "'<,'>Sort u<CR>", { desc = 'Sort selection (unique)' } },
        { 'n', '<leader>sn', ':Sort n<CR>', { desc = 'Sort lines (numeric)' } },
        { 'v', '<leader>sn', "'<,'>Sort n<CR>", { desc = 'Sort selection (numeric)' } },
    },
}
