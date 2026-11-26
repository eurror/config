local bl = require('bufferline')
require('bufferline').setup({
  options = {
    style_preset = bl.style_preset.default,
    diagnostics = 'nvim_lsp',
  },
})
