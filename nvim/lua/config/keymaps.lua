local map = vim.keymap.set

local function fzf(picker)
  return function()
    require('fzf-lua')[picker]()
  end
end

map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('x', 'R', 'P', { desc = 'Replace selection keeping register' })
map({ 'n', 'i', 'x' }, '<A-CR>', '<Esc>o', { desc = 'Open line below' })
map('n', '<leader>u', '<Cmd>Undotree<CR>', { desc = 'Undotree' })
map({ 'n', 'x' }, '<leader>=', function()
  require('conform').format({ async = true })
end, { desc = 'Format' })

map('n', '<leader>e', function()
  local file = vim.api.nvim_buf_get_name(0)
  require('neo-tree.command').execute({
    toggle = true,
    position = 'float',
    dir = vim.uv.cwd(),
    reveal_file = (file ~= '' and vim.uv.fs_stat(file)) and file or nil,
  })
end, { desc = 'File explorer' })
map('n', '<leader>ff', fzf('files'), { desc = 'Files' })
map('n', '<leader>fF', function()
  require('fzf-lua').files({ cwd = vim.fn.expand('%:p:h') })
end, { desc = 'Files in buffer directory' })
map('n', '<leader>/', fzf('live_grep'), { desc = 'Grep' })
map('n', '<leader>fb', fzf('buffers'), { desc = 'Buffers' })
map('n', '<leader>s', fzf('lsp_document_symbols'), { desc = 'Document symbols' })
map('n', '<leader>S', fzf('lsp_live_workspace_symbols'), { desc = 'Workspace symbols' })
map('n', '<leader>d', fzf('diagnostics_document'), { desc = 'Diagnostics' })
map('n', '<leader>D', fzf('diagnostics_workspace'), { desc = 'Workspace diagnostics' })
map('n', '<leader>j', fzf('jumps'), { desc = 'Jumplist' })
map('n', "<leader>'", fzf('resume'), { desc = 'Resume last picker' })
map('n', '<leader>?', fzf('keymaps'), { desc = 'Keymaps' })
map('n', '<leader>h', fzf('helptags'), { desc = 'Help' })

map('n', '<leader>gg', function()
  require('config.terminal').lazygit()
end, { desc = 'Lazygit' })
map('n', '<leader>gc', fzf('git_status'), { desc = 'Changed files' })
map('n', '<leader>gh', fzf('git_bcommits'), { desc = 'File history' })
map('n', '<leader>gl', fzf('git_commits'), { desc = 'Repository log' })

map('n', '<leader>th', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = 'Inlay hints' })
map('n', '<leader>tw', function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Wrap' })
map('n', '<leader>ts', function()
  vim.wo.spell = not vim.wo.spell
end, { desc = 'Spell' })
map('n', '<leader>td', function()
  local lines = not vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = lines, virtual_text = not lines })
end, { desc = 'Diagnostic lines' })

map({ 'n', 't' }, '<C-`>', function()
  require('config.terminal').toggle()
end, { desc = 'Terminal' })
