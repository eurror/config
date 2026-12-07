vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('vim._core.ui2').enable({})

require('config.options')
require('config.autocmds')
require('config.keymaps')
require('config.lsp')
require('ui.statusline').setup()

-- Every file in lua/plugins/ returns a spec or a list of specs (see lua/core/pack.lua).
require('core.pack').setup('plugins')
