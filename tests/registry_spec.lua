local CM = require('forge.config')
local PM = require('forge.registry')
local Plug = require('forge.plug')

local function fresh()
    CM.setup({})
    PM.reset()
    PM.P = {
        loadPlug = function() end,
        getPluginFolderPath = function()
            return ''
        end,
    }
end

local function ids()
    local out = {}
    for _, plug in ipairs(PM.plugs) do
        out[#out + 1] = plug.id
    end
    return out
end

return {
    requires_loads_dependency_first = function()
        fresh()
        PM.Plug({ 'acme/root', requires = { { 'acme/dep' } } })
        expect_eq(ids(), { 'acme/dep', 'acme/root' }, 'dependency registered before dependant')
    end,

    requires_accepts_bare_string = function()
        fresh()
        PM.Plug({ 'acme/root', requires = 'acme/dep' })
        expect_eq(ids(), { 'acme/dep', 'acme/root' }, 'string dependency is accepted')
    end,

    disabled_requirement_disables_dependant = function()
        fresh()
        PM.userPlugins['acme/dep'] = Plug.normalize({ 'acme/dep', disable = true })
        PM.Plug({ 'acme/root', requires = { { 'acme/dep' } } })
        expect_eq(PM.plugMap['acme/dep'].disable, true, 'dependency disabled')
        expect_eq(PM.plugMap['acme/root'].disable, true, 'dependant disabled')
        expect_true(PM.plugMap['acme/root'].reason:match('acme/dep') ~= nil, 'reason names the dependency')
    end,

    after_missing_plug_disables = function()
        fresh()
        PM.Plug({ 'acme/late', after = 'nope/nothing' })
        expect_eq(PM.plugMap['acme/late'].disable, true, 'after= on a missing plug disables')
        expect_true(PM.plugMap['acme/late'].reason:match('nope/nothing') ~= nil, 'reason names it')
    end,

    after_present_plug_keeps_enabled = function()
        fresh()
        PM.Plug({ 'acme/first' })
        PM.Plug({ 'acme/second', after = 'acme/first' })
        expect_eq(PM.plugMap['acme/second'].disable, false, 'after= satisfied')
    end,

    user_override_by_id = function()
        fresh()
        PM.userPlugins['acme/thing'] = Plug.normalize({ 'acme/thing', disable = true })
        PM.Plug({ 'acme/thing', opts = { a = 1 } })
        expect_eq(PM.plugMap['acme/thing'].disable, true, 'override by id wins')
    end,

    user_override_by_repo_name = function()
        fresh()
        PM.userPlugins['thing'] = Plug.normalize({ 'acme/thing', disable = true })
        PM.Plug({ 'acme/thing' })
        expect_eq(PM.plugMap['acme/thing'].disable, true, 'override by repo name wins')
    end,

    user_override_merges_opts = function()
        fresh()
        PM.userPlugins['acme/thing'] = Plug.normalize({
            'acme/thing',
            opts = { picker = { enabled = false } },
        })
        PM.Plug({ 'acme/thing', opts = { picker = { enabled = true, layout = 'x' }, other = 1 } })
        local opts = PM.plugMap['acme/thing'].opts
        expect_eq(opts.picker.enabled, false, 'nested override wins')
        expect_eq(opts.picker.layout, 'x', 'sibling option survives')
        expect_eq(opts.other, 1, 'unrelated option survives')
    end,

    only_plugins_filters_everything_else = function()
        fresh()
        PM.onlyPlugins = { 'acme/keep' }
        PM.Plug({ 'acme/keep' })
        PM.Plug({ 'acme/drop' })
        expect_eq(PM.plugMap['acme/keep'].disable, false, 'listed plug enabled')
        expect_eq(PM.plugMap['acme/drop'].disable, true, 'unlisted plug disabled')
        expect_true(PM.plugMap['acme/drop'].reason:match('onlyPlugins') ~= nil, 'reason recorded')
    end,

    load_accepts_list_of_specs = function()
        fresh()
        package.loaded['forge.plugins.test-list'] = {
            { 'acme/one' },
            { 'acme/two' },
        }
        PM.Load('test-list')
        expect_eq(ids(), { 'acme/one', 'acme/two' }, 'each spec in the list is registered')
        package.loaded['forge.plugins.test-list'] = nil
    end,

    load_accepts_single_spec = function()
        fresh()
        package.loaded['forge.plugins.test-single'] = { 'acme/solo' }
        PM.Load('test-single')
        expect_eq(ids(), { 'acme/solo' }, 'single spec registered')
        package.loaded['forge.plugins.test-single'] = nil
    end,
}
