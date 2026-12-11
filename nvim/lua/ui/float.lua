--- Floating window geometry, and moving windows of chosen filetypes into floats.

local M = {}

--- Computes a window config at the moment the window is placed, so it follows the editor size.
---@alias ui.float.Layout fun(): vim.api.keyset.win_config

---@param ratio number Fraction of the editor size, in both dimensions.
---@return ui.float.Layout
function M.centered(ratio)
  return function()
    local columns, lines = vim.o.columns, vim.o.lines
    local width, height = math.floor(columns * ratio), math.floor(lines * ratio)
    return {
      relative = 'editor',
      width = width,
      height = height,
      col = math.floor((columns - width) / 2),
      row = math.floor((lines - height) / 2),
    }
  end
end

---@param width integer
---@return ui.float.Layout
function M.right_panel(width)
  return function()
    return {
      relative = 'editor',
      width = width,
      height = vim.o.lines - vim.o.cmdheight - 4,
      col = vim.o.columns - width,
      row = 1,
    }
  end
end

---@param win integer
---@return boolean
function M.is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ''
end

--- Leaves the last regular window of a tab page in place: floating it would empty the layout.
---@param win integer
---@param layout ui.float.Layout
local function to_float(win, layout)
  if M.is_float(win) then
    return
  end
  local tab_wins = vim.api.nvim_tabpage_list_wins(vim.api.nvim_win_get_tabpage(win))
  local regular = vim.tbl_filter(function(w)
    return not M.is_float(w)
  end, tab_wins)
  if #regular > 1 then
    vim.api.nvim_win_set_config(win, layout())
  end
end

--- Shows buffers of the given filetypes in floating windows.
---@param layouts table<string, ui.float.Layout> Filetype → layout.
function M.setup(layouts)
  vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
    group = vim.api.nvim_create_augroup('ui.float'),
    callback = function(args)
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(args.buf) then
          return
        end
        local layout = layouts[vim.bo[args.buf].filetype]
        if not layout then
          return
        end
        for _, win in ipairs(vim.fn.win_findbuf(args.buf)) do
          to_float(win, layout)
        end
      end)
    end,
  })
end

return M
