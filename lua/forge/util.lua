-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.util — shared helpers                            │
-- │  merge semantics: maps merge deeply, lists replace      │
-- ╰─────────────────────────────────────────────────────────╯

local M = {}

local uv = vim.uv or vim.loop

---@param msg string
---@param opts string|table|nil
function M.notify(msg, opts)
    if not opts then
        vim.notify(msg, vim.log.levels.INFO)
    elseif type(opts) == 'string' then
        vim.notify(msg, opts)
    elseif opts.defer then
        vim.schedule(function()
            vim.notify(msg, opts.level or vim.log.levels.INFO)
        end)
    else
        vim.notify(msg, opts.level or vim.log.levels.INFO)
    end
end

function M.pathJoin(...)
    return vim.fs.joinpath(...)
end

function M.dataPath(...)
    return vim.fs.joinpath(vim.fn.stdpath('data'), ...)
end

function M.cachePath(...)
    return vim.fs.joinpath(vim.fn.stdpath('cache'), ...)
end

function M.configPath(...)
    return vim.fs.joinpath(vim.fn.stdpath('config'), ...)
end

function M.statePath(...)
    return vim.fs.joinpath(vim.fn.stdpath('state'), ...)
end

function M.existDir(path)
    return uv.fs_stat(path) ~= nil and vim.fn.isdirectory(path) == 1
end

function M.existFile(path)
    return uv.fs_stat(path) ~= nil
end

--- Last path segment of a repo spec, without a trailing .git
---@param repo string
---@return string
function M.getRepoName(repo)
    local name = repo:match('([^/]+)$') or repo
    if vim.endswith(name, '.git') then
        name = name:sub(1, -5)
    end
    return name
end

local function islist(t)
    -- An empty table is not a list: merging {} must not erase the base.
    return type(t) == 'table' and next(t) ~= nil and vim.islist(t)
end

--- Deep merge. Maps merge recursively, lists and scalars replace.
---@param base table
---@param extra table|nil
---@return table
function M.merge(base, extra)
    if type(base) ~= 'table' or type(extra) ~= 'table' then
        if extra == nil then
            return base
        end
        return extra
    end
    if islist(base) or islist(extra) then
        return extra
    end

    local out = {}
    for k, v in pairs(base) do
        out[k] = v
    end
    for k, v in pairs(extra) do
        if type(v) == 'table' and type(out[k]) == 'table' and not islist(v) and not islist(out[k]) then
            out[k] = M.merge(out[k], v)
        else
            out[k] = v
        end
    end
    return out
end

--- Clone without the array part, so merge cannot mistake a spec for a list.
---@param t table
---@return table
function M.withoutList(t)
    local out = {}
    for k, v in pairs(t) do
        if type(k) ~= 'number' then
            out[k] = v
        end
    end
    return out
end

--- Clone a package if its directory is missing.
---@param params { url: string, dist: string, branch?: string }
---@return boolean isNew
function M.ensurePkg(params)
    if M.existDir(params.dist) then
        return false
    end

    local cmd = { 'git', 'clone', '--depth=1', '--single-branch' }
    if params.branch then
        vim.list_extend(cmd, { '--branch', params.branch })
    end
    vim.list_extend(cmd, { params.url, params.dist })

    M.notify('Installing ' .. params.url .. ' -> ' .. params.dist)
    local out = vim.fn.system(cmd)
    if vim.v.shell_error ~= 0 then
        error(string.format('git clone failed (%d): %s', vim.v.shell_error, out))
    end
    return true
end

--- Thin vim.keymap.set wrapper.
function M.map(mode, lhs, rhs, opts)
    vim.keymap.set(mode, lhs, rhs, opts or {})
end

return M
