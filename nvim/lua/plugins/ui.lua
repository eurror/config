return {
  {
    src = 'nvim-mini/mini.clue',
    event = 'User VeryLazy',
    config = function()
      local clue = require('mini.clue')
      clue.setup({
        triggers = {
          { mode = { 'n', 'x' }, keys = '<Leader>' },
          { mode = { 'n', 'x' }, keys = '[' },
          { mode = { 'n', 'x' }, keys = ']' },
          { mode = 'i', keys = '<C-x>' },
          { mode = { 'n', 'x' }, keys = 'g' },
          { mode = { 'n', 'x' }, keys = "'" },
          { mode = { 'n', 'x' }, keys = '`' },
          { mode = { 'n', 'x' }, keys = '"' },
          { mode = { 'i', 'c' }, keys = '<C-r>' },
          { mode = 'n', keys = '<C-w>' },
          { mode = { 'n', 'x' }, keys = 'z' },
          { mode = { 'o', 'x' }, keys = 'i' },
          { mode = { 'o', 'x' }, keys = 'a' },
        },
        clues = {
          { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+Git' },
          { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
          { mode = { 'n', 'x' }, keys = '<Leader>f', desc = '+Find' },
          { mode = { 'n', 'x' }, keys = '<Leader>b', desc = '+Debug' },
          { mode = 'n', keys = '<Leader>r', desc = '+Run tests' },
          { mode = 'n', keys = '<Leader>q', desc = '+Session' },
          clue.gen_clues.square_brackets(),
          clue.gen_clues.builtin_completion(),
          clue.gen_clues.g(),
          clue.gen_clues.marks(),
          clue.gen_clues.registers(),
          clue.gen_clues.windows({ submode_resize = true }),
          clue.gen_clues.z(),
        },
        window = { delay = 0, width = 'auto' },
      })
    end,
  },
  {
    src = 'akinsho/bufferline.nvim',
    deps = { 'nvim-tree/nvim-web-devicons' },
    event = 'User VeryLazy',
    init = function()
      -- Reserve the tabline row from the first frame: no layout shift when bufferline takes it over.
      vim.o.showtabline = 2
    end,
    config = function()
      require('bufferline').setup({
        options = {
          diagnostics = 'nvim_lsp',
        },
      })
    end,
  },
}
