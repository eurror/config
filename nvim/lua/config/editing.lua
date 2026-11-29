require('mini.pairs').setup({ modes = { insert = true, command=true, terminal=true } })

require('nvim-ts-autotag').setup({
  opts = {
    enable_close = true,
    enable_rename = true,
    enable_close_on_slash = true,
  },
})
