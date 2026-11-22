-- ╭──────────────────────────────────────────────────────────╮
-- │  forge.keymaps — keymaps as data                        │
-- │                                                         │
-- │  Each concern module returns { keymaps = {…}, setup = … }│
-- │  and becomes a repo-less plug, so the mappings appear in │
-- │  :ForgePlugins and are applied by the same executor as   │
-- │  any plugin's `keymaps` field.                           │
-- ╰──────────────────────────────────────────────────────────╯

local concerns = { 'general', 'editor', 'misc' }

local plugs = {}
for _, name in ipairs(concerns) do
    local mod = require('forge.keymaps.' .. name)
    plugs[#plugs + 1] = {
        id = 'keymaps.' .. name,
        desc = ('Keymaps: %s'):format(name),
        keymaps = mod.keymaps,
        setup = mod.setup,
        -- Applied before plugins load, so a plugin's own mapping of the same
        -- key still wins. Flipping this to false moves these maps last.
        eager = true,
    }
end

return plugs
