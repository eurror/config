---@param target? string|fun(): string|table
local function run(target)
  return function()
    require('neotest').run.run(type(target) == 'function' and target() or target)
  end
end

return {
  src = 'nvim-neotest/neotest',
  deps = {
    'nvim-neotest/nvim-nio',
    'nvim-lua/plenary.nvim',
    'nvim-neotest/neotest-python',
    'marilari88/neotest-vitest',
    'nvim-neotest/neotest-jest',
    'V13Axel/neotest-pest',
    'olimorris/neotest-phpunit',
  },
  cmd = 'Neotest',
  init = function()
    local map = vim.keymap.set
    map('n', '<leader>rr', run(), { desc = 'Nearest test' })
    map(
      'n',
      '<leader>rf',
      run(function()
        return vim.api.nvim_buf_get_name(0)
      end),
      { desc = 'Tests in file' }
    )
    map('n', '<leader>ra', run(vim.uv.cwd), { desc = 'All tests' })
    map('n', '<leader>rd', function()
      require('dap')
      require('neotest').run.run({ strategy = 'dap' })
    end, { desc = 'Debug nearest test' })
    map('n', '<leader>rl', function()
      require('neotest').run.run_last()
    end, { desc = 'Last test' })
    map('n', '<leader>rx', function()
      require('neotest').run.stop()
    end, { desc = 'Stop test' })
    map('n', '<leader>rs', function()
      require('neotest').summary.toggle()
    end, { desc = 'Test summary' })
    map('n', '<leader>ro', function()
      require('neotest').output.open({ enter = true })
    end, { desc = 'Test output' })
  end,
  config = function()
    require('neotest').setup({
      adapters = {
        require('neotest-python'),
        require('neotest-vitest'),
        require('neotest-jest')({}),
        require('neotest-pest'),
        require('neotest-phpunit'),
      },
    })
  end,
}
