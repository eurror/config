--- A command running in a floating terminal. Toggling hides the window and
--- keeps the job alive; the buffer is wiped when the job exits.
---@class Terminal
---@field cmd string[]
---@field buf integer
---@field win integer
local Terminal = {}
Terminal.__index = Terminal

---@param cmd string[]
---@return Terminal
function Terminal.new(cmd)
  return setmetatable({ cmd = cmd, buf = -1, win = -1 }, Terminal)
end

function Terminal:open()
  local columns, lines = vim.o.columns, vim.o.lines
  local width, height = math.floor(columns * 0.99), math.floor(lines * 0.99)
  self.win = vim.api.nvim_open_win(self.buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = math.floor((columns - width) / 2),
    row = math.floor((lines - height) / 2),
  })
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
