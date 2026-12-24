return {
  src = 'github/copilot.vim',
  event = 'InsertEnter',
  cmd = 'Copilot',
  init = function()
    vim.g.copilot_no_tab_map = true
    vim.keymap.set('i', '<M-l>', 'copilot#Accept("")', {
      expr = true,
      replace_keycodes = false,
      desc = 'Accept Copilot suggestion',
    })
  end,
}
