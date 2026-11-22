-- ╭─────────────────────────────────────────────────────────╮
-- │  forge test runner                                      │
-- │                                                         │
-- │  nvim --headless -u NONE -l tests/run.lua              │
-- │                                                         │
-- │  No plenary, no busted. Each *_spec.lua returns a table │
-- │  of { case name = function() ... end }. A failing case  │
-- │  raises; the runner reports and exits non-zero.         │
-- ╰─────────────────────────────────────────────────────────╯

local root = vim.fn.getcwd()
vim.opt.rtp:prepend(root)

local suites = { 'plug_spec', 'config_spec', 'registry_spec', 'pm_spec' }

local function fail(msg)
    error(msg, 2)
end

_G.expect_eq = function(actual, expected, label)
    if not vim.deep_equal(actual, expected) then
        fail(
            string.format(
                '%s\n  expected: %s\n  actual:   %s',
                label or 'eq',
                vim.inspect(expected),
                vim.inspect(actual)
            )
        )
    end
end

_G.expect_true = function(value, label)
    if not value then
        fail((label or 'expect_true') .. ': got ' .. tostring(value))
    end
end

local pass, failed = 0, {}

for _, suite_name in ipairs(suites) do
    local path = string.format('%s/tests/%s.lua', root, suite_name)
    local chunk = assert(loadfile(path))
    local suite = chunk()

    local cases = vim.tbl_keys(suite)
    table.sort(cases)

    for _, case in ipairs(cases) do
        local ok, err = pcall(suite[case])
        if ok then
            pass = pass + 1
            io.stdout:write(string.format('  ok   %s :: %s\n', suite_name, case))
        else
            failed[#failed + 1] = string.format('%s :: %s\n%s', suite_name, case, err)
            io.stdout:write(string.format('  FAIL %s :: %s\n', suite_name, case))
        end
    end
end

io.stdout:write(string.format('\n%d passed, %d failed\n', pass, #failed))
for _, entry in ipairs(failed) do
    io.stdout:write('\n--- ' .. entry .. '\n')
end

os.exit(#failed == 0 and 0 or 1)
