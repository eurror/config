return {
  src = 'stevearc/conform.nvim',
  cmd = 'ConformInfo',
  init = function()
    -- Both load conform on first use.
    vim.o.formatexpr = function()
      return require('conform').formatexpr()
    end
    vim.keymap.set({ 'n', 'x' }, '<leader>=', function()
      require('conform').format({ async = true })
    end, { desc = 'Format' })
  end,
  config = function()
    require('conform').setup({
      formatters_by_ft = require('config.languages').by_filetype('format'),
      formatters = {
        ktfmt = { prepend_args = { '--google-style' } },
      },
      default_format_opts = { lsp_format = 'fallback' },
    })
  end,
}
