return {
  src = 'stevearc/conform.nvim',
  cmd = 'ConformInfo',
  init = function()
    -- Both load conform on first use.
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    vim.keymap.set({ 'n', 'x' }, '<leader>=', function()
      require('conform').format({ async = true })
    end, { desc = 'Format' })
  end,
  config = function()
    local formatters_by_ft = {}
    for filetype, language in pairs(require('config.languages').filetypes) do
      formatters_by_ft[filetype] = language.format
    end
    require('conform').setup({
      formatters_by_ft = formatters_by_ft,
      formatters = {
        ktfmt = { prepend_args = { '--google-style' } },
      },
      default_format_opts = { lsp_format = 'fallback' },
    })
  end,
}
