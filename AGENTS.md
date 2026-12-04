# Agent Guidelines for Nvim Configuration

## Branching (mandatory)
Work directly on `main`. Do not create feature, refactor, or restructure branches in this repo.
`/etc/nixos` tracks this repo as a submodule with `branch = main`, and an external
`git submodule update --remote` follows that branch — work on any other branch silently vanishes
from the working tree (this happened on 2026-11-29, reverting the forge restructure for a week).

- Commit to `main`.
- Pushing to `origin main` is authorized for this repo once a change is complete and
  `make check` passes; `origin main` is the source of truth (`Thomashighbaugh/nvim-forge`).
- Do not use tags or branches as the delivery mechanism — the submodule only follows `main`.

## Build/Test/Format Commands
- **Everything**: `make check` (lint + tests + headless startup)
- **Format**: `make fmt` — `stylua lua init.lua tests` (4 spaces, single quotes)
- **Lint**: `make lint` — `stylua --check lua init.lua tests`
- **Tests**: `make test` — `nvim --headless -u NONE -l tests/run.lua`
- **Startup smoke**: `make start` — headless launch, expects exit 0
- **Health**: `:checkhealth forge` inside nvim

## Code Style & Conventions
- **Language**: Lua (LuaJIT), Neovim 0.12
- **Indentation**: 4 spaces
- **Quotes**: Single quotes preferred
- **Structure**: framework in `lua/forge/`, one file per plugin in `lua/forge/plugins/<concern>/`
- **Naming**: Descriptive names (`monokai` not `m`)
- **Imports**: Require at function scope when the module touches plugin state
- **Options**: Use `vim.opt`, `vim.g`, `vim.o` for global settings
- **Headers**: Box-drawing comment banners, as in existing files

## Framework (`lua/forge/`)

The whole configuration is one contract:

```
init.lua  →  require('forge').setup { config, plugins, onlyPlugins, configFn, preSetup, postSetup }
```

| File | Role |
|------|------|
| `forge/init.lua` | `setup()`, leader, global `Forge`, preset |
| `forge/config.lua` + `forge/config/` | deep-merge engine (`default`, `lazy`, `symbol`) |
| `forge/plug.lua` | plugin option contract + declarative executor |
| `forge/registry.lua` | `Plug()`/`Load()`, `requires`/`deps`/`after`, `onlyPlugins` |
| `forge/run.lua` | post-load wiring on `User LazyDone` |
| `forge/pm/lazy.lua`, `forge/pm/local.lua` | plugin-manager backends |
| `forge/plugins.lua` | **the manifest** — the config's index |
| `forge/colors/` | `srgb` (default) + `display-p3` palettes, `Colors.load(space)` |
| `forge/config/symbol.lua` | **default glyph source** (diagnostics, git, dap, kinds) |
| `forge/keymaps.lua` + `forge/keymaps/` | keymaps as data, one plug per concern; `describe.lua` labels third-party default keys for which-key + the cheatsheet |
| `forge/autocmds.lua` | cross-cutting autocmd groups |
| `forge/extras/` | local customizations with no plugin equivalent |
| `forge/introspect.lua`, `forge/health.lua` | `:Forge*` commands, `:checkhealth forge` |

### Plugin spec
A module returns one spec, or a list of specs:

```lua
return {
    'owner/repo',                    -- or 'group.name' for a repo-less plug
    desc = '…',
    lazy = false, event = …, ft = …, cmd = …, keys = …,   -- lazy triggers
    requires = { 'owner/dep' },       -- hard dep: disable cascades
    deps = { 'owner/dep' },           -- load order only
    after = 'other.id',               -- disabled if that plug is disabled
    eager = true,                     -- wire declarative fields at registration,
                                      -- not at LazyDone (static maps then lose
                                      -- ties to a plugin's own mapping)
    defaultConfig = { 'key', { … } }, -- merged into config under `key`
    config = function(config, opts) require('x').setup(opts or config.key) end,
    keymaps   = { { 'n', '<leader>x', rhs, { desc = '…' } } },
    commands  = { Name = { fn, { desc = '…' } } },
    autocmds  = { FileType = { pattern = …, callback = … } },
    highlights = { Group = { fg = … } },
    signs      = { Name = { text = … } },
}
```

`config` receives the merged framework config as argument 1 and the effective
`opts` as argument 2, so both `function(config)` and `function(_, opts)` work.
`false` cancels a built-in keymap/command/highlight.

### Override surface
```lua
require('forge').setup {
    config   = { leaderKey = ';', ['snacks'] = { … } },   -- per-plug defaultConfig keys
    plugins  = { { 'folke/snacks.nvim', disable = true },  -- by id or repo name
                 { 'folke/snacks.nvim', opts = { … } } },  -- deep-merged into the spec
    onlyPlugins = { 'ui.snacks' },                          -- debug: everything else off
    configFn = function(config) return { … } end,          -- computed config
}
```

### Commands
`:ForgeConfig [dot.path]` (`:ForgeConfig config.pluginManager`), `:ForgePlugins`
(enabled/disabled + reason), `:ForgeReset`, `:ForgeUpdate`, `:ForgeDoc` (regenerate
`.documentation/plugins.md` + `keybindings.md` from live state), `:checkhealth forge`.

## Colors
Primary palette is **Sanatana Linux base16** from
`external/base16_monokai_pro/base16-sanatana-linux.yml`, transcribed into
`forge/colors/srgb.lua` (`base00`–`base0F` plus aliases `white`/`black`/`red`/…).

- `config.colors.space = 'srgb' | 'display-p3'` selects what `config.colors`
  exposes. `display-p3` is the same palette converted colorimetrically.
