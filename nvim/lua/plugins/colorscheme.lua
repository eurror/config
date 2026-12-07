return {
  {
    src = 'Mofiqul/vscode.nvim',
    lazy = false,
    config = function()
      local black = '#000000'
      -- Palette keys were renamed upstream (vscBack → d_black_10, …) after the locked revision.
      require('vscode').setup({
        color_overrides = {
          vscBack = black,
          vscPopupBack = black,
          vscSearch = black,
          vscFoldBackground = black,
        },
      })
      vim.cmd.colorscheme('vscode')
    end,
  },
  -- `:colorscheme catppuccin` finds colors/ in the optional package, which then
  -- requires the module and loads the plugin. Until then its after/queries stay
  -- off 'runtimepath' and out of the active colorscheme's highlighting.
  { src = 'catppuccin/nvim', name = 'catppuccin' },
}
