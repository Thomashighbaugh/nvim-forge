-- ╭─────────────────────────────────────────────────────────╮
-- │  forge.options — editor options                          │
-- │  Applied before the plugin manager so plugins see them.  │
-- ╰─────────────────────────────────────────────────────────╯

local opt = vim.opt

opt.number = true
opt.relativenumber = false
opt.cursorline = true
opt.termguicolors = true
opt.signcolumn = 'yes'
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.mouse = 'a'
opt.clipboard = 'unnamedplus'

opt.updatetime = 200
-- 16 mappings are both a complete mapping and a prefix (e.g. `;l` and `;lu`),
-- so every use of the short form waits timeoutlen for a possible longer match.
-- 250ms keeps that imperceptible; which-key's own popup delay is 100ms.
opt.timeoutlen = 250
opt.ttimeoutlen = 20
opt.redrawtime = 1500

opt.laststatus = 3
opt.showmode = false
opt.splitkeep = 'screen'
