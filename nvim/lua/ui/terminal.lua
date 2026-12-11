--- A command running in a floating terminal. Toggling hides the window and
--- keeps the job alive; the buffer is wiped when the job exits.
---@class Terminal
---@field cmd string[]
---@field layout ui.float.Layout
---@field buf integer
---@field win integer
local Terminal = {}
Terminal.__index = Terminal

---@param cmd string[]
---@param layout? ui.float.Layout Default: almost the whole editor.
---@return Terminal
function Terminal.new(cmd, layout)
  return setmetatable({
    cmd = cmd,
    layout = layout or require('ui.float').centered(0.99),
    buf = -1,
    win = -1,
  }, Terminal)
end

function Terminal:open()
  self.win = vim.api.nvim_open_win(self.buf, true, self.layout())
  vim.cmd.startinsert()
end

function Terminal:spawn()
  local buf = vim.api.nvim_create_buf(false, true)
  self.buf = buf
  self:open()
  vim.fn.jobstart(self.cmd, {
    term = true,
    on_exit = vim.schedule_wrap(function()
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.api.nvim_win_close(win, true)
      end
      vim.api.nvim_buf_delete(buf, { force = true })
    end),
  })
end

function Terminal:toggle()
  if vim.api.nvim_win_is_valid(self.win) then
    vim.api.nvim_win_hide(self.win)
  elseif vim.api.nvim_buf_is_valid(self.buf) then
    self:open()
  else
    self:spawn()
  end
end

return Terminal
