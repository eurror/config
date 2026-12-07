local languages = require('config.languages')

local mason_root = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason')

--- Installs missing servers and formatters. The registry is refreshed only
--- when something is actually missing.
local function ensure_installed()
  local registry = require('mason-registry')
  local packages = vim.list_extend(vim.tbl_values(languages.servers), vim.tbl_values(languages.formatters))
  local missing = vim.tbl_filter(function(name)
    return not registry.is_installed(name)
  end, packages)
  if #missing == 0 then
    return
  end
  registry.refresh(function()
    for _, name in ipairs(missing) do
      local pkg = registry.get_package(name)
      if not pkg:is_installing() then
        pkg:install()
      end
    end
  end)
end

return {
  {
    -- Not deferred: provides the base lsp/*.lua configs that vim.lsp.enable() resolves.
    src = 'neovim/nvim-lspconfig',
    lazy = false,
    config = function()
      vim.lsp.enable(vim.tbl_keys(languages.servers))
    end,
  },
  {
    src = 'mason-org/mason.nvim',
    cmd = { 'Mason', 'MasonInstall', 'MasonUninstall', 'MasonUninstallAll', 'MasonUpdate', 'MasonLog' },
    init = function()
      -- Servers must be on $PATH before the first FileType; doing what mason.setup()
      -- would do here keeps Mason itself off the startup path.
      vim.env.MASON = mason_root
      vim.env.PATH = vim.fs.joinpath(mason_root, 'bin') .. ':' .. vim.env.PATH
      vim.api.nvim_create_autocmd('User', {
        group = vim.api.nvim_create_augroup('plugins.mason', {}),
        pattern = 'VeryLazy',
        once = true,
        callback = ensure_installed,
      })
    end,
    config = function()
      require('mason').setup({ install_root_dir = mason_root, PATH = 'skip' })
    end,
  },
  {
    src = 'gipo355/nvim-intellij-lsp',
    -- setup() calls vim.lsp.enable(), which attaches to the buffer that triggered loading.
    ft = { 'java', 'kotlin' },
    config = function()
      require('intellij-lsp').setup({
        jdk = '$JAVA_HOME',
        jvm_args = { '-Xmx4096m' },
        organize_imports_on_save = true,
        build_tool = 'maven',
        accept_eula = true,
        data_sharing = 'none',
      })
    end,
  },
}
