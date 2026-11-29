local fzf = require('fzf-lua')
fzf.setup({
  defaults = { file_icons = 'devicons' },
})
fzf.register_ui_select()

local function grep_in_directory(directory)
  require('fff').live_grep({ cwd = directory, title = 'Grep in ' .. directory })
end

local function grep_in_selected_files(selected_files)
  local directory = vim.fs.dirname(selected_files[1].filename)
  local names = vim.tbl_map(function(file)
    return file:make_relative(directory)
  end, selected_files)
  require('fff').live_grep({
    cwd = directory,
    title = ('Grep in %d files'):format(#names),
    query = '{' .. table.concat(names, ',') .. '} ',
  })
end

vim.g.loaded_netrwPlugin = 1

vim.api.nvim_create_autocmd('UIEnter', {
  group = vim.api.nvim_create_augroup('config.navigation', { clear = true }),
  once = true,
  callback = function()
    require('yazi').setup({
      open_for_directories = true,
      integrations = {
        grep_in_directory = grep_in_directory,
        grep_in_selected_files = grep_in_selected_files,
      },
    })
  end,
})
