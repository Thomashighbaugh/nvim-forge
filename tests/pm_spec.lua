local P = require('forge.pm.lazy')

return {
    url_survives_for_non_github_hosts = function()
        local spec = P.parseOpts('ravnheim/project_notes', {
            url = 'https://codeberg.org/ravnheim/project_notes',
            id = 'ravnheim/project_notes',
        })
        expect_eq(spec[1], 'ravnheim/project_notes', 'repo stays the spec id')
        expect_eq(spec.url, 'https://codeberg.org/ravnheim/project_notes', 'url is passed to lazy')
    end,

    forge_only_fields_are_stripped = function()
        local spec = P.parseOpts('acme/thing', {
            id = 'acme/thing',
            repoName = 'thing',
            _normalized = true,
            defaultConfig = { 'thing', {} },
            keymaps = { { 'n', '<leader>x', ':x<CR>' } },
            commands = { Thing = ':echo 1' },
            autocmds = { User = { callback = function() end } },
            highlights = { Thing = { fg = '#fff' } },
            signs = { Thing = { text = 'x' } },
            requires = {},
            deps = {},
            after = {},
            desc = 'a plug',
            disable = false,
            eager = true,
        })
        for _, key in ipairs({
            'id',
            'repoName',
            '_normalized',
            'defaultConfig',
            'keymaps',
            'commands',
            'autocmds',
            'highlights',
            'signs',
            'requires',
            'deps',
            'after',
            'desc',
            'eager',
        }) do
            expect_eq(spec[key], nil, key .. ' must not reach lazy')
        end
        expect_eq(spec.enabled, nil, 'enabled is only set when disabled')
    end,

    disable_becomes_enabled_false = function()
        local spec = P.parseOpts('acme/thing', { id = 'acme/thing', disable = true })
        expect_eq(spec.enabled, false, 'disable maps to enabled = false')
    end,

    setup_is_not_forwarded_to_lazy = function()
        -- The registry calls setup() itself, before the plugin loads. Mapping it
        -- to lazy's `init` as well would run it twice.
        local spec = P.parseOpts('acme/thing', {
            id = 'acme/thing',
            setup = function() end,
            tag = 'v1.2.3',
            run = 'make',
        })
        expect_eq(spec.init, nil, 'setup must not become init')
        expect_eq(spec.version, 'v1.2.3', 'tag -> version')
        expect_eq(spec.build, 'make', 'run -> build')
    end,

    requires_become_dependencies = function()
        -- The registry normalizes requires/deps before the adapter sees them.
        local spec = P.parseOpts('acme/thing', {
            id = 'acme/thing',
            requires = { { id = 'owner/dep-a', repo = 'owner/dep-a' } },
            deps = { { id = 'owner/dep-b', repo = 'owner/dep-b' } },
        })
        expect_eq(spec.dependencies, { 'dep-a', 'dep-b' }, 'requires + deps -> dependencies')
    end,

    config_wrapper_passes_merged_config = function()
        local CM = require('forge.config')
        CM.setup({ leaderKey = ';' })
        local seen
        local spec = P.parseOpts('acme/thing', {
            id = 'acme/thing',
            config = function(config, opts)
                seen = { config = config, opts = opts }
            end,
        })
        spec.config()
        expect_true(seen ~= nil, 'config wrapper runs')
        expect_eq(seen.config.leaderKey, ';', 'first arg is the merged config')
    end,
}
