-- ╭─────────────────────────────────────────────────────────╮
-- │  :checkhealth forge                                      │
-- ╰─────────────────────────────────────────────────────────╯

local M = {}

function M.check()
    vim.health.start('forge')

    local ok_config, CM = pcall(require, 'forge.config')
    if not ok_config then
        vim.health.error('forge.config failed to load: ' .. tostring(CM))
        return
    end

    local config = CM.config
    if not config or not config._revision then
        vim.health.error('forge.setup() has not run')
    else
        vim.health.ok(string.format('setup ran (revision %d)', config._revision))
    end

    vim.health.info('leader: ' .. tostring(config.leaderKey))
    vim.health.info('plugin manager: ' .. tostring(config.pluginManager and config.pluginManager.use))

    local ok_pm, PM = pcall(require, 'forge.registry')
    if not ok_pm then
        vim.health.error('forge.registry failed to load: ' .. tostring(PM))
        return
    end

    local enabled, disabled, uninstalled = 0, 0, {}
    for _, plug in ipairs(PM.plugs) do
        if plug.disable then
            disabled = disabled + 1
            if plug.uninstalled then
                uninstalled[#uninstalled + 1] = plug.id
            end
        else
            enabled = enabled + 1
        end
    end

    vim.health.ok(string.format('%d plugs enabled, %d disabled', enabled, disabled))

    if #uninstalled > 0 then
        vim.health.warn('not installed: ' .. table.concat(uninstalled, ', '), { 'Run :Lazy sync' })
    end

    local lazy_root = config.pluginManager.lazy.root
    if vim.fn.isdirectory(lazy_root) == 1 then
        vim.health.ok('lazy.nvim at ' .. lazy_root)
    else
        vim.health.warn('lazy.nvim missing at ' .. lazy_root)
    end
end

return M
