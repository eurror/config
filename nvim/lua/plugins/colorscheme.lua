return {
  {
    src = 'eurror/vscode-black-modern.nvim',
    lazy = false,
    config = function()
      require('black-modern').setup({
        effects = {
          glow = false,
          gradient = true,
        },
      })
      vim.cmd.colorscheme('christmas-night')
    end,
  },
}
