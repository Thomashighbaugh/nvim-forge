-- ╭──────────────────────────────────────────────────────────╮
-- │  forge.extras.selection_info — visual selection metrics   │
-- │                                                          │
-- │  Popup with the character and line count of the current  │
-- │  Visual selection (charwise, linewise or blockwise).     │
-- │  Counts are lengths: line breaks are not characters.     │
-- │  The popup does not take focus, so the selection stays   │
-- │  active; it closes when the cursor moves or Visual mode  │
-- │  ends.                                                   │
-- ╰──────────────────────────────────────────────────────────╯

local M = {}

local VISUAL = { v = true, V = true, ['\22'] = true }
local group = vim.api.nvim_create_augroup('ForgeSelectionInfo', { clear = true })
local popup_win = nil

-- Count characters in a region returned by getregion(): newlines are
-- separators, not text, so they are not counted.
local function count_chars(lines)
    local chars = 0
    for _, line in ipairs(lines) do
        chars = chars + vim.fn.strchars(line)
    end
    return chars
end

-- Measure the selection. Uses the live Visual region when Visual mode is
-- active, otherwise the last selection via the '< and '> marks.
-- Returns nil when there has been no selection in this buffer.
M.measure = function()
    local mode = vim.fn.mode() -- 'v', 'V' or '\22' (blockwise)
    local pos1, pos2
    if VISUAL[mode] then
        pos1, pos2 = vim.fn.getpos('v'), vim.fn.getpos('.')
    else
        mode = vim.fn.visualmode()
        if not VISUAL[mode] then
            return nil
        end
        pos1, pos2 = vim.fn.getpos("'<"), vim.fn.getpos("'>")
        if pos1[2] == 0 or pos2[2] == 0 then
            return nil
        end
    end

    local region = vim.fn.getregion(pos1, pos2, { type = mode })
    return {
        chars = count_chars(region),
        lines = math.max(#region, 1),
    }
end

-- Close the popup and drop its autocmds.
M.close = function()
    vim.api.nvim_clear_autocmds({ group = group })
    if popup_win and vim.api.nvim_win_is_valid(popup_win) then
        pcall(vim.api.nvim_win_close, popup_win, true)
    end
    popup_win = nil
end

local function open_float(lines)
    local width = 0
    for _, line in ipairs(lines) do
        width = math.max(width, vim.fn.strdisplaywidth(line) + 2)
    end

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = 'wipe'

    -- Top-right corner, unfocused: the selection underneath stays visible
    -- and Visual mode stays active.
    popup_win = vim.api.nvim_open_win(buf, false, {
        relative = 'editor',
        anchor = 'NE',
        row = 1,
        col = vim.o.columns - 1,
        width = width,
        height = #lines,
        style = 'minimal',
        border = 'rounded',
        title = ' Selection ',
        title_pos = 'center',
        focusable = false,
        zindex = 60,
    })
end

-- Show the counts for the current Visual selection in a floating popup.
M.show = function()
    local info = M.measure()
    if not info then
        vim.notify('Selection info: no selection to measure', vim.log.levels.WARN)
        return
    end

    M.close()

    -- Open after the mapping (and any which-key replay) has finished, so the
    -- close autocmds don't fire on the mapping's own key handling.
    vim.schedule(function()
        local ok, err = pcall(open_float, {
            ('  characters  %d'):format(info.chars),
            ('  lines       %d'):format(info.lines),
        })
        if not ok then
            vim.notify('Selection info popup failed: ' .. tostring(err), vim.log.levels.ERROR)
            return
        end

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'InsertEnter', 'BufLeave', 'WinLeave' }, {
            group = group,
            callback = function()
                M.close()
            end,
        })
        vim.api.nvim_create_autocmd('ModeChanged', {
            group = group,
            callback = function()
                if not VISUAL[vim.fn.mode()] then
                    M.close()
                end
            end,
        })
    end)
end

return M
