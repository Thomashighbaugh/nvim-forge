-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.pm.lazy — lazy.nvim adapter                      │
-- │  Field mapping only. Framework-only keys never reach     │
-- │  lazy.nvim's spec table.                                │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')
local CM = require('forge.config')

local P = {
    cmds = { install = ':Lazy install<CR>', status = ':Lazy home<CR>' },
}

--- Translate a forge plug into a lazy.nvim spec.
local function parseOpts(repo, opts)
    local out = { repo }

    local passthrough = {
        'lazy',
        'event',
        'ft',
        'cmd',
        'keys',
        'priority',
        'branch',
        'commit',
        'dev',
        'cond',
        'submodules',
        'dependencies',
        'opts',
        'init',
        'url',
    }
    for _, key in ipairs(passthrough) do
        if opts[key] ~= nil then
            out[key] = opts[key]
        end
    end

    if opts.version or opts.tag then
        out.version = opts.version or opts.tag
    end
    if opts.pin ~= nil or opts.lock ~= nil then
        out.pin = opts.pin ~= nil and opts.pin or opts.lock
    end
    if opts.build or opts.run then
        out.build = opts.build or opts.run
    end
    if opts.name or opts.as then
        out.name = opts.name or opts.as
    end
    if opts.dir or opts.rtp then
        out.dir = opts.dir or opts.rtp
    end

    if opts.disable then
        out.enabled = false
    end

    if type(opts.config) == 'function' then
        -- Contract: config receives the merged framework config.
        out.config = function()
            opts.config(CM.config)
        end
    elseif opts.config ~= nil then
        out.config = opts.config
    end

    local deps = {}
    for _, dep in ipairs(opts.requires or {}) do
        if dep.repo or dep.id then
            deps[#deps + 1] = util.getRepoName(dep.repo or dep.id)
        end
    end
    for _, dep in ipairs(opts.deps or {}) do
        if dep.repo or dep.id then
            deps[#deps + 1] = util.getRepoName(dep.repo or dep.id)
        end
    end
    if #deps > 0 then
        out.dependencies = deps
    end

    return out
end

---@param params table { config, loadPlugs, run, PM }
function P.setup(params)
    local config = params.config
    local lazyOpts = config.pluginManager.lazy

    local isNew = util.ensurePkg({ url = lazyOpts.src, dist = lazyOpts.dist, branch = lazyOpts.srcBranch })
    vim.opt.rtp:prepend(lazyOpts.dist)

    local specs = {}

    P.loadPlug = function(repo, opts)
        if not repo then
            return
        end
        specs[#specs + 1] = parseOpts(repo, opts)
    end

    P.getPluginFolderPath = function(name)
        return vim.fs.joinpath(lazyOpts.root, name)
    end

    params.loadPlugs()

    for _, import in ipairs(lazyOpts.legacyImports or {}) do
        specs[#specs + 1] = { import = import }
    end

    local lazyConfig = {}
    for key, value in pairs(lazyOpts) do
        local frameworkOnly = key == 'root'
            or key == 'src'
            or key == 'srcBranch'
            or key == 'legacyImports'
            or key == 'dist'
        if not frameworkOnly then
            lazyConfig[key] = value
        end
    end

    -- No keybinding here on purpose: `<leader>P` is the existing
    -- "paste before" mapping, and `<leader>l` already opens Lazy.

    vim.api.nvim_create_autocmd('User', {
        pattern = 'LazyDone',
        once = true,
        callback = function()
            params.run(isNew)
        end,
    })

    require('lazy').setup(specs, lazyConfig)

    return isNew
end

-- Exposed for the spec suite: proves forge-only fields are stripped and that
-- lazy-native fields (including `url` for non-GitHub hosts) survive.
P.parseOpts = parseOpts

return P