- Neovim highlights are sRGB, so `themes/sanatana.lua` always reads the srgb
  palette. `monokai-pro` stays the base engine for full coverage; sanatana
  overlays the semantic groups at LazyDone and on `ColorScheme`.
- Any palette change is one edit in `forge/colors/srgb.lua`.

## Symbols
`forge/config/symbol.lua` is the default glyph source. Anything the config draws
itself (`vim.diagnostic.config` signs in `plugins/lsp/lsp-config.lua`, git and dap
signs) reads from it — codepoints are `nr2char(0x…)` because LuaJIT has no `\u{}`.

Icon *providers* (`mini.icons`, `blink.cmp`, `snacks`) keep their own tables by
design; overriding them wholesale means maintaining hundreds of glyphs.
`config.kindSymbolMap` is available for anything that accepts an explicit map.

## Plugin Management
- `lazy.nvim` (default) or `local` — `config.pluginManager.use`
- `local` loads from `{data}/forge/plugins/<repo-name>` and cannot install
- Bump `pluginManager.lazy.root`/`dist` in `forge/config/lazy.lua`, not in `init.lua`

## Custom Utilities (`lua/forge/extras/`)
Registered as repo-less plugs by `forge/plugins/extras.lua`.

### No plugin equivalent — DO NOT REMOVE without a verified drop-in replacement
| File | Purpose |
|------|---------|
| `window.lua` | Split maximize/equalize + swap buffers across windows (smart-splits replacement) |
| `toggler.lua` | Toggle boolean words (`<leader>wt`: true/false, on/off, …) |
| `todo-marker.lua` | Cycle TODO/FIXME/HACK marker (`<leader>tt`), toggle checkbox (`<leader>tc`) |
| `substitute.lua` | Cmdline substitute helper (nvim-alt-substitute replacement) |
| `code_actions.lua` | FastAction-style code action listener (invoked by `forge/autocmds.lua`) |
| `utils.lua` | `max_or_equal()` split toggle, used by `<Space>m` |
| `notifications.lua`, `smart-redraw.lua`, `error-logging.lua`, `force_floats.lua` | Runtime polish; wired from `init.lua` (VeryLazy) and `forge/autocmds.lua` |

### Replaced by mini.nvim modules (2026-08) — files deleted, do not recreate
| Former util | Replacement | Notes |
|-------------|-------------|-------|
| `surround.lua` | `mini.surround` (in `plugins/text/mini-suite.lua`) | `sa`/`sd`/`sr` kept; HTML tag surround lost; visual add bound to `sa` (not mini's default `s`, avoids flash conflict) |
| `autopairs.lua` | `mini.pairs` | `vim.g.autopairs_enabled` toggle removed |
| `buffer.lua` | `mini.bufremove` | `<leader>bd`/`<leader>bD` re-bound in `mini-suite.lua` keys |
| `comment.lua` | `mini.comment` | `gc`/`gcc`/`gb`/`gbc` defaults |

**WARNING**: This repo previously lost `lua/utils/` entirely in an over-eager cleanup. These
utils exist because their behavior differs from (or has no) plugin equivalent. Any removal
requires explicit user approval with verified identical behavior.

**WARNING**: `lua/core/` and `lua/plugins/` were retired in the forge restructure. The old
`core/keymaps.lua` shadowed `core/keymaps/`, so `editor.lua` and `misc.lua` (108 mappings)
never loaded. Keep one keymap loader (`forge/keymaps.lua`) and require every module from it.

## Leader
`;` (owned by `config.leaderKey` in `init.lua`, never set in a module). `,` is free for the
built-in f/t repeat.

## Visual Style
- Use box drawing characters for section headers
- Consistent comment formatting with visual separators

## Documentation Management
When plugins are added, removed, or significantly modified, the plugin documentation MUST be updated.

### Plugin Documentation Update Requirements
- **Location**: `/home/tlh/.config/nvim/.documentation/plugins.md`
- **Trigger Events**: Any time plugins are added, removed, or have major configuration changes
- **Update Method**: Use the Task tool with 'explore' agent to regenerate the plugin catalog

### When to Update Documentation
1. **Adding new plugins**: After installing any new plugin
2. **Removing plugins**: After deleting plugin files or disabling plugins
3. **Major configuration changes**: When plugin functionality or keybindings change significantly
4. **Dependency changes**: When plugin dependencies are modified

### Documentation Update Process
1. **Scan Configuration**: `lua/forge/plugins.lua` is the manifest; each `Load` is one module
   under `lua/forge/plugins/<concern>/`
2. **Extract Information**: `:ForgeDoc` regenerates both files from live state —
   `nvim_get_keymap` for the keymap table, the registry for the plugin table
3. **Update Table**: Regenerate the markdown table in `.documentation/plugins.md`
4. **Verify Accuracy**: Every enabled plug documented, every disabled/removed plug deleted

### Task Tool Usage for Documentation
```
Use Task tool with:
- subagent_type: "explore"
- description: "Update plugin documentation"
- prompt: "Read lua/forge/plugins.lua and every module under lua/forge/plugins/, then update
  .documentation/plugins.md with current plugins, their functionality, and keybindings"
```

### Documentation Standards
- **Table Format**: Plugin Name | Repository | Category | Functionality | Key Bindings
- **Categories**: LSP, UI, Text Editing, Git, AI, Debug, Utilities, etc.
- **Completeness**: Every active plugin must be documented
- **Accuracy**: Remove documentation for deleted/disabled plugins
- **Consistency**: Follow existing format and categorization patterns

**IMPORTANT**: Documentation updates are mandatory, not optional. Keeping plugin documentation current ensures the configuration remains maintainable and understandable.
