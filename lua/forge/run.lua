-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.run — post-load wiring                           │
-- │  Merge each plug's defaultConfig, then materialize its  │
-- │  keymaps / commands / autocmds / highlights / signs.    │
-- ╰─────────────────────────────────────────────────────────╯

local CM = require('forge.config')
local Plug = require('forge.plug')
local util = require('forge.util')

local M = {}

local wired = false

---@param PM table
---@param isNew boolean
function M.run(PM, isNew)
    if wired then
        return
    end
    wired = true

    local config = CM.config

    for _, plug in ipairs(PM.plugs) do
        if plug.disable then
            if plug.uninstalled then
                util.notify(
                    string.format('[forge] "%s" is not installed. Run :Lazy install', plug.id),
                    { level = 'warn', defer = true }
                )
            end
        else
            local ok, err = pcall(Plug.mergeDefaultConfig, plug, config)
            if not ok then
                util.notify(string.format('[forge][%s] defaultConfig merge failed: %s', plug.id, err), {
                    level = 'error',
                })
            end
        end
    end

    for _, plug in ipairs(PM.plugs) do
        if not plug.disable and not plug.eager then
            local ok, err = pcall(Plug.execute, plug, config)
            if not ok then
                util.notify(string.format('[forge][%s] wiring failed: %s', plug.id, err), { level = 'error' })
            end
        end
    end

    CM.config = config
    M.wired = true

    -- Third-party defaults have no desc, so which-key cannot show them.
    -- which-key loads on VeryLazy, which may or may not have happened yet.
    local describe = require('forge.keymaps.describe')
    if not describe.apply() then
        vim.api.nvim_create_autocmd('User', {
            pattern = 'VeryLazy',
            once = true,
            callback = function()
                describe.apply()
            end,
        })
    end

    if isNew then
        util.notify('[forge] plugin manager installed. Run :Lazy sync', { defer = true })
    end
end

function M.reset()
    wired = false
end

return M
