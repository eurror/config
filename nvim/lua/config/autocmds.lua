local group = vim.api.nvim_create_augroup('config.autocmds')

---@param event string|string[]
---@param opts vim.api.keyset.create_autocmd
local function autocmd(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

autocmd({ 'TextYankPost', 'TextPutPost' }, {
  callback = function()
    vim.hl.hl_op()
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
          vim.api.nvim_buf_delete(buf)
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

local indents = require('config.languages').by_filetype('indent')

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
    -- A string, not the Lua function: :mksession (and so :restart) cannot save a function.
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
