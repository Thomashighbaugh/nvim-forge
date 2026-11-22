local lsp = require('forge.plugins.lsp.servers.helpers')

vim.lsp.config.tailwindcss = {
    capabilities = lsp.capabilities,
    handlers = lsp.handlers,
    filetypes = {
        'html',
        'css',
        'scss',
        'javascript',
        'javascriptreact',
        'typescript',
        'typescriptreact',
        'svelte',
        'vue',
        'rust',
        'go',
        'tmpl',
        'gotmpl',
    },
    root_dir = function(fname)
        local util = require('lspconfig.util')
        return util.root_pattern('tailwind.config.*', 'postcss.config.*', 'package.json', '.git')(fname)
    end,
    init_options = {
        userLanguages = {
            rust = 'html',
            go = 'html',
            tmpl = 'html',
            ['gotmpl.html'] = 'html',
        },
    },
    settings = {
        tailwindCSS = {
            experimental = {
                classRegex = {
                    { 'clsx\\(([^)]*)\\)', '(?: clsx\\(|")([^"]|[^)(]+)(?:",\\s"|\\))' },
                },
            },
        },
    },
}
