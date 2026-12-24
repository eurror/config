return {
  src = 'alex-popov-tech/store.nvim',
  deps = {
    {
      src = 'OXY2DEV/markview.nvim',
      config = function()
        require('markview').setup({})
      end,
    },
    {
      src = '3rd/image.nvim',
      config = function()
        require('image').setup({
          processor = 'magick_cli',
          integrations = { markdown = { enabled = false } },
        })
      end,
    },
  },
  cmd = 'Store',
  config = function()
    require('store').setup({ layout = 'tab' })
  end,
}
