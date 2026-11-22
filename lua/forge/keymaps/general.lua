-- ╭──────────────────────────────────────────────────────────╮
-- │  keymaps.general — editor-wide defaults                  │
-- │  Data only. Registered by forge/plugins/keymaps.lua.     │
-- ╰──────────────────────────────────────────────────────────╯

local function focus_editor_window()
    local ignore = {
        ['NvimTree'] = true,
        ['Avante'] = true,
        ['AvanteInput'] = true,
        ['trouble'] = true,
        ['Trouble'] = true,
        ['toggleterm'] = true,
        ['alpha'] = true,
        ['lazy'] = true,
        ['mason'] = true,
        ['notify'] = true,
        ['noice'] = true,
        ['qf'] = true,
    }

    local start = vim.api.nvim_get_current_win()
    for _ = 1, 25 do
        local buf = vim.api.nvim_win_get_buf(vim.api.nvim_get_current_win())
        local ft = vim.bo[buf].filetype
        local bt = vim.bo[buf].buftype
        if not ignore[ft] and bt == '' then
            return true
        end
        pcall(vim.cmd, 'wincmd w')
        if vim.api.nvim_get_current_win() == start then
            break
        end
    end
    return false
end

local function terminal_toggle()
    local was_insert = vim.api.nvim_get_mode().mode:match('^i') ~= nil
    if was_insert then
        vim.cmd('stopinsert')
    end

    focus_editor_window()
    pcall(vim.cmd, 'ToggleTerm')

    if was_insert then
        vim.cmd('startinsert')
    end
end

-- Every entry in this file historically went through a helper that set
-- `silent = true`, so the option table carries it explicitly.
local silent = true

return {
    keymaps = {
        { 'n', '<leader>e', '<cmd>NvimTreeToggle<cr>', { silent = silent, desc = 'Tree toggle' } },
        { 'n', '<leader>a', '<cmd>AvanteToggle<cr>', { silent = silent, desc = 'Avante toggle' } },
        { 'n', '<leader>h', '<cmd>Alpha<cr>', { silent = silent, desc = 'Dashboard' } },
        { 'n', '<leader>i', '<cmd>CursorMode<cr>', { silent = silent, desc = 'CursorMode toggle' } },

        { { 'n', 'i', 'v' }, '<leader>t', terminal_toggle, { silent = silent, desc = 'Terminal toggle (main)' } },

        {
            'n',
            '<leader>x',
            function()
                focus_editor_window()
                pcall(vim.cmd, 'Trouble diagnostics toggle')
            end,
            { silent = silent, desc = 'Trouble diagnostics toggle (main)' },
        },

        {
            { 'n', 'i', 'v' },
            '<C-a>',
            function()
                if vim.api.nvim_get_mode().mode:match('^i') then
                    vim.cmd('stopinsert')
                end
                vim.cmd([[normal! ggVG]])
            end,
            { silent = silent, desc = 'Select all' },
        },

        { 'v', '<C-c>', '"+y', { silent = silent, desc = 'Copy selection (best-effort)' } },
        { 'n', '<C-c>', '"+yy', { silent = silent, desc = 'Copy line (best-effort)' } },

        { 'v', '<leader>y', '"+y', { silent = silent, desc = 'Copy selection (+)' } },
        { 'n', '<leader>p', '"+p', { silent = silent, desc = 'Paste (+)' } },
        { 'n', '<leader>P', '"+P', { silent = silent, desc = 'Paste before (+)' } },

        -- Lazy package manager
        { 'n', '<leader>l', '<cmd>Lazy<cr>', { silent = silent, desc = 'Lazy' } },
        { 'n', '<leader>L', '<cmd>Lazy<cr>', { silent = silent, desc = 'Lazy' } },
        { 'n', '<leader>lu', '<cmd>Lazy update<cr>', { silent = silent, desc = 'Lazy Update' } },
        { 'n', '<leader>ls', '<cmd>Lazy sync<cr>', { silent = silent, desc = 'Lazy Sync' } },
        { 'n', '<leader>lc', '<cmd>Lazy clean<cr>', { silent = silent, desc = 'Lazy Clean' } },
        { 'n', '<leader>lx', '<cmd>Lazy check<cr>', { silent = silent, desc = 'Lazy Check' } },
        { 'n', '<leader>lp', '<cmd>Lazy profile<cr>', { silent = silent, desc = 'Lazy Profile' } },
        { 'n', '<leader>lr', '<cmd>Lazy restore<cr>', { silent = silent, desc = 'Lazy Restore' } },
    },
}
