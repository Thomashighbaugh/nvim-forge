-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.pm.local — local-directory backend               │
-- │  Loads already-present plugins from {pluginDir}/<name>. │
-- │  Cannot install. Used to run offline / from a vendored   │
-- │  plugin tree.                                           │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')

local P = {
    cmds = { install = ':echo install is not supported by the local backend<CR>', status = ':Lazy home<CR>' },
}

---@param params table { config, loadPlugs, run, PM }
function P.setup(params)
    local config = params.config
    local pluginDir = config.pluginManager['local'].pluginDir
    P.pluginDir = pluginDir

    P.loadPlug = function(repo, opts)
        if not repo then
            return
        end
        local dir = vim.fs.joinpath(pluginDir, util.getRepoName(repo))
        if util.existDir(dir) then
            vim.opt.rtp:prepend(dir)
        else
            opts.disable = true
            opts.uninstalled = true
            opts.reason = 'not present in local pluginDir'
        end
    end

    P.getPluginFolderPath = function(name)
        return vim.fs.joinpath(pluginDir, name)
    end

    -- `<leader>P` is reserved for "paste before"; see forge.pm.lazy.

    params.loadPlugs()
    params.run(false)

    return false
end

return P
