vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('vim._core.ui2').enable()

require('config.options')
require('config.autocmds')
require('config.keymaps')
require('config.lsp')
require('config.match-next')
require('ui.statusline').setup()

local float = require('ui.float')
local centered = float.centered(0.8)
float.setup({
  help = centered,
  qf = centered,
  man = centered,
  ['nvim-undotree'] = float.right_panel(40),
})

-- Every file in lua/plugins/ returns a spec or a list of specs (see lua/core/pack.lua).
require('core.pack').setup('plugins')
