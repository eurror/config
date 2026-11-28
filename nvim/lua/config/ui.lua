require('vscode').setup({})
vim.cmd.colorscheme('vscode')

local icons = require('mini.icons')
icons.setup()
icons.mock_nvim_web_devicons()

local clue = require('mini.clue')
clue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    { mode = 'i', keys = '<C-x>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'n', keys = '<C-w>' },
    { mode = { 'n', 'x' }, keys = 'z' },
  },
  clues = {
    { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+Git' },
    { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
    clue.gen_clues.square_brackets(),
    clue.gen_clues.builtin_completion(),
    clue.gen_clues.g(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
    clue.gen_clues.windows(),
    clue.gen_clues.z(),
  },
  window = { delay = 300 },
})

local bufferline = require('bufferline')
bufferline.setup({
  options = {
    style_preset = bufferline.style_preset.default,
    diagnostics = 'nvim_lsp',
  },
})
