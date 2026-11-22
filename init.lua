-- ╭─────────────────────────────────────────────────────────╮
-- │  nvim-forge — entry point                               │
-- │                                                         │
-- │  Everything below is configuration, not implementation.  │
-- │  The framework lives in lua/forge/.                     │
-- ╰─────────────────────────────────────────────────────────╯

require('forge').setup({
    config = {
        -- `;` per one.nvim. `,` is freed for the built-in f/t motion.
        leaderKey = ';',
    },

    -- Extra plugs and per-plug overrides, matched by id.
    plugins = {},

    preSetup = function()
        pcall(function()
            vim.lsp.set_log_level('WARN')
        end)

        vim.api.nvim_create_autocmd('User', {
            pattern = 'VeryLazy',
            callback = function()
                require('forge.extras.notifications').setup()
                require('forge.extras.smart-redraw').setup()
                require('forge.extras.error-logging').setup()
            end,
        })
    end,
})
