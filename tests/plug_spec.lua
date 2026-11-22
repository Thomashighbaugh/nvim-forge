local Plug = require('forge.plug')

return {
    normalize_repo_spec = function()
        local plug = Plug.normalize({ 'folke/snacks.nvim', desc = 'picker' })
        expect_eq(plug.repo, 'folke/snacks.nvim', 'repo')
        expect_eq(plug.repoName, 'snacks.nvim', 'repoName')
        expect_eq(plug.id, 'folke/snacks.nvim', 'id defaults to the repo')
        expect_eq(plug.disable, false, 'disable defaults to false')
    end,

    normalize_repoless_spec = function()
        local plug = Plug.normalize({ 'extras.window', setup = function() end })
        expect_eq(plug.repo, nil, 'repo-less plug has no repo')
        expect_eq(plug.id, 'extras.window', 'id is the label')
        expect_eq(plug.repoName, nil, 'no repoName without a repo')
    end,

    normalize_is_idempotent = function()
        local once = Plug.normalize({ 'acme/thing' })
        local twice = Plug.normalize(once)
        expect_true(once == twice, 'normalizing twice returns the same table')
    end,

    keymap_form_explicit = function()
        local mode, lhs, rhs, opts = Plug.parseKeymap({ 'n', '<leader>w', ':w<CR>', { silent = true } })
        expect_eq(mode, 'n', 'mode')
        expect_eq(lhs, '<leader>w', 'lhs')
        expect_eq(rhs, ':w<CR>', 'rhs')
        expect_eq(opts.silent, true, 'opts')
    end,

    keymap_form_implicit = function()
        local mode, lhs, rhs = Plug.parseKeymap({ '<leader>x', ':x<CR>', { desc = 'x' } })
        expect_eq(mode, 'n', 'implicit mode is n')
        expect_eq(lhs, '<leader>x', 'lhs')
        expect_eq(rhs, ':x<CR>', 'rhs')
    end,

    keymap_form_multi_mode = function()
        local mode, lhs = Plug.parseKeymap({ { 'n', 'v' }, '<leader>y', ':y<CR>' })
        expect_eq(mode, { 'n', 'v' }, 'mode list')
        expect_eq(lhs, '<leader>y', 'lhs')
    end,

    merge_default_config_nested = function()
        local config = { acme = { cfg = { size = 3 } } }
        local plug = Plug.normalize({
            'acme/cfg',
            defaultConfig = { { 'acme', 'cfg' }, { size = 10, nested = { a = 1 } } },
        })
        Plug.mergeDefaultConfig(plug, config)
        expect_eq(config.acme.cfg.size, 3, 'user value wins over default')
        expect_eq(config.acme.cfg.nested.a, 1, 'default key is added')
    end,

    merge_default_config_ignores_malformed = function()
        local config = {}
        Plug.mergeDefaultConfig(Plug.normalize({ 'acme/bad', defaultConfig = { 'lonely' } }), config)
        expect_eq(config, {}, 'malformed defaultConfig is ignored, not fatal')
    end,
}
