return {
  src = 'lewis6991/gitsigns.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    local gitsigns = require('gitsigns')
    gitsigns.setup({
      on_attach = function(buf)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end

        --- Acts on the hunk under the cursor in Normal mode, on the selected lines in Visual mode.
        local function map_hunk(lhs, action, name)
          map('n', lhs, action, name .. ' hunk')
          map('x', lhs, function()
            action({ vim.fn.line('.'), vim.fn.line('v') })
          end, name .. ' selection')
        end

        map('n', ']h', function()
          gitsigns.nav_hunk('next')
        end, 'Next hunk')
        map('n', '[h', function()
          gitsigns.nav_hunk('prev')
        end, 'Previous hunk')

        map_hunk('<leader>gs', gitsigns.stage_hunk, 'Stage')
        map_hunk('<leader>gr', gitsigns.reset_hunk, 'Reset')
        map('n', '<leader>gp', gitsigns.preview_hunk, 'Preview hunk')
        map('n', '<leader>gb', function()
          gitsigns.blame_line({ full = true })
        end, 'Blame line')
        map('n', '<leader>gd', gitsigns.diffthis, 'Diff file')

        map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'Hunk')
      end,
    })
  end,
}
