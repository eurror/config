--- Language tooling in one place. Indentation, formatters, parsers, servers and
--- Mason packages are derived from these tables; consumers keep no lists of their own.

local prettier = { 'prettierd' }

local M = {}

---@class Language
---@field indent? integer
---@field format? string[] conform formatters.

--- Filetype → language settings.
---@type table<string, Language>
M.filetypes = {
  astro = { indent = 2, format = prettier },
  css = { indent = 2, format = prettier },
  html = { indent = 2, format = prettier },
  java = { indent = 2, format = { 'google-java-format' } },
  javascript = { indent = 2, format = prettier },
  javascriptreact = { indent = 2, format = prettier },
  json = { indent = 2, format = prettier },
  jsonc = { indent = 2, format = prettier },
  kotlin = { indent = 2, format = { 'ktfmt' } },
  lua = { indent = 2, format = { 'stylua' } },
  markdown = { indent = 2, format = prettier },
  php = { format = { 'pint' } },
  python = { format = { 'ruff_format' } },
  sql = { format = { 'pg_format' } },
  typescript = { indent = 2, format = prettier },
  typescriptreact = { indent = 2, format = prettier },
  yaml = { indent = 2, format = prettier },
  swift = { indent = 2, format = { 'swift' } },
}

--- Tree-sitter parsers, including injection-only ones (jsdoc, luadoc, regex, …).
--- Parsers bundled with Nvim (c, diff, lua, markdown, query, vim, vimdoc) are not listed.
M.parsers = {
  'astro',
  'bash',
  'css',
  'dockerfile',
  'git_rebase',
  'gitcommit',
  'html',
  'java',
  'javascript',
  'jsdoc',
  'json',
  'kotlin',
  'luadoc',
  'nginx',
  'php',
  'phpdoc',
  'python',
  'regex',
  'sql',
  'toml',
  'tsx',
  'typescript',
  'yaml',
  'swift',
}

--- nvim-lspconfig server → Mason package. Java is served by nvim-intellij-lsp.
---@type table<string, string>
M.servers = {
  astro = 'astro-language-server',
  bashls = 'bash-language-server',
  cssls = 'css-lsp',
  docker_language_server = 'docker-language-server',
  eslint = 'eslint-lsp',
  html = 'html-lsp',
  intelephense = 'intelephense',
  jsonls = 'json-lsp',
  lua_ls = 'lua-language-server',
  marksman = 'marksman',
  postgres_lsp = 'postgres-language-server',
  ruff = 'ruff',
  ty = 'ty',
  vtsls = 'vtsls',
  yamlls = 'yaml-language-server',
}

--- conform formatter → Mason package. `ruff_format` comes with the `ruff`
--- server; `pint` is installed per project with Composer.
---@type table<string, string>
M.formatters = {
  ['google-java-format'] = 'google-java-format',
  ktfmt = 'ktfmt',
  pg_format = 'pgformatter',
  prettierd = 'prettierd',
  stylua = 'stylua',
}

M.debuggers = { 'debugpy', 'js-debug-adapter', 'php-debug-adapter' }

--- Filetype → one field of its settings, for the filetypes that set it.
---@param field 'indent'|'format'
---@return table<string, any>
function M.by_filetype(field)
  local values = {}
  for filetype, language in pairs(M.filetypes) do
    values[filetype] = language[field]
  end
  return values
end

--- Every Mason package the servers, formatters and debuggers need.
---@return string[]
function M.mason_packages()
  return vim.iter({ vim.tbl_values(M.servers), vim.tbl_values(M.formatters), M.debuggers }):flatten():totable()
end

return M
