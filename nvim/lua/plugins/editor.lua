return {
  {
    src = 'nvim-mini/mini.pairs',
    event = 'User VeryLazy',
    config = function()
      require('mini.pairs').setup({ modes = { insert = true, command = true, terminal = true } })
    end,
  },
  {
    src = 'windwp/nvim-ts-autotag',
    -- Before the first FileType, so its FileType autocommand attaches to every buffer.
    event = { 'BufReadPre', 'BufNewFile' },
    config = function()
      require('nvim-ts-autotag').setup({
        opts = {
          enable_close = true,
          enable_rename = true,
          enable_close_on_slash = true,
        },
      })
    end,
  },
  {
    -- Optional package shipped with Nvim.
    name = 'nvim.undotree',
    cmd = 'Undotree',
    init = function()
      vim.keymap.set('n', '<leader>u', '<Cmd>Undotree<CR>', { desc = 'Undotree' })
    end,
  },
}
