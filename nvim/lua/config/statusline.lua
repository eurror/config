local M = {}

local mode_colors = {
  Normal = 'vscBlue',
  Insert = 'vscBlueGreen',
  Visual = 'vscPink',
  Replace = 'vscRed',
  Command = 'vscYellowOrange',
  Terminal = 'vscLightGreen',
}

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

local function set_mode_highlights()
  local palette = require('vscode.colors').get_colors()
  for kind, key in pairs(mode_colors) do
    vim.api.nvim_set_hl(0, 'Mode' .. kind, { fg = palette.vscBack, bg = palette[key], bold = true })
    vim.api.nvim_set_hl(0, 'Mode' .. kind .. 'Cursor', { bg = palette[key] })
  end
end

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

local function git()
  local head = vim.b.gitsigns_head
  if not head or head == '' then
    return ''
  end
  return join({ '\u{e0a0} ' .. head, vim.b.gitsigns_status or '' }, ' ')
end

local function filetype()
  local ft = vim.bo.filetype
  if ft == '' then
    return ''
  end
  return (require('nvim-web-devicons').get_icon_by_filetype(ft, { default = true })) .. ' ' .. ft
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

set_mode_highlights()

local group = vim.api.nvim_create_augroup('config.statusline', { clear = true })

vim.api.nvim_create_autocmd('ColorScheme', {
  group = group,
  callback = set_mode_highlights,
})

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

vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

return M
