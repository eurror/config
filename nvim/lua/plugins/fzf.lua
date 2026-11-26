local fzf = require('fzf-lua')

fzf.setup({
  defaults = { file_icons = 'mini' },
})

fzf.register_ui_select()
