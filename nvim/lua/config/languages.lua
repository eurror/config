--- Language tooling in one place. Indentation, formatters, parsers, servers and
--- Mason packages are derived from these tables; consumers keep no lists of their own.

local prettier = { 'prettierd' }

return {
  --- Filetype → indent width and conform formatters.
  ---@type table<string, { indent?: integer, format?: string[] }>
  filetypes = {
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
  },

  --- Tree-sitter parsers, including injection-only ones (jsdoc, luadoc, regex, …).
  parsers = {
    'astro',
    'bash',
    'css',
    'diff',
    'dockerfile',
    'git_rebase',
    'gitcommit',
    'html',
    'java',
    'javascript',
    'jsdoc',
    'json',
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
  },

  --- nvim-lspconfig server → Mason package. Java is served by nvim-intellij-lsp.
  ---@type table<string, string>
  servers = {
    astro = 'astro-language-server',
    docker_language_server = 'docker-language-server',
    eslint = 'eslint-lsp',
    intelephense = 'intelephense',
    jsonls = 'json-lsp',
    lua_ls = 'lua-language-server',
    marksman = 'marksman',
    postgres_lsp = 'postgres-language-server',
    ruff = 'ruff',
    ty = 'ty',
    vtsls = 'vtsls',
    yamlls = 'yaml-language-server',
  },

  --- conform formatter → Mason package. `ruff_format` comes with the `ruff`
  --- server; `pint` is installed per project with Composer.
  ---@type table<string, string>
  formatters = {
    ['google-java-format'] = 'google-java-format',
    ktfmt = 'ktfmt',
    pg_format = 'pgformatter',
    prettierd = 'prettierd',
    stylua = 'stylua',
  },
}
