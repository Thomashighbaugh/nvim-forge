-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.config — merge engine                            │
-- │  defaults  <-  user config  <-  per-plug defaultConfig  │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')

local CM = {
    ---@type table
    config = {},
}

---@param conf table|nil user configuration
---@return table CM
function CM.setup(conf)
    conf = conf or {}

    local defaults = require('forge.config.default')(conf)
    local config = util.merge(defaults, conf)

    config._revision = (CM.config._revision or 0) + 1
    config.FORGE_DIR = vim.fn.stdpath('config')
    config.LEADER = config.leaderKey

    CM.config = config
    return CM
end

--- Reset to the freshly computed defaults (used by :ForgeReload).
function CM.reset()
    CM.config = {}
end

return CM
