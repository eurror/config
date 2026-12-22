return {
  src = 'MagicDuck/grug-far.nvim',
  cmd = { 'GrugFar', 'GrugFarWithin' },
  init = function()
    vim.keymap.set('n', '<leader>fr', function()
      require('grug-far').open()
    end, { desc = 'Replace in project' })
    vim.keymap.set('x', '<leader>fr', function()
      require('grug-far').with_visual_selection()
    end, { desc = 'Replace selection in project' })
  end,
}
