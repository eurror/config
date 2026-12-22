return {
  src = 'kristijanhusak/vim-dadbod-ui',
  deps = { 'tpope/vim-dadbod' },
  cmd = { 'DBUI', 'DBUIToggle', 'DBUIAddConnection', 'DBUIFindBuffer' },
  init = function()
    vim.g.db_ui_use_nerd_fonts = 1
    vim.g.db_ui_execute_on_save = 0
    vim.keymap.set('n', '<leader>tb', '<Cmd>DBUIToggle<CR>', { desc = 'Database' })
  end,
}
