vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('config.pack', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
    if name == 'fff' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd('fff')
      end
      require('fff.download').download_or_build_binary()
    end
  end,
})

local function github(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add({
  github('Mofiqul/vscode.nvim'),
  github('nvim-tree/nvim-web-devicons'),
  github('nvim-mini/mini.clue'),
  github('akinsho/bufferline.nvim'),

  github('dmtrKovalenko/fff'),
  github('ibhagwan/fzf-lua'),
  github('nvim-lua/plenary.nvim'),
  { src = github('mikavilpas/yazi.nvim'), version = vim.version.range('*') },
  github('nvim-neo-tree/neo-tree.nvim'),
  github('MunifTanjim/nui.nvim'),

  github('lewis6991/gitsigns.nvim'),

  { src = github('nvim-treesitter/nvim-treesitter'), version = 'main' },

  github('neovim/nvim-lspconfig'),
  github('mason-org/mason.nvim'),
  github('gipo355/nvim-intellij-lsp'),

  github('stevearc/conform.nvim'),
  github('nvim-mini/mini.pairs'),
  github('windwp/nvim-ts-autotag'),
})

vim.cmd.packadd('nvim.undotree')
