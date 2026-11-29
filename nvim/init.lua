vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('vim._core.ui2').enable({})

require('config.options')
require('config.autocmds')
require('config.plugins')
require('config.ui')
require('config.statusline')
require('config.navigation')
require('config.git')
require('config.treesitter')
require('config.editing')
require('config.lsp')
require('config.formatting')
require('config.keymaps')
