local group = vim.api.nvim_create_augroup('config.autocmds', {})

---@param event string|string[]
---@param opts vim.api.keyset.create_autocmd
local function autocmd(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Wipe the empty unnamed buffer once nothing displays it.
autocmd('BufHidden', {
  callback = function(args)
    local buf = args.buf
    local is_empty = vim.api.nvim_buf_get_name(buf) == ''
      and vim.bo[buf].buftype == ''
      and not vim.bo[buf].modified
      and vim.api.nvim_buf_line_count(buf) == 1
      and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ''
    if is_empty then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) and vim.fn.bufwinid(buf) == -1 then
          vim.api.nvim_buf_delete(buf, {})
        end
      end)
    end
  end,
})

-- Restore the last cursor position.
autocmd('BufReadPost', {
  callback = function(args)
    if vim.bo[args.buf].filetype == 'gitcommit' then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Equalize splits in every tab page, then return to the current one (:tabdo ends on the last).
autocmd('VimResized', {
  callback = function()
    local tab = vim.api.nvim_get_current_tabpage()
    vim.cmd.tabdo('wincmd =')
    vim.api.nvim_set_current_tabpage(tab)
  end,
})

autocmd('CmdlineChanged', {
  pattern = { ':', '/', '?' },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

local indents = {} ---@type table<string, integer>
for filetype, language in pairs(require('config.languages').filetypes) do
  indents[filetype] = language.indent
end

autocmd('FileType', {
  pattern = vim.tbl_keys(indents),
  callback = function(args)
    local width = indents[args.match]
    vim.bo[args.buf].shiftwidth = width
    vim.bo[args.buf].tabstop = width
  end,
})

-- Tree-sitter highlighting and folds for every filetype with an installed parser.
autocmd('FileType', {
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then
      return
    end
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  end,
})

-- Autosave.
autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost', 'BufLeave' }, {
  callback = function(args)
    local buf = args.buf
    local bo = vim.bo[buf]
    if
      bo.modified
      and bo.modifiable
      and not bo.readonly
      and bo.buftype == ''
      and vim.api.nvim_buf_get_name(buf) ~= ''
    then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd('silent! lockmarks update')
      end)
    end
  end,
})

---@param win integer
local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ''
end

---@return vim.api.keyset.win_config
local function centered()
  local columns, lines = vim.o.columns, vim.o.lines
  local width, height = math.floor(columns * 0.8), math.floor(lines * 0.8)
  return {
    relative = 'editor',
    width = width,
    height = height,
    col = math.floor((columns - width) / 2),
    row = math.floor((lines - height) / 2),
  }
end

---@return vim.api.keyset.win_config
local function right_panel()
  local width = 40
  return {
    relative = 'editor',
    width = width,
    height = vim.o.lines - vim.o.cmdheight - 4,
    col = vim.o.columns - width,
    row = 1,
  }
end

local float_layouts = {
  help = centered,
  qf = centered,
  man = centered,
  ['nvim-undotree'] = right_panel,
}

---@param win integer
---@param layout fun(): vim.api.keyset.win_config
local function to_float(win, layout)
  local tab_wins = vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(win))
  local regular = vim.tbl_filter(function(w)
    return not is_float(w)
  end, tab_wins)
  if is_float(win) or #regular == 1 then
    return
  end
  vim.api.nvim_win_set_config(win, layout())
end

autocmd({ 'BufWinEnter', 'FileType' }, {
  callback = function(args)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(args.buf) then
        return
      end
      local layout = float_layouts[vim.bo[args.buf].filetype]
      if not layout then
        return
      end
      for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
        to_float(win, layout)
      end
    end)
  end,
})
