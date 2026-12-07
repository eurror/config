---@param name string fzf-lua picker
---@param opts? fun(): table Options, computed when the picker opens.
local function pick(name, opts)
  return function()
    require('fzf-lua')[name](opts and opts())
  end
end

return {
  src = 'ibhagwan/fzf-lua',
  deps = { 'nvim-tree/nvim-web-devicons' },
  cmd = 'FzfLua',
  init = function()
    -- The first vim.ui.select() loads fzf-lua, whose config registers its own.
    local select = vim.ui.select
    vim.ui.select = function(...)
      vim.ui.select = select
      require('fzf-lua')
      return vim.ui.select(...)
    end

    -- Route LSP lists, including the default gr*/gO mappings, through fzf-lua.
    local lsp_pickers = {
      references = 'lsp_references',
      definition = 'lsp_definitions',
      declaration = 'lsp_declarations',
      type_definition = 'lsp_typedefs',
      implementation = 'lsp_implementations',
      document_symbol = 'lsp_document_symbols',
      workspace_symbol = 'lsp_live_workspace_symbols',
      incoming_calls = 'lsp_incoming_calls',
      outgoing_calls = 'lsp_outgoing_calls',
    }
    for method, picker in pairs(lsp_pickers) do
      vim.lsp.buf[method] = pick(picker)
    end
    vim.lsp.buf.typehierarchy = function(kind)
      require('fzf-lua')[kind == 'subtypes' and 'lsp_type_sub' or 'lsp_type_super']()
    end

    local map = vim.keymap.set
    map('n', '<leader>ff', pick('files'), { desc = 'Files' })
    map(
      'n',
      '<leader>fF',
      pick('files', function()
        return { cwd = vim.fn.expand('%:p:h') }
      end),
      { desc = 'Files in buffer directory' }
    )
    map('n', '<leader>/', pick('live_grep'), { desc = 'Grep' })
    map('n', '<leader>fb', pick('buffers'), { desc = 'Buffers' })
    map('n', '<leader>s', pick('lsp_document_symbols'), { desc = 'Document symbols' })
    map('n', '<leader>S', pick('lsp_live_workspace_symbols'), { desc = 'Workspace symbols' })
    map('n', '<leader>d', pick('diagnostics_document'), { desc = 'Diagnostics' })
    map('n', '<leader>D', pick('diagnostics_workspace'), { desc = 'Workspace diagnostics' })
    map('n', '<leader>j', pick('jumps'), { desc = 'Jumplist' })
    map('n', "<leader>'", pick('resume'), { desc = 'Resume last picker' })
    map('n', '<leader>?', pick('keymaps'), { desc = 'Keymaps' })
    map('n', '<leader>h', pick('helptags'), { desc = 'Help' })
    map('n', '<leader>gc', pick('git_status'), { desc = 'Changed files' })
    map('n', '<leader>gh', pick('git_bcommits'), { desc = 'File history' })
    map('n', '<leader>gl', pick('git_commits'), { desc = 'Repository log' })
  end,
  config = function()
    local fzf = require('fzf-lua')
    fzf.setup({
      defaults = { file_icons = 'devicons' },
      winopts = {
        width = 1,
        height = 1,
        col = 0.1,
      },
    })
    fzf.register_ui_select()
  end,
}
