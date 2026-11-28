local servers = {
  astro = 'astro-language-server',
  basedpyright = 'basedpyright',
  docker_language_server = 'docker-language-server',
  eslint = 'eslint-lsp',
  intelephense = 'intelephense',
  jsonls = 'json-lsp',
  lua_ls = 'lua-language-server',
  marksman = 'marksman',
  postgres_lsp = 'postgres-language-server',
  ruff = 'ruff',
  vtsls = 'vtsls',
  yamlls = 'yaml-language-server',
}

local formatter_packages = { 'pgformatter', 'prettierd', 'stylua' }

require('mason').setup()

local registry = require('mason-registry')

registry.refresh(function()
  for _, name in ipairs(vim.list_extend(vim.tbl_values(servers), formatter_packages)) do
    local pkg = registry.get_package(name)
    if not pkg:is_installed() and not pkg:is_installing() then
      pkg:install()
    end
  end
end)

local severity = vim.diagnostic.severity

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = true,
  float = { source = true },
  signs = {
    text = {
      [severity.ERROR] = '\u{f057}',
      [severity.WARN] = '\u{f071}',
      [severity.INFO] = '\u{f05a}',
      [severity.HINT] = '\u{f0eb}',
    },
  },
})

local identifier_chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'

local function trigger_on_identifiers(client)
  local provider = client.server_capabilities.completionProvider
  local chars = provider.triggerCharacters or {}
  local present = {}
  for _, char in ipairs(chars) do
    present[char] = true
  end
  for char in identifier_chars:gmatch('.') do
    if not present[char] then
      table.insert(chars, char)
    end
  end
  provider.triggerCharacters = chars
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('config.lsp', { clear = true }),
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    if client:supports_method('textDocument/completion') then
      trigger_on_identifiers(client)
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
      vim.bo[args.buf].autocomplete = false
    end

    if client:supports_method('textDocument/definition') then
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = args.buf, desc = 'Go to definition' })
    end
  end,
})

local config_dir = vim.fn.stdpath('config')

local function lua_ls_library()
  local paths = { vim.env.VIMRUNTIME }
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    table.insert(paths, plugin.path)
  end
  return paths
end

vim.lsp.config('basedpyright', {
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = 'off',
        useLibraryCodeForTypes = true,
        diagnosticMode = 'openFilesOnly',
        autoImportCompletions = true,
        autoSearchPaths = true,
        logLevel = 'Warning',
      },
    },
  },
})

vim.lsp.config('jsonls', {
  settings = {
    json = {
      validate = { enable = true },
      schemas = {
        { fileMatch = { 'package.json' }, url = 'https://json.schemastore.org/package.json' },
        { fileMatch = { 'tsconfig*.json', 'jsconfig*.json' }, url = 'https://json.schemastore.org/tsconfig.json' },
        { fileMatch = { 'composer.json' }, url = 'https://getcomposer.org/schema.json' },
        { fileMatch = { '.prettierrc', '.prettierrc.json' }, url = 'https://json.schemastore.org/prettierrc.json' },
        { fileMatch = { '.eslintrc', '.eslintrc.json' }, url = 'https://json.schemastore.org/eslintrc.json' },
      },
    },
  },
})

vim.lsp.config('lua_ls', {
  root_dir = function(bufnr, on_dir)
    local file = vim.api.nvim_buf_get_name(bufnr)
    if vim.fs.relpath(config_dir, file) then
      on_dir(config_dir)
    else
      on_dir(vim.fs.root(bufnr, vim.lsp.config.lua_ls.root_markers))
    end
  end,
  on_init = function(client)
    local root = client.workspace_folders and client.workspace_folders[1].name
    if root ~= config_dir then
      return
    end
    client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
      runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
      workspace = { checkThirdParty = false, library = lua_ls_library() },
    })
  end,
  settings = { Lua = {} },
})

vim.lsp.config('ruff', {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

vim.lsp.enable(vim.tbl_keys(servers))

require('intellij-lsp').setup({
  jdk = '/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home',
  jvm_args = { '-Xmx4096m' },
  organize_imports_on_save = true,
  build_tool = 'maven',
  accept_eula = true,
  data_sharing = 'none',
})
