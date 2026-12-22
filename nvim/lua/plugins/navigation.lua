local function textobject(module, method, query)
  return function()
    require('nvim-treesitter-textobjects.' .. module)[method](query, 'textobjects')
  end
end

return {
  {
    src = 'nvim-treesitter/nvim-treesitter-textobjects',
    version = 'main',
    init = function()
      local map = vim.keymap.set

      for key, object in pairs({ f = 'function', c = 'class', a = 'parameter' }) do
        local query = '@' .. object
        map(
          { 'x', 'o' },
          'a' .. key,
          textobject('select', 'select_textobject', query .. '.outer'),
          { desc = 'Around ' .. object }
        )
        map(
          { 'x', 'o' },
          'i' .. key,
          textobject('select', 'select_textobject', query .. '.inner'),
          { desc = 'Inside ' .. object }
        )
      end

      for key, object in pairs({ f = 'function', k = 'class' }) do
        local query = '@' .. object .. '.outer'
        map({ 'n', 'x', 'o' }, ']' .. key, textobject('move', 'goto_next_start', query), { desc = 'Next ' .. object })
        map(
          { 'n', 'x', 'o' },
          '[' .. key,
          textobject('move', 'goto_previous_start', query),
          { desc = 'Previous ' .. object }
        )
      end

      map('n', '<leader>a', textobject('swap', 'swap_next', '@parameter.inner'), { desc = 'Swap argument with next' })
      map(
        'n',
        '<leader>A',
        textobject('swap', 'swap_previous', '@parameter.inner'),
        { desc = 'Swap argument with previous' }
      )
    end,
    config = function()
      require('nvim-treesitter-textobjects').setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })
    end,
  },
  {
    src = 'folke/flash.nvim',
    init = function()
      vim.keymap.set({ 'n', 'x', 'o' }, 'gs', function()
        require('flash').jump()
      end, { desc = 'Jump to label' })
    end,
    config = function()
      require('flash').setup({ modes = { char = { enabled = false } } })
    end,
  },
}
