# Neovim Forge

My [Winchester Mystery](https://en.wikipedia.org/wiki/Winchester_Mystery_House) Neovim configuration, powered by `lazy.nvim` and a small in-repo framework (`lua/forge/`).

> **Warning**
> This is a personal config. It changes unpredictably — rebases, rewrites, and breakage happen without notice. Feel free to borrow pieces or use it as a starting point. Pull requests welcome.

---

## Quick Start

```sh
# Back up your current config
mv ~/.config/nvim ~/.config/nvim.bak

# Clone this one
git clone https://github.com/Thomashighbaugh/nvim-forge ~/.config/nvim
```

Open Neovim — `lazy.nvim` bootstraps itself, installs plugins, and pulls Treesitter grammars + Mason LSP servers. Give it a few minutes on first launch.

**Leader key:** `;` (semicolon) — both `mapleader` and `maplocalleader`. `,` is free for the built-in `f`/`t` repeat.

## What's Here

```
init.lua                      Configuration only: require('forge').setup { … }
├── lua/forge/                The framework
│   ├── init.lua              setup(), leader, global `Forge`
│   ├── config.lua            deep-merge engine (+ config/ defaults, lazy, symbol)
│   ├── plug.lua              plugin option contract + declarative executor
│   ├── registry.lua          Plug()/Load(), requires/deps/after, onlyPlugins
│   ├── run.lua               post-load wiring (User LazyDone)
│   ├── pm/                   backends: lazy.nvim (default) | local directory
│   ├── plugins.lua           THE MANIFEST — the config's index
│   ├── plugins/<concern>/    one module per plugin
│   ├── keymaps/              keymaps as data, one plug per concern
│   ├── colors/               Sanatana base16 palette (srgb + display-p3)
│   ├── extras/               local utilities with no plugin equivalent
│   └── introspect.lua        :ForgeConfig, :ForgePlugins, :ForgeDoc, …
├── ftplugin/                 Filetype-specific settings (Java, Markdown, …)
├── snippets/                 VSCode-compatible snippets
├── spell/                    Custom dictionary additions
└── syntax/                   Additional syntax files
```

There is no `lua/core/`, `lua/plugins/` or `lua/utils/` any more: everything lives under `lua/forge/`, and `lua/forge/plugins.lua` is the single readable inventory of what is loaded and in what order.

## Framework

```lua
require('forge').setup {
    config   = { leaderKey = ';', colors = { space = 'srgb' } },
    plugins  = {},          -- extra plugs / overrides, matched by id or repo name
    onlyPlugins = nil,      -- debug: disable everything not listed
    configFn = nil,         -- computed config (needs require)
    preSetup = nil, postSetup = nil,
}
```

| Module | Purpose |
|--------|---------|
| `forge/plug.lua` | Option contract: `keymaps`, `commands`, `autocmds`, `highlights`, `signs`, `defaultConfig` |
| `forge/config.lua` | Deep merge (maps merge, lists replace), `configFn`, revision counter |
| `forge/registry.lua` | `Plug()`/`Load()`, `requires` (disable cascades), `deps`, `after`, `onlyPlugins` |
| `forge/pm/lazy.lua` | lazy.nvim adapter — field mapping only |
| `forge/pm/local.lua` | loads already-present plugins from `{data}/forge/plugins`, cannot install |
| `forge/plugins.lua` | the manifest; one `Load` per module |
| `forge/keymaps/` | `general`, `editor`, `misc` as data tables (`eager` = applied before plugins) |
| `forge/colors/` | `srgb.lua` (default), `display-p3.lua`, `Colors.load(space)` |
| `forge/config/symbol.lua` | default glyph source: diagnostics, git, dap, LSP kinds |
| `forge/extras/` | window, toggler, todo-marker, substitute, code_actions, notifications, … |

## Commands

| Command | Purpose |
|---------|---------|
| `:ForgeConfig [dot.path]` | merged config in a scratch buffer (`:ForgeConfig config.pluginManager`) |
| `:ForgePlugins` | enabled/disabled list with the reason each is off |
| `:ForgeDoc` | regenerate `.documentation/plugins.md` + `keybindings.md` from live state |
| `:ForgeUpdate` | update plugins |
| `:ForgeReset` | delete plugin state + lockfile |
| `:checkhealth forge` | config revision, backend, plug counts, missing installs |

## Plugin Groups

| Group | Contents |
|-------|----------|
| **themes** | monokai-pro (base engine), sanatana (Sanatana Linux base16 overlay) |
| **ui** | snacks, bufferline, noice, dressing, which-key, colorizer, ccc, flash, treesitter, rainbow-delimiters, symbols, nerdy, neovim-tips |
| **lsp** | blink.cmp, nvim-lspconfig (+ per-server modules), mason, lazydev, glance, navic, outline, trouble, schemastore, jdtls |
| **text** | Comment.nvim, conform, mini-suite, mini.ai, mini.align, scissors, yamlmatter, fastaction, yanky |
| **git** | diffview, gitsigns |
| **ai** | ollama, codecompanion, llama-copilot |
| **notes** | project_notes (Codeberg) |
| **markdown** | render-markdown, markdown-table-mode |
| **misc** | vim-kitty, codesnap |
| **debug** | nvim-dap, nvim-dap-ui |
| **extras** | local utilities registered as repo-less plugs |
| **keymaps** | `keymaps.general`, `keymaps.editor`, `keymaps.misc` |

## Keybinding Cheat Sheet

`;` is the leader. `Space` is also used extensively as a prefix.

| Category | Sample Bindings |
|----------|-----------------|
| **Save** | `;w` save |
| **Navigation** | `Space h/j/k/l` move between splits |
| **Buffers** | `Space b` prefix — pin, pick, close, go-to-buffer (1-9) |
| **Search/Replace** | `;R` replace word under cursor; `;r` replace in selection |
| **LSP** | `gr` prefix — `grd` definition, `grr` references, `grn` rename, `gra` code action |
| **Debug** | `;D` prefix — continue, step, breakpoint, terminate |
| **Lazy** | `;l` prefix — `;la` open, `;ls` sync, `;lc` clean |
| **AI** | `;O` prefix — ollama prompts, codecompanion chat/actions |
| **Notes** | `;n` prefix — `;nm` main, `;nt` toggle, `;nl` list, `;nd` delete |
| **Noice** | `Space n` prefix — messages, errors, history |
| **Terminal** | `Esc` or `kj` to exit terminal mode |

Full keybinding reference: [`.documentation/keybindings.md`](.documentation/keybindings.md) — generated from the live mapping table.

## Adding a Plugin

1. Create `lua/forge/plugins/<concern>/your-plugin.lua` returning one spec (or a list):

```lua
return {
    'author/plugin-name',
    event = 'VeryLazy',        -- or keys, cmd, ft for lazy loading
    defaultConfig = { 'plugin-name', {} },
    config = function(config, opts)
        require('plugin-name').setup(opts or config['plugin-name'])
    end,
}
```

2. Add `Load('concern.your-plugin')` to `lua/forge/plugins.lua`.
3. Restart, or run `:Lazy sync`.

Anything can be overridden from `init.lua` without touching the module:
`plugins = { { 'author/plugin-name', disable = true } }` or
`{ 'author/plugin-name', opts = { … } }` (deep-merged into the spec).

## Gotchas

- **Leader is `;`** — `,` was freed for the built-in `f`/`t` repeat.
- **16 mappings are both a complete mapping and a prefix** (`;l` and `;lu`, `;t` and `;tt`, `;p` and `;pp`, …), so short forms resolve after `timeoutlen` = 250 ms. which-key shows the popup at 100 ms.
- **`kj` exits insert/terminal mode** — no need to reach for Escape.
- **`dd` on empty lines** doesn't yank — intentional, uses the black-hole register.
- **`c` and `C` don't yank** — intentional, uses the black-hole register.
- **`p` in visual mode pastes without overwriting** the default register.
- **`Ctrl+V` is native Visual Block** — system paste is the terminal's job (`Ctrl+Shift+V`), or `;p` / `;P` inside nvim.
- **Smart redraw** automatically toggles `lazyredraw` during macros and expensive operations.
- **Big files** (>1MB) get automatic performance optimizations via Snacks.
- **`z=`** uses `vim.ui.select` instead of the default spelling suggestion list.
- **Treesitter context** toggle: `;ct`.
- **project_notes** is hosted on Codeberg, not GitHub — its spec carries an explicit `url`.

## Inspiration

- [adoyle-h/one.nvim](https://github.com/adoyle-h/one.nvim) — the plugin-contract / config-merge paradigm this config is built on
- [Allaman/nvim](https://github.com/Allaman/nvim)
- [Alexis12119/nvim-config](https://github.com/Alexis12119/nvim-config)
- [glepnir/nvim](https://github.com/glepnir/nvim)
- [ayamir/nvimdots](https://github.com/ayamir/nvimdots)
- [CharlesChiuGit/nvimdots.lua](https://github.com/CharlesChiuGit/nvimdots.lua)
- [dragove/nvim](https://github.com/dragove/nvim)
- [Dharmx/nvim](https://github.com/dharmx/nvim)
- [loctvl842/nvim](https://github.com/loctvl842/nvim)
