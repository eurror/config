return {
  {
    src = 'eurror/vscode-black-modern.nvim',
    lazy = false,
    config = function()
      require('black-modern').setup({})
      vim.cmd.colorscheme('vscode-black')
    end,
  },
}
