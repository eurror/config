--- Editor keymaps. Plugin keymaps live in their spec's `init`, next to the plugin.

local map = vim.keymap.set

map('n', '<Esc>', '<Cmd>nohlsearch<CR>')
map('x', 'R', 'P', { desc = 'Replace selection keeping register' })
map({ 'n', 'i', 'x' }, '<A-CR>', '<Esc>o', { desc = 'Open line below' })

map('n', '<A-Down>', '<Cmd>move .+1<CR>==', { desc = 'Move line down' })
map('n', '<A-Up>', '<Cmd>move .-2<CR>==', { desc = 'Move line up' })
map('i', '<A-Down>', '<Esc><Cmd>move .+1<CR>==gi', { desc = 'Move line down' })
map('i', '<A-Up>', '<Esc><Cmd>move .-2<CR>==gi', { desc = 'Move line up' })
map('x', '<A-Down>', ":move '>+1<CR>gv=gv", { desc = 'Move selection down' })
map('x', '<A-Up>', ":move '<-2<CR>gv=gv", { desc = 'Move selection up' })

map('i', '<Tab>', function()
  if vim.fn.pumvisible() == 1 then
    return vim.fn.complete_info({ 'selected' }).selected == -1 and '<C-n><C-y>' or '<C-y>'
  end
  if vim.snippet.active({ direction = 1 }) then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  end
  return '<Tab>'
end, { expr = true, desc = 'Accept completion' })

local Terminal = require('ui.terminal')
local shell = Terminal.new({ vim.o.shell, '-i' })
local lazygit = Terminal.new({ 'lazygit' })

map({ 'n', 't' }, '<C-`>', function()
  shell:toggle()
end, { desc = 'Terminal' })
map('n', '<leader>gg', function()
  lazygit:toggle()
end, { desc = 'Lazygit' })

---@param name string
local function toggle_window_option(name)
  return function()
    vim.wo[name] = not vim.wo[name]
  end
end

map('n', '<leader>tw', toggle_window_option('wrap'), { desc = 'Wrap' })
map('n', '<leader>ts', toggle_window_option('spell'), { desc = 'Spell' })
map('n', '<leader>th', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = 'Inlay hints' })
map('n', '<leader>td', function()
  local lines = not vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = lines, virtual_text = not lines })
end, { desc = 'Diagnostic lines' })
