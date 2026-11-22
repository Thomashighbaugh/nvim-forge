-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.registry — Plug() / Load() and dependency order  │
-- │                                                         │
-- │  requires = hard dependency: if it is disabled, so is   │
-- │             this plug, and so is anything requiring it. │
-- │  deps     = load-order only, no disable cascade.        │
-- │  after    = this plug is disabled if <id> is disabled.  │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')
local CM = require('forge.config')
local Plug = require('forge.plug')

local PM = {
    ---@type PlugOpts[]
    plugs = {},
    ---@type table<string, PlugOpts>
    plugMap = {},
    ---@type table<string, PlugOpts>
    userPlugins = {},
    ---@type string[]|nil
    onlyPlugins = nil,
    ---@type table|nil
    P = nil,
}

--- Accept a bare repo string, a single spec table, or a list of either.
local function asList(value)
    if not value then
        return {}
    end
    if type(value) == 'string' then
        return { value }
    end
    if type(value) == 'table' then
        if value[1] == nil or type(value[1]) == 'table' then
            return value
        end
        return { value }
    end
    return {}
end

local function cascadeDisable(plug, reason)
    plug.disable = true
    plug.reason = plug.reason or reason
    local childReason = string.format('required plug "%s" is disabled', plug.id)
    for _, dep in pairs(plug.requires or {}) do
        cascadeDisable(dep, childReason)
    end
end

local function usePlug(opts)
    local id = opts.id

    opts.requires = asList(opts.requires)
    opts.deps = asList(opts.deps)
    if opts.after then
        opts.after = asList(opts.after)
    end

    -- User overrides are matched by id and by repo name.
    local user = PM.userPlugins[id] or (opts.repoName and PM.userPlugins[opts.repoName])
    if user then
        if opts ~= user then
            local merged = util.merge(util.withoutList(opts), util.withoutList(user))
            merged[1] = opts[1]
            merged.id = id
            merged.repo = opts.repo
            merged.repoName = opts.repoName
            merged._normalized = true
            opts = merged
        end
        PM.userPlugins[id] = nil
        if opts.repoName then
            PM.userPlugins[opts.repoName] = nil
        end
    end

    local only = false
    if PM.onlyPlugins then
        local wanted = vim.tbl_contains(PM.onlyPlugins, id)
            or (opts.repoName and vim.tbl_contains(PM.onlyPlugins, opts.repoName))
        if wanted then
            if opts.disable == nil then
                opts.disable = false
            end
            only = true
        else
            opts.disable = true
            opts.reason = 'filtered by onlyPlugins'
        end
    end

    if opts.after then
        local afters = type(opts.after) == 'string' and { opts.after } or opts.after
        for _, dep in ipairs(afters) do
            local target = PM.plugMap[dep]
            if not target or target.disable then
                opts.disable = true
                opts.reason = string.format('after-plug "%s" is disabled or absent', dep)
                break
            end
        end
    end

    if not opts.disable then
        local requires = {}
        for _, dep in ipairs(opts.requires or {}) do
            local normalized = Plug.normalize(dep)
            if only then
                PM.onlyPlugins[#PM.onlyPlugins + 1] = normalized.id
            end
            local depPlug = usePlug(normalized)
            requires[#requires + 1] = depPlug
            if depPlug.disable then
                opts.disable = true
                opts.reason = string.format('required plug "%s" is disabled', depPlug.id)
            end
        end
        opts.requires = requires

        local deps = {}
        for _, dep in ipairs(opts.deps or {}) do
            local normalized = Plug.normalize(dep)
            if only then
                PM.onlyPlugins[#PM.onlyPlugins + 1] = normalized.id
            end
            deps[#deps + 1] = usePlug(normalized)
        end
        opts.deps = deps
    end

    PM.plugMap[id] = opts
    if opts.repoName then
        PM.plugMap[opts.repoName] = opts
    end
    PM.plugs[#PM.plugs + 1] = opts

    if opts.disable then
        return opts
    end

    if opts.setup then
        local ok, err = pcall(opts.setup)
        if not ok then
            util.notify(string.format('[forge][%s] setup failed: %s', id, err), { level = 'error' })
        end
    end

    -- `eager` = apply the declarative fields now, before plugins load, instead
    -- of at LazyDone. Needed where a static mapping must lose to a plugin's own
    -- mapping, matching pre-framework behaviour.
    if opts.eager then
        local ok, err = pcall(Plug.execute, opts, CM.config)
        if not ok then
            util.notify(string.format('[forge][%s] eager wiring failed: %s', id, err), { level = 'error' })
        end
    end

    if opts.repo and PM.P and PM.P.loadPlug then
        PM.P.loadPlug(opts.repo, opts)
    end

    return opts
end

--- Register a plugin.
---@param repo string|table
---@param opts table|nil
function PM.Plug(repo, opts)
    local normalized = Plug.normalize(repo, opts)
    local ok, err = pcall(usePlug, normalized)
    if not ok then
        util.notify(string.format('[forge] could not register plug "%s": %s', tostring(normalized.id), err), {
            level = 'error',
        })
    end
end

--- Register a builtin plug by manifest path, e.g. Load('ui.snacks').
--- A module may return either one spec or a list of specs.
---@param path string
function PM.Load(path)
    local spec = require('forge.plugins.' .. path)
    if type(spec) == 'table' and type(spec[1]) == 'table' then
        for _, one in ipairs(spec) do
            PM.Plug(one)
        end
    else
        PM.Plug(spec)
    end
end

function PM.getPluginFolderPath(name)
    if PM.P and PM.P.getPluginFolderPath then
        return PM.P.getPluginFolderPath(name)
    end
    return util.dataPath('lazy', name)
end

--- Load the manifest, then any user-only plugs left over.
local function loadPlugs()
    require('forge.plugins')(PM.Plug, PM.Load, CM.config)

    local leftovers = {}
    for id, user in pairs(PM.userPlugins) do
        leftovers[#leftovers + 1] = user
        PM.userPlugins[id] = nil
    end
    for _, user in ipairs(leftovers) do
        PM.Plug(user)
    end
end

---@param opts table { config, plugins, onlyPlugins, ... }
function PM.setup(opts)
    local config = CM.config
    PM.onlyPlugins = opts.onlyPlugins

    for _, spec in ipairs(opts.plugins or {}) do
        local user = Plug.normalize(type(spec) == 'table' and spec or { spec })
        PM.userPlugins[user.id] = user
        if user.repoName then
            PM.userPlugins[user.repoName] = user
        end
    end

    local backend = config.pluginManager.use
    local ok, P = pcall(require, 'forge.pm.' .. backend)
    if not ok then
        error(string.format('[forge] unknown plugin manager backend "%s"', tostring(backend)))
    end
    PM.P = P

    P.setup({
        config = config,
        PM = PM,
        loadPlugs = loadPlugs,
        run = function(isNew)
            require('forge.run').run(PM, isNew)
        end,
    })
end

--- Clear registry state. Used by the tests and by :ForgeReload.
function PM.reset()
    PM.plugs = {}
    PM.plugMap = {}
    PM.userPlugins = {}
    PM.onlyPlugins = nil
    PM.P = nil
end

return PM
