vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require('vim._core.ui2').enable({})

local o = vim.o

o.number = true
o.relativenumber = true
o.signcolumn = 'yes'
o.cursorline = true
o.scrolloff = 8
o.sidescrolloff = 8
o.wrap = true
o.linebreak = true
o.breakindent = true
o.smoothscroll = true

o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = -1
o.shiftround = true

o.ignorecase = true
o.smartcase = true
o.inccommand = 'split'

o.splitright = true
o.splitbelow = true

o.clipboard = 'unnamedplus'
o.undofile = true
o.confirm = true
o.updatetime = 250
o.virtualedit = 'block'

o.list = true
vim.opt.listchars = {
  space = '·',
  tab = '→ ',
  trail = '•',
  nbsp = '␣',
  extends = '›',
  precedes = '‹',
}

o.laststatus = 3
o.showmode = false
o.winborder = 'rounded'
o.pumborder = 'rounded'
o.pumheight = 15

o.foldlevelstart = 99
o.foldtext = ''

o.autocomplete = true
o.complete = '.^5,w^5,b^5,u^5'
o.completeopt = 'menuone,noselect,popup,fuzzy'

o.wildmode = 'noselect:lastused,full'
o.wildoptions = 'pum,fuzzy'

vim.g.loaded_netrwPlugin = 1

local group = vim.api.nvim_create_augroup('config', { clear = true })

local function autocmd(event, opts)
  vim.api.nvim_create_autocmd(event, vim.tbl_extend('force', { group = group }, opts))
end

autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
})
autocmd('BufHidden', {
  callback = function(args)
    local buf = args.buf
    local is_empty = vim.api.nvim_buf_get_name(buf) == ''
      and vim.bo[buf].buftype == ''
      and not vim.bo[buf].modified
      and vim.api.nvim_buf_line_count(buf) == 1
      and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ''
    if is_empty then
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) and vim.fn.bufwinid(buf) == -1 then
          vim.api.nvim_buf_delete(buf, {})
        end
      end)
    end
  end,
})
autocmd('BufReadPost', {
  callback = function(args)
    if vim.bo[args.buf].filetype == 'gitcommit' then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd('VimResized', {
  command = 'tabdo wincmd =',
})

autocmd('CmdlineChanged', {
  pattern = { ':', '/', '?' },
  callback = function()
    vim.fn.wildtrigger()
  end,
})

autocmd('FileType', {
  pattern = {
    'astro',
    'css',
    'html',
    'javascript',
    'javascriptreact',
    'json',
    'jsonc',
    'lua',
    'markdown',
    'typescript',
    'typescriptreact',
    'yaml',
  },
  callback = function(args)
    vim.bo[args.buf].shiftwidth = 2
    vim.bo[args.buf].tabstop = 2
  end,
})

autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost', 'BufLeave' }, {
  callback = function(args)
    local buf = args.buf
    local bo = vim.bo[buf]
    if
      bo.modified
      and bo.modifiable
      and not bo.readonly
      and bo.buftype == ''
      and vim.api.nvim_buf_get_name(buf) ~= ''
    then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd('silent! lockmarks update')
      end)
    end
  end,
})

