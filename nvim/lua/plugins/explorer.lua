---@param directory string
local function grep_in_directory(directory)
  require('fff').live_grep({ cwd = directory, title = 'Grep in ' .. directory })
end

---@param paths string[]
---@return string
local function common_directory(paths)
  local common = vim.fs.dirname(paths[1])
  for _, path in ipairs(paths) do
    while not vim.fs.relpath(common, path) do
      common = vim.fs.dirname(common)
    end
  end
  return common
end

---@param paths string[]
local function grep_in_files(paths)
  local directory = common_directory(paths)
  local names = vim.tbl_map(function(path)
    return vim.fs.relpath(directory, path)
  end, paths)
  require('fff').live_grep({
    cwd = directory,
    title = ('Grep in %d files'):format(#names),
    query = '{' .. table.concat(names, ',') .. '} ',
  })
end

return {
  {
    src = 'nvim-neo-tree/neo-tree.nvim',
    -- Not deferred: neo-tree is lazy by design (setup() only stores the config;
    -- its plugin/ script hijacks directory buffers on demand).
    lazy = false,
    deps = { 'nvim-lua/plenary.nvim', 'MunifTanjim/nui.nvim', 'nvim-tree/nvim-web-devicons' },
    init = function()
      -- neo-tree opens directories: keep netrw and the built-in |dir| browser out of its way.
      vim.g.loaded_netrwPlugin = 1
      vim.g.loaded_nvim_dir_plugin = 1
      vim.keymap.set('n', '<leader>e', function()
        local file = vim.api.nvim_buf_get_name(0)
        require('neo-tree.command').execute({
          toggle = true,
          source = 'last',
          position = 'float',
          dir = vim.uv.cwd(),
          reveal_file = (file ~= '' and vim.uv.fs_stat(file)) and file or nil,
        })
      end, { desc = 'File explorer' })
    end,
    config = function()
      require('neo-tree').setup({
        sources = { 'filesystem', 'buffers', 'git_status', 'document_symbols' },
        source_selector = {
          winbar = true,
          truncation_character = '..',
          sources = {
            { source = 'filesystem' },
            { source = 'buffers' },
            { source = 'git_status' },
            { source = 'document_symbols' },
          },
        },
        document_symbols = {
          follow_cursor = true,
        },
        filesystem = {
          hijack_netrw_behavior = 'open_default',
          group_empty_dirs = true,
          scan_mode = 'deep',
          filtered_items = {
            hide_dotfiles = false,
          },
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
                  table.insert(files, node.path)
                end
              end
              if #files > 0 then
                grep_in_files(files)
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
        window = {
          popup = {
            size = { height = '80%', width = '80%' },
          },
        },
      })
    end,
  },
  {
    src = 'antosha417/nvim-lsp-file-operations',
    lazy = false,
    deps = { 'nvim-neo-tree/neo-tree.nvim' },
    config = function()
      local operations = require('lsp-file-operations')
      operations.setup({ auto_save = true })
      vim.lsp.config('*', { capabilities = operations.default_capabilities() })
    end,
  },
  {
    -- Loaded by the grep commands above. Deferring it also defers the file
    -- indexing its plugin/ script would otherwise start on every UIEnter.
    src = 'dmtrKovalenko/fff',
    build = function()
      require('fff.download').download_or_build_binary()
    end,
  },
  {
    src = 'mikavilpas/yazi.nvim',
    version = vim.version.range('*'),
    deps = { 'nvim-lua/plenary.nvim' },
    cmd = 'Yazi',
  },
}
