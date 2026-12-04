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

require('neo-tree').setup({
  filesystem = {
    hijack_netrw_behavior = 'open_default',
    commands = {
      grep = function(state)
        local node = state.tree:get_node()
        if node ~= nil then
          grep_in_directory(node.type == 'directory' and node.path or vim.fs.dirname(node.path))
        end
      end,
      grep_visual = function(_, selected_nodes)
        local files = {}
        for _, node in ipairs(selected_nodes) do
          if node.type == 'file' then
            files[#files + 1] = node.path
          end
        end
        if #files > 0 then
          grep_in_selected_files(files)
        end
      end,
    },
    window = {
      position = 'float',
      mappings = {
        ['<C-g>'] = 'grep',
      },
    },
  },
})
