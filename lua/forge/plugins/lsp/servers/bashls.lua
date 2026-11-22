local lsp = require('forge.plugins.lsp.servers.helpers')

vim.lsp.config.bashls = {
    capabilities = lsp.capabilities,
    handlers = lsp.handlers,
    filetypes = { 'sh', 'zsh' },
}
