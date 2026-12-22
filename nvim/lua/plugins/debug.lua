local function dap(method, ...)
  local args = { ... }
  return function()
    require('dap')[method](unpack(args))
  end
end

---@return string
local function python()
  local venvs = { vim.env.VIRTUAL_ENV, vim.fs.abspath('.venv'), vim.fs.abspath('venv') }
  for _, venv in pairs(venvs) do
    local executable = vim.fs.joinpath(venv, 'bin', 'python')
    if vim.fn.executable(executable) == 1 then
      return executable
    end
  end
  return 'python3'
end

---@return string
local function swift_executable()
  return vim.fn.input('Executable: ', vim.fs.abspath('.build/debug') .. '/', 'file')
end

local function setup_adapters()
  local adapters = require('dap').adapters

  adapters.python = { type = 'executable', command = 'debugpy-adapter' }
  adapters.php = { type = 'executable', command = 'php-debug-adapter' }
  adapters.lldb = { type = 'executable', command = 'lldb-dap' }
  adapters['pwa-node'] = {
    type = 'server',
    host = 'localhost',
    port = '${port}',
    executable = { command = 'js-debug-adapter', args = { '${port}' } },
  }
end

local function setup_configurations()
  local configurations = require('dap').configurations

  configurations.python = {
    {
      type = 'python',
      request = 'launch',
      name = 'Launch file',
      program = '${file}',
      cwd = '${workspaceFolder}',
      console = 'integratedTerminal',
      python = python,
    },
  }

  for _, filetype in ipairs({ 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }) do
    configurations[filetype] = {
      { type = 'pwa-node', request = 'launch', name = 'Launch file', program = '${file}', cwd = '${workspaceFolder}' },
      {
        type = 'pwa-node',
        request = 'attach',
        name = 'Attach to node --inspect',
        processId = function()
          return require('dap.utils').pick_process({ filter = 'node' })
        end,
        cwd = '${workspaceFolder}',
      },
    }
  end

  configurations.php = {
    { type = 'php', request = 'launch', name = 'Listen for Xdebug', port = 9003 },
  }

  configurations.swift = {
    {
      type = 'lldb',
      request = 'launch',
      name = 'Launch executable',
      program = swift_executable,
      cwd = '${workspaceFolder}',
    },
  }
end

local signs = {
  DapBreakpoint = { text = '\u{f111}', texthl = 'DiagnosticError' },
  DapBreakpointCondition = { text = '\u{f059}', texthl = 'DiagnosticWarn' },
  DapBreakpointRejected = { text = '\u{f05e}', texthl = 'DiagnosticHint' },
  DapLogPoint = { text = '\u{f05a}', texthl = 'DiagnosticInfo' },
  DapStopped = { text = '\u{f0da}', texthl = 'DiagnosticOk', linehl = 'Visual' },
}

return {
  src = 'mfussenegger/nvim-dap',
  deps = { 'igorlfs/nvim-dap-view' },
  init = function()
    local map = vim.keymap.set
    map('n', '<F5>', dap('continue'), { desc = 'Debug: start or continue' })
    map('n', '<F9>', dap('toggle_breakpoint'), { desc = 'Debug: breakpoint' })
    map('n', '<F10>', dap('step_over'), { desc = 'Debug: step over' })
    map('n', '<F11>', dap('step_into'), { desc = 'Debug: step into' })
    map('n', '<F12>', dap('step_out'), { desc = 'Debug: step out' })

    map('n', '<leader>bb', dap('toggle_breakpoint'), { desc = 'Breakpoint' })
    map('n', '<leader>bB', function()
      vim.ui.input({ prompt = 'Condition: ' }, function(condition)
        if condition and condition ~= '' then
          require('dap').set_breakpoint(condition)
        end
      end)
    end, { desc = 'Conditional breakpoint' })
    map('n', '<leader>bc', dap('run_to_cursor'), { desc = 'Run to cursor' })
    map('n', '<leader>bl', dap('run_last'), { desc = 'Run last' })
    map('n', '<leader>bt', dap('terminate'), { desc = 'Terminate' })
    map('n', '<leader>bv', function()
      require('dap')
      require('dap-view').toggle()
    end, { desc = 'Debug view' })
    map({ 'n', 'x' }, '<leader>be', function()
      require('dap.ui.widgets').hover()
    end, { desc = 'Evaluate' })
  end,
  config = function()
    for name, sign in pairs(signs) do
      vim.fn.sign_define(name, sign)
    end
    setup_adapters()
    setup_configurations()
    require('dap-view').setup({ auto_toggle = 'open' })
  end,
}
