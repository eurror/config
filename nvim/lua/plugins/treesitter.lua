return {
  {
    src = 'nvim-treesitter/nvim-treesitter',
    version = 'main',
    -- Not deferred: its plugin/ scripts map filetypes to parsers (typescriptreact → tsx,
    -- jsonc → json, …) and register query predicates that highlighting needs from the first buffer.
    lazy = false,
    build = function()
      require('nvim-treesitter').update()
    end,
    config = function()
      require('core.pack').on_very_lazy(function()
        -- Asynchronous; a no-op for parsers already installed.
        require('nvim-treesitter').install(require('config.languages').parsers)
      end)
    end,
  },
  {
    src = 'nvim-treesitter/nvim-treesitter-context',
    event = 'User VeryLazy',
    init = function()
      vim.keymap.set('n', '<leader>tc', function()
        require('treesitter-context').toggle()
      end, { desc = 'Sticky context' })
    end,
    config = function()
      require('treesitter-context').setup({ max_lines = 4 })
    end,
  },
}
