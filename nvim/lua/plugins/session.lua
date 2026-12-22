---@return string
local function session_name()
  return (vim.fn.getcwd():gsub('[/\\:]', '__'))
end

return {
  src = 'nvim-mini/mini.sessions',
  init = function()
    vim.keymap.set('n', '<leader>qs', function()
      require('mini.sessions').write(session_name())
    end, { desc = 'Save project session' })
    vim.keymap.set('n', '<leader>qr', function()
      require('mini.sessions').read(session_name())
    end, { desc = 'Restore project session' })
    vim.keymap.set('n', '<leader>qq', function()
      require('mini.sessions').select()
    end, { desc = 'Choose session' })
  end,
  config = function()
    local directory = vim.fs.joinpath(vim.fn.stdpath('state'), 'sessions')
    vim.fn.mkdir(directory, 'p')
    require('mini.sessions').setup({ directory = directory, file = '' })
  end,
}
