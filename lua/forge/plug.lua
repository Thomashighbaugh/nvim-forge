-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.plug — the plugin option contract                │
-- │                                                         │
-- │  A plugin is a table whose first element is either       │
-- │  'owner/repo' (installable) or 'group.name' (repo-less). │
-- │                                                         │
-- │  Options are data: defaultConfig, keymaps, commands,     │
-- │  autocmds, highlights, signs, symbols. Behaviour lives   │
-- │  in config(config) / setup().                            │
-- ╰─────────────────────────────────────────────────────────╯

local util = require('forge.util')

local M = {}

local set_hl = vim.api.nvim_set_hl
local sign_define = vim.fn.sign_define
local create_cmd = vim.api.nvim_create_user_command
local create_au = vim.api.nvim_create_autocmd

local MODES = {
    n = true,
    v = true,
    x = true,
    s = true,
    o = true,
    i = true,
    c = true,
    t = true,
    l = true,
    [''] = true,
    ['!'] = true,
}

local anonymous = 0

---@class PlugOpts
---@field id string
---@field repo string|nil
---@field repoName string|nil
---@field disable boolean
---@field defaultConfig table|function|nil

--- Accept both Plug('owner/repo', opts) and Plug({ 'owner/repo', ... }).
---@return PlugOpts
function M.normalize(repo, opts)
    if not opts then
        local t = type(repo)
        if t == 'string' then
            opts = { id = repo, repo = repo }
        elseif t == 'table' then
            opts = repo
            if opts._normalized then
                return opts
            end
            repo = table.remove(opts, 1)
            opts.id = opts.id or repo
            opts.repo = (type(repo) == 'string' and repo:match('/')) and repo or nil
        else
            error(string.format('[forge] invalid plug spec type: %s', t))
        end
    else
        if opts._normalized then
            return opts
        end
        opts.id = opts.id or (type(repo) == 'string' and repo or nil)
        opts.repo = (type(repo) == 'string' and repo:match('/')) and repo or nil
    end

    if not opts.id then
        anonymous = anonymous + 1
        opts.id = string.format('anonymous#%d', anonymous)
    end
    if opts.repo then
        opts.repoName = opts.repo:match('^[^/]+/([^/]+)$')
    end
    if opts.disable == nil then
        opts.disable = false
    end
    opts._normalized = true
    return opts
end

local function parseKeymap(entry)
    local first = entry[1]
    local mode, lhs, rhs, kmopts

    if type(first) == 'table' or (type(first) == 'string' and MODES[first]) then
        mode, lhs, rhs, kmopts = first, entry[2], entry[3], entry[4]
    else
        mode, lhs, rhs, kmopts = 'n', first, entry[2], entry[3]
    end

    return mode, lhs, rhs, kmopts or {}
end
M.parseKeymap = parseKeymap

local executors = {
    {
        name = 'highlights',
        run = function(props, name)
            if props == false then
                set_hl(0, name, {})
            else
                set_hl(0, name, props)
            end
        end,
    },
    {
        name = 'signs',
        run = function(props, name)
            if props == false then
                return
            end
            sign_define(name, props)
        end,
    },
    {
        name = 'keymaps',
        run = function(entry)
            local mode, lhs, rhs, kmopts = parseKeymap(entry)
            if lhs then
                vim.keymap.set(mode, lhs, rhs, kmopts)
            end
        end,
    },
    {
        name = 'commands',
        run = function(props, name)
            if props == false then
                return
            end
            if type(props) == 'table' then
                create_cmd(name, props[1], props[2] or {})
            else
                create_cmd(name, props, {})
            end
        end,
    },
    {
        name = 'autocmds',
        run = function(props, events)
            if props == false then
                return
            end
            if vim.islist(props) then
                for _, one in ipairs(props) do
                    create_au(events, one)
                end
            else
                create_au(events, props)
            end
        end,
    },
}
M.executors = executors

--- Merge a plug's defaultConfig into the framework config.
--- defaultConfig = { 'key' | { 'nested', 'key' }, <value> }
function M.mergeDefaultConfig(plug, config)
    local dc = plug.defaultConfig
    if type(dc) == 'function' then
        dc = dc(config)
    end
    if type(dc) ~= 'table' then
        return
    end

    local key, value = dc[1], dc[2]
    if not key or type(value) ~= 'table' then
        return
    end

    local path = type(key) == 'table' and key or { key }
    local node = config
    for i = 1, #path - 1 do
        local k = path[i]
        if type(node[k]) ~= 'table' then
            node[k] = {}
        end
        node = node[k]
    end

    local last = path[#path]
    node[last] = util.merge(value, node[last] or {})
end

--- Materialize the declarative parts of a plug. Call after config is merged.
function M.execute(plug, config)
    for _, ex in ipairs(executors) do
        local list = plug[ex.name]
        if list then
            if type(list) == 'function' then
                list = list(config)
            end
            for key, value in pairs(list) do
                local ok, err = pcall(ex.run, value, key)
                if not ok then
                    util.notify(string.format('[forge][%s][%s] %s', plug.id, ex.name, err), { level = 'error' })
                end
            end
        end
    end
end

return M
