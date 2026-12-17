--- Multicursor on matches. Matching is exact: case-sensitive (ignores 'ignorecase'), literal (no regex),
--- and selections spanning several lines work.
---   Normal  s    Ctrl+D on a word: cursor at the word, jump to its next whole-word match.
---   Visual  s    Ctrl+D on a selection: cursor for the selection, select the next match.
---   Visual  S    Ctrl+Shift+L: a cursor on every match of the selection.
---   Normal  q=n  Skip a match.

local map = vim.keymap.set
local ns = vim.api.nvim_create_namespace('nvim.multicursor')

-- Move the primary cursor onto an extra cursor's position, removing that extra cursor
---@param lnum integer
---@param col integer
local function take_primary(lnum, col)
  vim.api.nvim_win_set_cursor(0, { lnum, col })
  for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(0, ns, { lnum - 1, col }, { lnum - 1, col }, {})) do
    vim.api.nvim_buf_del_extmark(0, ns, mark[1])
  end
end

-- Set the search pattern to the exact selected text. Returns selection start, end, pattern.
---@return integer[], integer[], string
local function select_pattern()
  local s, e = vim.fn.getpos('v'), vim.fn.getpos('.')
  if s[2] > e[2] or (s[2] == e[2] and s[3] > e[3]) then
    s, e = e, s
  end
  local text = vim.fn.getregion(s, e, { type = vim.fn.mode() })
  local escaped = vim.tbl_map(function(line)
    return vim.fn.escape(line, [[\]])
  end, text)
  vim.fn.setreg('/', [[\V\C]] .. table.concat(escaped, [[\n]]))
  vim.bo.follow = false
  return s, e, vim.fn.getreg('/')
end

---@param lnum integer
---@param col integer
local function select_match_at_cursors(lnum, col)
  take_primary(lnum, col)
  vim.cmd('normal! gn\27') -- the primary's own `gv` area is its match
  vim.bo.follow = true
  -- Sent as if typed, so it repeats at every cursor and each one reselects its match.
  vim.api.nvim_feedkeys('gv', 'n', false)
end

map('n', 's', function()
  local word = vim.fn.expand('<cword>')
  if word == '' then
    return
  end
  vim.bo.follow = false -- off during the jump, so only the primary moves
  local pos = vim.fn.searchpos([[\<]], 'bcn', vim.fn.line('.'))
  vim.api.nvim_buf_set_extmark(0, ns, pos[1] - 1, pos[2] - 1, {})
  -- like `*`, but exact case regardless of 'ignorecase'
  vim.fn.setreg('/', [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]])
  vim.v.searchforward = 1
  vim.cmd('normal! n')
  -- wrapped around onto an existing cursor: the primary takes its place
  local lnum, col = unpack(vim.api.nvim_win_get_cursor(0))
  take_primary(lnum, col)
  vim.bo.follow = true
end, { desc = 'Multicursor: add cursor and go to next match' })

-- Cursors are placed with the native `zq` operator (not the extmark API), because only
-- `zq` gives each cursor its own selection. Placing cursors through the API can't do that
-- yet (neovim/neovim#42258).
map('x', 's', function()
  local s, e, pat = select_pattern()
  vim.api.nvim_win_set_cursor(0, { e[2], e[3] - 1 })
  local m = vim.fn.searchpos(pat, 'W')
  if m[1] == 0 then -- no further match: keep the selection as it was
    vim.cmd('normal! \27gv')
    vim.bo.follow = true
    return
  end
  local me = vim.fn.searchpos(pat, 'cenW')
  -- run zq over the range from the first selection to the end of the new match
  vim.cmd('normal! \27')
  vim.api.nvim_buf_set_mark(0, '<', s[2], s[3] - 1, {})
  vim.api.nvim_buf_set_mark(0, '>', me[1], me[2] - 1, {})
  vim.cmd('normal! gvzqgn')
  select_match_at_cursors(m[1], m[2] - 1)
end, { desc = 'Multicursor: add cursor and go to next match of selection' })

map('x', 'S', function()
  local s = select_pattern()
  vim.cmd('normal! \27')
  local view = vim.fn.winsaveview()
  vim.cmd('normal! ggVGzqgn')
  vim.fn.winrestview(view)
  select_match_at_cursors(s[2], s[3] - 1)
end, { desc = 'Multicursor: add cursor at every match of selection' })
