-- ╭──────────────────────────────────────────────────────────╮
-- │  keymaps.editor — editor, UI and image mappings          │
-- │  Data only, plus `setup` for buffer-local terminal maps. │
-- │  Registered by forge/plugins/keymaps.lua.                │
-- ╰──────────────────────────────────────────────────────────╯

local Utils = require('forge.extras.utils')
local SelectionInfo = require('forge.extras.selection_info')

local buffer_pins = {}
for i = 1, 9 do
    buffer_pins[#buffer_pins + 1] = {
        'n',
        ('<space>b%d'):format(i),
        ('<cmd>BufferLineGoToBuffer %d<cr>'):format(i),
        { desc = ('Go to Buffer %d'):format(i) },
    }
end

local keymaps = {
    -- ╭──────────────────────────────────────────────────────╮
    -- │ 1. EDITOR                                            │
    -- ╰──────────────────────────────────────────────────────╯

    -- Exit from insert mode
    { 'i', 'kj', '<esc>', { desc = 'Exit insert mode' } },

    -- Page up/down scrolling
    { 'n', '<PageUp>', '<C-b>', { desc = 'Page up', noremap = true, silent = true } },
    { 'n', '<PageDown>', '<C-f>', { desc = 'Page down', noremap = true, silent = true } },
    { 'v', '<PageUp>', '<C-b>', { desc = 'Page up', noremap = true, silent = true } },
    { 'v', '<PageDown>', '<C-f>', { desc = 'Page down', noremap = true, silent = true } },

    -- Save
    { 'n', '<leader>w', '<cmd>w!<CR>', { desc = 'Save' } },

    -- Toggle word wrap (useful in markdown/prose)
    {
        'n',
        '<leader>ww',
        function()
            local new_val = not vim.wo.wrap
            vim.wo.wrap = new_val
            vim.wo.linebreak = new_val
            vim.notify('Word wrap: ' .. (new_val and 'ON' or 'OFF'), vim.log.levels.INFO)
        end,
        { desc = 'Toggle Word Wrap' },
    },

    -- Character / line count of the Visual selection (v, V and <C-v>)
    {
        'x',
        '<leader>wi',
        function()
            SelectionInfo.show()
        end,
        { desc = 'Selection character/line count' },
    },

    -- Create splits
    { 'n', '<Space>/', ':vsplit<CR>', { desc = 'Split Window Vertically' } },
    { 'n', '<Space>-', ':split<CR>', { desc = 'Split Window Horizontally' } },

    -- Better up/down (visual line movement)
    { { 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = 'Down (display line)' } },
    { { 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = 'Up (display line)' } },

    -- Search
    { 'n', 'ƒ', '/', { desc = 'Search' } },
    {
        'n',
        '<leader>R',
        ':%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>',
        { desc = 'Search and replace word under cursor' },
    },
    { 'x', '<leader>r', [[:s/\%V]], { desc = 'Search and replace in visual selection' } },

    -- NOTE: Ctrl-A "select all" is owned by keymaps.general, which also handles
    -- leaving insert mode. A duplicate here shadowed the visual-mode binding.

    -- Clipboard refresh
    {
        'n',
        '<leader>cr',
        function()
            vim.fn.setreg('+', vim.fn.getreg('+'))
            vim.notify('Clipboard refreshed from system', vim.log.levels.INFO)
        end,
        { desc = 'Refresh Clipboard from System' },
    },

    -- Correct word in insert mode
    { 'i', '<c-l>', '<c-g>u<Esc>[s1z=`]a<c-g>u', { desc = 'Correct previous spelling' } },

    -- Buffers
    { 'n', '<Space>bd', '<cmd>bd<cr>', { desc = 'Delete Buffer' } },

    -- Window navigation
    { 'n', '<Space>h', '<c-w>h', { desc = 'Move Split Pane Left' } },
    { 'n', '<Space>l', '<c-w>l', { desc = 'Move Split Pane Right' } },
    { 'n', '<Space>k', '<c-w>k', { desc = 'Move Split Pane Up' } },
    { 'n', '<Space>j', '<c-w>j', { desc = 'Move Split Pane Down' } },

    -- Max or equal split
    {
        'n',
        '<Space>m',
        function()
            Utils.max_or_equal()
        end,
        { desc = 'Max or Equal Split' },
    },

    -- Resize split panes
    { 'n', '<M-UP>', '<cmd>resize +2<cr>', { desc = 'Resize pane up' } },
    { 'n', '<M-DOWN>', '<cmd>resize -2<cr>', { desc = 'Resize pane down' } },
    { 'n', '<M-LEFT>', '<cmd>vertical resize +2<cr>', { desc = 'Resize pane left' } },
    { 'n', '<M-RIGHT>', '<cmd>vertical resize -2<cr>', { desc = 'Resize pane right' } },

    -- Move lines
    { 'n', '<c-k>', ':m -2<CR>==', { silent = true, desc = 'Move line up' } },
    { 'n', '<c-j>', ':m +1<CR>==', { silent = true, desc = 'Move line down' } },
    { 'v', '<c-k>', ":m '<-2<CR>gv=gv", { silent = true, desc = 'Move line up visual' } },
    { 'v', '<c-j>', ":m '>+1<CR>gv=gv", { silent = true, desc = 'Move line down visual' } },

    -- Indent lines in visual selection
    { 'v', '<', '<gv', { desc = 'Indent left, keep selection' } },
    { 'v', '>', '>gv', { desc = 'Indent right, keep selection' } },

    -- Paste without yanking
    { 'v', 'p', '"_dP', { desc = 'Paste over selection without yanking' } },
    { 'x', 'p', 'P', { desc = 'Paste over selection' } },
    { 'n', 'dD', '"_dd', { desc = 'Delete line to black hole' } },

    -- Not yanking with c and x
    { { 'n', 'v' }, 'c', '"_c', { desc = 'Change without yanking' } },
    { 'n', 'C', '"_C', { desc = 'Change to end of line without yanking' } },

    -- Jump to BoL and EoL in insert mode
    { 'i', '<M-i>', '<Esc>I', { desc = 'Jump to Beginning of Line' } },
    { 'i', '<M-a>', '<Esc>A', { desc = 'Jump to End of Line' } },

    -- Inner/outer quotes and brackets
    { { 'o', 'x' }, 'iq', "i'", { desc = 'Inner Single Quotes' } },
    { { 'o', 'x' }, 'iQ', 'i"', { desc = 'Inner Double Quotes' } },
    { { 'o', 'x' }, 'aq', "2i'", { desc = 'Around Single Quotes' } },
    { { 'o', 'x' }, 'aQ', '2i"', { desc = 'Around Double Quotes' } },
    { { 'o', 'x' }, "a'", "2i'", { desc = 'Around Single Quotes' } },
    { { 'o', 'x' }, 'a"', '2i"', { desc = 'Around Double Quotes' } },
    { { 'o', 'x' }, 'ir', 'i[', { desc = 'Inner Brackets' } },
    { { 'o', 'x' }, 'ar', 'a[', { desc = 'Inner Brackets' } },

    -- Add curly with comma
    { 'i', '<C-b>', '{},<esc>hha', { silent = true, desc = 'Add curly with comma {},' } },

    -- Go to last/newest change (swapped for muscle memory)
    { 'n', 'g,', 'g;', { desc = 'Go to newest change' } },
    { 'n', 'g;', 'g,', { desc = 'Go to last change' } },

    -- Clear search with esc
    { { 'i', 'n' }, '<esc>', '<cmd>noh<cr><esc>', { desc = 'Escape and clear hlsearch' } },

    -- New file
    { 'n', '<leader>fn', '<cmd>enew<cr>', { desc = 'New File' } },

    -- Better i on empty lines
    {
        'n',
        'i',
        function()
            if vim.api.nvim_get_current_line():find('^%s*$') then
                return [["_cc]]
            end
            return 'i'
        end,
        { expr = true, desc = 'better i' },
    },

    -- Spelling
    { 'n', 'z.', '1z=', { desc = 'Fix Spelling' } },
    {
        'n',
        'z=',
        function()
            vim.ui.select(
                vim.fn.spellsuggest(vim.fn.expand('<cword>')),
                {},
                vim.schedule_wrap(function(selected)
                    if selected then
                        vim.cmd('normal! ciw' .. selected)
                    end
                end)
            )
        end,
        { desc = 'Spelling suggestions' },
    },

    -- Messages
    { 'n', '<leader>mm', '<cmd>messages<cr>', { desc = 'File Changes (Messages)' } },

    -- Don't yank empty lines with dd
    {
        'n',
        'dd',
        function()
            if vim.fn.getline('.') == '' then
                return '"_dd'
            end
            return 'dd'
        end,
        { expr = true, desc = 'Delete line (black hole when empty)' },
    },

    -- ╭──────────────────────────────────────────────────────╮
    -- │ 2. UI                                                │
    -- ╰──────────────────────────────────────────────────────╯

    -- Bufferline
    { 'n', '<S-Left>', '<cmd>BufferLineCyclePrev<cr>', { desc = 'Buffer Previous' } },
    { 'n', '<S-Right>', '<cmd>BufferLineCycleNext<cr>', { desc = 'Buffer Next' } },
    { 'n', '<space>bp', '<cmd>BufferLineTogglePin<cr>', { desc = 'Pin Buffer' } },
    { 'n', '<space>bk', '<cmd>BufferLinePick<cr>', { desc = 'Pick Buffer' } },
    { 'n', '<space>bo', '<cmd>BufferLineCloseOthers<cr>', { desc = 'Close Other Buffers' } },
    { 'n', '<space>b<left>', '<cmd>BufferLineMovePrev<cr>', { desc = 'Move Buffer Left' } },
    { 'n', '<space>b<right>', '<cmd>BufferLineMoveNext<cr>', { desc = 'Move Buffer Right' } },

    -- Treesitter treehopper
    {
        'o',
        'm',
        [[:<c-u>lua require 'tsht'.nodes()<cr>]],
        { silent = true, remap = true, desc = 'Treehopper: jump to node' },
    },
    { 'x', 'm', [[:<c-u>lua require 'tsht'.nodes()<cr>]], { silent = true, desc = 'Treehopper: jump to node' } },

    -- lazy.nvim
    { 'n', '<Leader>la', '<cmd>Lazy<cr>', { desc = 'Open Lazy' } },
    { 'n', '<Leader>lc', '<cmd>Lazy clean<cr>', { desc = 'Clean Lazy Plugins' } },
    { 'n', '<Leader>lC', '<cmd>Lazy check<cr>', { desc = 'Check Lazy Plugins' } },
    { 'n', '<Leader>ls', '<cmd>Lazy sync<cr>', { desc = 'Sync Lazy Plugins' } },

    -- Notifications (Snacks.notifier)
    {
        'n',
        '<space>nn',
        function()
            Snacks.notifier.show_history()
        end,
        { desc = 'Notification History' },
    },
    {
        'n',
        '<space>nl',
        function()
            Snacks.notifier.show_history()
        end,
        { desc = 'Notification History (Last)' },
    },
    {
        'n',
        '<space>nd',
        function()
            Snacks.notifier.hide()
        end,
        { desc = 'Dismiss Notifications' },
    },
    {
        'n',
        '<space>nc',
        function()
            Snacks.notifier.hide()
        end,
        { desc = 'Dismiss Notifications' },
    },

    -- Treesitter context toggle
    { 'n', '<leader>ct', '<cmd>TSContextToggle<cr>', { desc = 'Toggle TS Context' } },

    -- Todo-comments navigation
    {
        'n',
        ']t',
        function()
            require('todo-comments').jump_next()
        end,
        { desc = 'Next todo comment' },
    },
    {
        'n',
        '[t',
        function()
            require('todo-comments').jump_prev()
        end,
        { desc = 'Previous todo comment' },
    },

    -- ╭──────────────────────────────────────────────────────╮
    -- │ 3. IMAGE                                             │
    -- ╰──────────────────────────────────────────────────────╯
    {
        'n',
        '<leader>pp',
        function()
            local snacks_ok, snacks = pcall(require, 'snacks')
            if snacks_ok and snacks.image then
                snacks.image.clear()
            end
        end,
        { desc = 'Clear Images' },
    },
}

vim.list_extend(keymaps, buffer_pins)

--- Buffer-local terminal mappings. Cannot live in the table: they are scoped
--- to the terminal buffer (`buffer = 0`), which the declarative executor does
--- not express.
local function setup()
    function _G.set_terminal_keymaps()
        local opts = { buffer = 0 }
        vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', 'kj', [[<C-\><C-n>]], opts)
        vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
        vim.keymap.set('t', '<C-j>', [[<Cmd>wincmd j<CR>]], opts)
        vim.keymap.set('t', '<C-k>', [[<Cmd>wincmd k<CR>]], opts)
        vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
        vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-w>]], opts)
    end
    vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')
end

return {
    keymaps = keymaps,
    setup = setup,
}
