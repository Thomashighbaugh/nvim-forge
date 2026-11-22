local util = require('forge.util')
local CM = require('forge.config')

return {
    merge_maps_deeply = function()
        local merged = util.merge({ a = { b = 1, c = 2 } }, { a = { c = 3 } })
        expect_eq(merged.a.b, 1, 'untouched key survives')
        expect_eq(merged.a.c, 3, 'override wins')
    end,

    merge_replaces_lists = function()
        local merged = util.merge({ list = { 1, 2, 3 } }, { list = { 9 } })
        expect_eq(merged.list, { 9 }, 'a list replaces, it does not concatenate')
    end,

    merge_keeps_base_when_extra_nil = function()
        local merged = util.merge({ a = 1 }, nil)
        expect_eq(merged.a, 1, 'nil extra keeps base')
    end,

    without_list_drops_numeric_keys = function()
        local out = util.withoutList({ 'acme/thing', disable = true })
        expect_eq(out[1], nil, 'array part dropped')
        expect_eq(out.disable, true, 'map part kept')
    end,

    config_setup_merges_and_revisions = function()
        local first = CM.setup({ leaderKey = ';' })
        expect_eq(first.config.leaderKey, ';', 'user value applied')
        expect_eq(first.config.LEADER, ';', 'LEADER mirrors leaderKey')
        expect_true(first.config.colors.white ~= nil, 'defaults present')
        local rev1 = first.config._revision

        local second = CM.setup({ leaderKey = ',' })
        expect_eq(second.config.leaderKey, ',', 'leader override')
        expect_eq(second.config._revision, rev1 + 1, 'revision increments')
        expect_true(second.config.pluginManager.use == 'lazy', 'backend default')
        expect_true(second.config.pluginManager['local'].pluginDir ~= nil, 'local backend configured')
    end,

    config_setup_does_not_mutate_defaults = function()
        CM.setup({ leaderKey = ';' })
        local after = CM.setup({})
        expect_eq(after.config.leaderKey, ';', 'defaults are rebuilt per setup')
    end,
}
