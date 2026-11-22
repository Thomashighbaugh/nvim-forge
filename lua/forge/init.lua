-- ╭─────────────────────────────────────────────────────────╮
-- │  forge — the framework                                  │
-- │                                                         │
-- │  init.lua calls setup{ config, plugins, onlyPlugins,    │
-- │  configFn, preSetup, postSetup } and nothing else.      │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')
local Config = require('forge.config')
local PM = require('forge.registry')

local Forge = {
    CM = Config,
    PM = PM,
    util = util,
    config = Config.config,
}

local function preset()
    if vim.loader then
        vim.loader.enable()
    end
    if not table.unpack then
        table.unpack = unpack
    end
    -- Avoid an unstyled flash before the real theme loads.
    pcall(vim.cmd, 'colorscheme default')
end

---@param opts table|nil
---@param opts.config table|nil       user config, deep-merged over defaults
---@param opts.plugins table|nil      extra plugs / overrides, matched by id
---@param opts.onlyPlugins string[]|nil  debug: disable everything not listed
---@param opts.configFn fun(config):table|nil  computed config (needs require)
---@param opts.preSetup fun()|nil    runs before the plugin manager
---@param opts.postSetup fun()|nil   runs after the plugin manager
function Forge.setup(opts)
    opts = opts or {}

    preset()

    Config.setup(opts.config or {})
    local config = Config.config

    vim.g.mapleader = config.leaderKey
    vim.g.maplocalleader = config.leaderKey

    if config.global then
        _G[config.global] = Forge
    end
    Forge.config = config
    Forge.leader = config.leaderKey

    if opts.configFn then
        local ok, extra = pcall(opts.configFn, config)
        if ok and type(extra) == 'table' then
            Config.config = util.merge(config, extra)
            Forge.config = Config.config
        elseif not ok then
            util.notify('[forge] configFn failed: ' .. tostring(extra), { level = 'error' })
        end
    end

    if opts.preSetup then
        opts.preSetup()
    end

    require('forge.options')
    require('forge.introspect').register()

    PM.setup(opts)

    if opts.postSetup then
        opts.postSetup()
    end

    return Forge
end

function Forge.showConfig(path)
    require('forge.introspect').showConfig(path)
end

function Forge.showPlugins()
    require('forge.introspect').showPlugins()
end

return Forge
