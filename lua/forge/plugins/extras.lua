-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.plugins.extras — repo-less plugs                 │
-- │                                                         │
-- │  Local customizations with no plugin equivalent. They   │
-- │  have no repo, so the plugin manager never installs or   │
-- │  updates them; `setup` runs at registration time.        │
-- ╰─────────────────────────────────────────────────────────╯

return {
    {
        id = 'extras.autocmds',
        desc = 'Cross-cutting autocmd groups',
        setup = function()
            require('forge.autocmds')
        end,
    },
    {
        id = 'extras.window',
        desc = 'Split maximize/equalize + buffer swap across windows',
        setup = function()
            require('forge.extras.window').setup()
        end,
    },
    {
        id = 'extras.toggler',
        desc = 'Toggle boolean words (true/false, on/off, ...)',
        setup = function()
            require('forge.extras.toggler').setup()
        end,
    },
    {
        id = 'extras.todo-marker',
        desc = 'Cycle TODO/FIXME/HACK markers, toggle checkboxes',
        setup = function()
            require('forge.extras.todo-marker').setup()
        end,
    },
    {
        id = 'extras.substitute',
        desc = 'Cmdline substitute helper',
        setup = function()
            require('forge.extras.substitute').setup()
        end,
    },
    {
        id = 'extras.usercommands',
        desc = 'OpenGithubRepo, ClearReg, Sort',
        setup = function()
            require('forge.extras.usercommands')
        end,
    },
}