autocmd('PackChanged', {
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
  { src = github('catppuccin/nvim'), name = 'catppuccin' },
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
require('catppuccin').setup({})
local black = '#000000'
require('vscode').setup({ color_overrides = {
  vscBack = black,
  vscPopupBack = black,
  vscSearch = black,
  vscFoldBackground = black,
} })
vim.cmd.colorscheme('vscode')

local devicons = require('nvim-web-devicons')
devicons.setup()

local clue = require('mini.clue')
clue.setup({
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = { 'n', 'x' }, keys = '[' },
    { mode = { 'n', 'x' }, keys = ']' },
    { mode = 'i', keys = '<C-x>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'n', keys = '<C-w>' },
    { mode = { 'n', 'x' }, keys = 'z' },
    { mode = { 'o', 'x' }, keys = 'i' },
    { mode = { 'o', 'x' }, keys = 'a' },
  },
  clues = {
    { mode = { 'n', 'x' }, keys = '<Leader>g', desc = '+Git' },
    { mode = 'n', keys = '<Leader>t', desc = '+Toggle' },
    { mode = 'n', keys = '<Leader>f', desc = '+Find' },
    clue.gen_clues.square_brackets(),
    clue.gen_clues.builtin_completion(),
    clue.gen_clues.g(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
    clue.gen_clues.windows({ submode_resize = true }),
    clue.gen_clues.z(),
  },
  window = { delay = 0, width = 'auto' },
})

local bufferline = require('bufferline')
bufferline.setup({
  options = {
    diagnostics = 'nvim_lsp',
  },
})

local mode_colors = {
  Normal = 'vscBlue',
  Insert = 'vscBlueGreen',
  Visual = 'vscPink',
  Replace = 'vscRed',
  Command = 'vscYellowOrange',
  Terminal = 'vscLightGreen',
}

local modes = {
  n = { 'NORMAL', 'Normal' },
  i = { 'INSERT', 'Insert' },
  v = { 'VISUAL', 'Visual' },
  V = { 'V-LINE', 'Visual' },
  ['\22'] = { 'V-BLOCK', 'Visual' },
  s = { 'SELECT', 'Visual' },
  S = { 'S-LINE', 'Visual' },
  ['\19'] = { 'S-BLOCK', 'Visual' },
  R = { 'REPLACE', 'Replace' },
  c = { 'COMMAND', 'Command' },
  t = { 'TERMINAL', 'Terminal' },
}

local function set_mode_highlights()
  local palette = require('vscode.colors').get_colors()
  for kind, key in pairs(mode_colors) do
    vim.api.nvim_set_hl(0, 'Mode' .. kind, { fg = palette.vscBack, bg = palette[key], bold = true })
    vim.api.nvim_set_hl(0, 'Mode' .. kind .. 'Cursor', { bg = palette[key] })
  end
end

local function join(parts, separator)
  return table.concat(
    vim.tbl_filter(function(part)
      return part ~= ''
    end, parts),
    separator
  )
end

local function mode_section()
  local current = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
  return '%#Mode' .. current[2] .. '# ' .. current[1] .. ' %*'
end

local function recording_section()
  local register = vim.fn.reg_recording()
  return register ~= '' and '@' .. register or ''
end

local function git_section()
  local head = vim.b.gitsigns_head
  if not head or head == '' then
    return ''
  end
  return join({ '\u{e0a0} ' .. head, vim.b.gitsigns_status or '' }, ' ')
end

local function filetype_section()
  local ft = vim.bo.filetype
  if ft == '' then
    return ''
  end
  return (devicons.get_icon_by_filetype(ft, { default = true })) .. ' ' .. ft
end

function _G.render_statusline()
  local left = join({ mode_section(), recording_section(), git_section(), '%f %h%w%m%r' }, '  ')
  local right = join({
    vim.ui.progress_status(),
    vim.diagnostic.status(),
    filetype_section(),
    '%l:%c %P',
  }, '  ')
  return left .. '%=' .. right .. ' '
end

set_mode_highlights()

autocmd('ColorScheme', {
  callback = set_mode_highlights,
})

autocmd({ 'ModeChanged', 'RecordingEnter', 'RecordingLeave' }, {
  callback = function()
    vim.schedule(vim.cmd.redrawstatus)
  end,
})

o.guicursor = table.concat({
  'n:block-ModeNormalCursor',
  'o:hor20-ModeNormalCursor',
  'v:block-ModeVisualCursor',
  'i-ci:ver25-ModeInsertCursor',
  'sm:block-ModeInsertCursor',
  'r-cr:hor20-ModeReplaceCursor',
  'c:block-ModeCommandCursor',
  't:block-blinkon500-blinkoff500-ModeTerminalCursor',
}, ',')

o.statusline = '%!v:lua.render_statusline()'

local fzf_lua = require('fzf-lua')
fzf_lua.setup({
  defaults = { file_icons = 'devicons' },
  winopts = {
    width = 1,
    height = 1,
    col = 0.1,
  },
})
fzf_lua.register_ui_select()

local lsp_pickers = {
  references = 'lsp_references',
  definition = 'lsp_definitions',
  declaration = 'lsp_declarations',
  type_definition = 'lsp_typedefs',
  implementation = 'lsp_implementations',
  document_symbol = 'lsp_document_symbols',
  workspace_symbol = 'lsp_live_workspace_symbols',
  incoming_calls = 'lsp_incoming_calls',
  outgoing_calls = 'lsp_outgoing_calls',
}

for method, picker in pairs(lsp_pickers) do
  vim.lsp.buf[method] = function()
    fzf_lua[picker]()
  end
end

vim.lsp.buf.typehierarchy = function(kind)
  fzf_lua[kind == 'subtypes' and 'lsp_type_sub' or 'lsp_type_super']()
end

local function grep_in_directory(directory)
  require('fff').live_grep({ cwd = directory, title = 'Grep in ' .. directory })
end

local function common_directory(paths)
  local common = vim.fs.dirname(paths[1])
  for _, path in ipairs(paths) do
    while not vim.fs.relpath(common, path) do
      common = vim.fs.dirname(common)
    end
  end
  return common
end

local function grep_in_selected_files(paths)
  local directory = common_directory(paths)
  local names = vim.tbl_map(function(path)
    return vim.fs.relpath(directory, path)
  end, paths)
  require('fff').live_grep({
    cwd = directory,
    title = ('Grep in %d files'):format(#names),
    query = '{' .. table.concat(names, ',') .. '} ',
  })
end

require('neo-tree').setup({
  sources = { 'filesystem', 'buffers', 'git_status', 'document_symbols' },
  source_selector = {
    winbar = true,
    truncation_character = '..',
    sources = {
      { source = 'filesystem' },
      { source = 'buffers' },
      { source = 'git_status' },
      { source = 'document_symbols' },
    },
  },
  document_symbols = {
    follow_cursor = true,
  },
  filesystem = {
    hijack_netrw_behavior = 'open_default',
    filtered_items = {
      hide_dotfiles = false,
    },
    commands = {
      grep = function(state)
        local node = state.tree:get_node()
        if node ~= nil then
          grep_in_directory(node.type == 'directory' and node.path or vim.fs.dirname(node.path))
        end
      end,
      grep_visual = function(_, selected_nodes)
        local files = {}
        for _, node in ipairs(selected_nodes) do
          if node.type == 'file' then
            files[#files + 1] = node.path
          end
        end
        if #files > 0 then
          grep_in_selected_files(files)
        end
      end,
    },
    window = {
      position = 'float',
      mappings = {
        ['<C-g>'] = 'grep',
      },
    },
  },
  window = {
    popup = {
      size = { height = '80%', width = '80%' },
    },
  },
})

local gitsigns = require('gitsigns')

local function selection()
  return { vim.fn.line('.'), vim.fn.line('v') }
end

gitsigns.setup({
  on_attach = function(buf)
    local function buf_map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    buf_map('n', ']h', function()
      gitsigns.nav_hunk('next')
    end, 'Next hunk')
    buf_map('n', '[h', function()
      gitsigns.nav_hunk('prev')
    end, 'Previous hunk')

    buf_map('n', '<leader>gs', gitsigns.stage_hunk, 'Stage hunk')
    buf_map('x', '<leader>gs', function()
      gitsigns.stage_hunk(selection())
    end, 'Stage selection')
    buf_map('n', '<leader>gr', gitsigns.reset_hunk, 'Reset hunk')
    buf_map('x', '<leader>gr', function()
      gitsigns.reset_hunk(selection())
    end, 'Reset selection')
    buf_map('n', '<leader>gp', gitsigns.preview_hunk, 'Preview hunk')
    buf_map('n', '<leader>gb', function()
      gitsigns.blame_line({ full = true })
    end, 'Blame line')
    buf_map('n', '<leader>gd', gitsigns.diffthis, 'Diff file')

    buf_map({ 'o', 'x' }, 'ih', gitsigns.select_hunk, 'Hunk')
  end,
})

require('nvim-treesitter').install({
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
})

autocmd('FileType', {
  callback = function(args)
    if not pcall(vim.treesitter.start, args.buf) then
      return
    end
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  end,
})

require('mini.pairs').setup({ modes = { insert = true, command = true, terminal = true } })

require('nvim-ts-autotag').setup({
  opts = {
    enable_close = true,
    enable_rename = true,
    enable_close_on_slash = true,
  },
})

local servers = {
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

autocmd('LspAttach', {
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

vim.lsp.config('ty', {
  settings = {
    ty = {
      diagnosticMode = 'openFilesOnly',
      completions = { autoImport = true },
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
      runtime = { version = 'LuaJIT' },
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
  jdk = '$JAVA_HOME',
  jvm_args = { '-Xmx4096m' },
  organize_imports_on_save = true,
  build_tool = 'maven',
  accept_eula = true,
  data_sharing = 'none',
})

local prettier = { 'prettierd' }

require('conform').setup({
  formatters_by_ft = {
    astro = prettier,
    css = prettier,
    html = prettier,
    javascript = prettier,
    javascriptreact = prettier,
    json = prettier,
    jsonc = prettier,
    lua = { 'stylua' },
    markdown = prettier,
    php = { 'pint' },
    python = { 'ruff_format' },
    sql = { 'pg_format' },
    typescript = prettier,
    typescriptreact = prettier,
    yaml = prettier,
  },
  default_format_opts = { lsp_format = 'fallback' },
})

o.formatexpr = "v:lua.require'conform'.formatexpr()"

local function open_float(buf)
  local width = math.floor(o.columns * 0.99)
  local height = math.floor(o.lines * 0.99)
  return vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = math.floor((o.columns - width) / 2),
    row = math.floor((o.lines - height) / 2),
  })
end

local function spawn(cmd)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = open_float(buf)
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(buf) then
          return
        end
        for _, term_win in ipairs(vim.fn.win_findbuf(buf)) do
          vim.api.nvim_win_close(term_win, true)
        end
        vim.api.nvim_buf_delete(buf, { force = true })
      end)
    end,
  })
  vim.cmd.startinsert()
  return buf, win
end

local shell = { buf = -1, win = -1 }

local function toggle_terminal()
  if vim.api.nvim_win_is_valid(shell.win) then
    vim.api.nvim_win_hide(shell.win)
  elseif vim.api.nvim_buf_is_valid(shell.buf) then
    shell.win = open_float(shell.buf)
    vim.cmd.startinsert()
  else
    shell.buf, shell.win = spawn({ o.shell, '-i' })
  end
end

local map = vim.keymap.set

local function fzf(picker)
  return function()
    fzf_lua[picker]()
  end
end

map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map('x', 'R', 'P', { desc = 'Replace selection keeping register' })
map({ 'n', 'i', 'x' }, '<A-CR>', '<Esc>o', { desc = 'Open line below' })
map('n', '<leader>u', '<Cmd>Undotree<CR>', { desc = 'Undotree' })
map({ 'n', 'x' }, '<leader>=', function()
  require('conform').format({ async = true })
end, { desc = 'Format' })

map('n', '<leader>e', function()
  local file = vim.api.nvim_buf_get_name(0)
  require('neo-tree.command').execute({
    toggle = true,
    source = 'last',
    position = 'float',
    dir = vim.uv.cwd(),
    reveal_file = (file ~= '' and vim.uv.fs_stat(file)) and file or nil,
  })
end, { desc = 'File explorer' })
map('n', '<leader>ff', fzf('files'), { desc = 'Files' })
map('n', '<leader>fF', function()
  fzf_lua.files({ cwd = vim.fn.expand('%:p:h') })
end, { desc = 'Files in buffer directory' })
map('n', '<leader>/', fzf('live_grep'), { desc = 'Grep' })
map('n', '<leader>fb', fzf('buffers'), { desc = 'Buffers' })
map('n', '<leader>s', fzf('lsp_document_symbols'), { desc = 'Document symbols' })
map('n', '<leader>S', fzf('lsp_live_workspace_symbols'), { desc = 'Workspace symbols' })
map('n', '<leader>d', fzf('diagnostics_document'), { desc = 'Diagnostics' })
map('n', '<leader>D', fzf('diagnostics_workspace'), { desc = 'Workspace diagnostics' })
map('n', '<leader>j', fzf('jumps'), { desc = 'Jumplist' })
map('n', "<leader>'", fzf('resume'), { desc = 'Resume last picker' })
map('n', '<leader>?', fzf('keymaps'), { desc = 'Keymaps' })
map('n', '<leader>h', fzf('helptags'), { desc = 'Help' })

map('n', '<leader>gg', function()
  spawn({ 'lazygit' })
end, { desc = 'Lazygit' })
map('n', '<leader>gc', fzf('git_status'), { desc = 'Changed files' })
map('n', '<leader>gh', fzf('git_bcommits'), { desc = 'File history' })
map('n', '<leader>gl', fzf('git_commits'), { desc = 'Repository log' })

map('n', '<leader>th', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = 'Inlay hints' })
map('n', '<leader>tw', function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = 'Wrap' })
map('n', '<leader>ts', function()
  vim.wo.spell = not vim.wo.spell
end, { desc = 'Spell' })
map('n', '<leader>td', function()
  local lines = not vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({ virtual_lines = lines, virtual_text = not lines })
end, { desc = 'Diagnostic lines' })

map({ 'n', 't' }, '<C-`>', toggle_terminal, { desc = 'Terminal' })
