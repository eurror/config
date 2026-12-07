--- Statusline and mode-coloured cursor.
---
--- Mode colours come from standard highlight groups, so they follow whichever
--- colorscheme is active instead of depending on one colorscheme's palette.

local M = {}

--- Mode kind → highlight group whose foreground colours it.
local colors = {
  Normal = 'Directory',
  Insert = 'DiagnosticOk',
  Visual = 'Statement',
  Replace = 'DiagnosticError',
  Command = 'Special',
  Terminal = 'Number',
}

--- First character of |mode()| → label and kind.
local modes = {
  n = { 'NORMAL', 'Normal' },
  i = { 'INSERT', 'Insert' },
  v = { 'VISUAL', 'Visual' },
  V = { 'V-LINE', 'Visual' },
  ['\22'] = { 'V-BLOCK', 'Visual' },
  s = { 'SELECT', 'Visual' },
  S = { 'S-LINE', 'Visual' },
  ['\19'] = { 'S-BLOCK', 'Visual' },
  R = { 'REPLACE', 'Replace' },
  c = { 'COMMAND', 'Command' },
  t = { 'TERMINAL', 'Terminal' },
}

---@param name string
local function hl(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function set_highlights()
  local background = hl('Normal').bg
  for kind, group in pairs(colors) do
    local color = hl(group).fg
    vim.api.nvim_set_hl(0, 'Mode' .. kind, { fg = background, bg = color, bold = true })
    vim.api.nvim_set_hl(0, 'Mode' .. kind .. 'Cursor', { bg = color })
  end
end

---@param parts string[]
---@param separator string
local function join(parts, separator)
  return table.concat(
    vim.tbl_filter(function(part)
      return part ~= ''
    end, parts),
    separator
  )
end

local function mode()
  local current = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
  return '%#Mode' .. current[2] .. '# ' .. current[1] .. ' %*'
end

local function recording()
  local register = vim.fn.reg_recording()
  return register ~= '' and '@' .. register or ''
end

-- Buffer variables set by gitsigns: no dependency on the plugin itself.
local function git()
  local head = vim.b.gitsigns_head
  if not head or head == '' then
    return ''
  end
  return join({ '\u{e0a0} ' .. head, vim.b.gitsigns_status or '' }, ' ')
end

local devicons ---@type table|false|nil Resolved on first use; `false` when not installed.

local function filetype()
  local ft = vim.bo.filetype
  if ft == '' then
    return ''
  end
  if devicons == nil then
    local ok, module = pcall(require, 'nvim-web-devicons')
    devicons = ok and module
  end
  if not devicons then
    return ft
  end
  return devicons.get_icon_by_filetype(ft, { default = true }) .. ' ' .. ft
end

function M.render()
  local left = join({ mode(), recording(), git(), '%f %h%w%m%r' }, '  ')
  local right = join({
    vim.ui.progress_status(),
    vim.diagnostic.status(),
    filetype(),
    '%l:%c %P',
  }, '  ')
  return left .. '%=' .. right .. ' '
end

function M.setup()
  set_highlights()

  local group = vim.api.nvim_create_augroup('ui.statusline', {})
  vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlights })
  vim.api.nvim_create_autocmd({ 'ModeChanged', 'RecordingEnter', 'RecordingLeave' }, {
    group = group,
    callback = function()
      vim.schedule(vim.cmd.redrawstatus)
    end,
  })

  vim.o.guicursor = table.concat({
    'n:block-ModeNormalCursor',
    'o:hor20-ModeNormalCursor',
    'v:block-ModeVisualCursor',
    'i-ci:ver25-ModeInsertCursor',
    'sm:block-ModeInsertCursor',
    'r-cr:hor20-ModeReplaceCursor',
    'c:block-ModeCommandCursor',
    't:block-blinkon500-blinkoff500-ModeTerminalCursor',
  }, ',')
  vim.o.statusline = "%!v:lua.require'ui.statusline'.render()"
end

return M
