--- Client-side LSP behaviour shared by all servers. Servers are enabled by the
--- nvim-lspconfig spec; per-server settings live in after/lsp/<name>.lua.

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

vim.keymap.del({ 'n', 'x' }, 'gra')

local identifier_chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'

--- Request completion while typing identifiers, not only after trigger characters.
---@param client vim.lsp.Client
local function trigger_on_identifiers(client)
  local provider = client.server_capabilities.completionProvider
  if not provider then -- registered dynamically
    return
  end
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

local highlight_group = vim.api.nvim_create_augroup('config.lsp.highlight')

---@param buf integer
local function highlight_references(buf)
  vim.api.nvim_clear_autocmds({ group = highlight_group, buf = buf })
  vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
    group = highlight_group,
    buf = buf,
    callback = function()
      if #vim.lsp.get_clients({ bufnr = buf, method = 'textDocument/documentHighlight' }) > 0 then
        vim.lsp.buf.document_highlight()
      end
    end,
  })
  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'BufLeave' }, {
    group = highlight_group,
    buf = buf,
    callback = vim.lsp.buf.clear_references,
  })
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('config.lsp'),
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    if client:supports_method('textDocument/completion') then
      trigger_on_identifiers(client)
      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
      vim.bo[args.buf].autocomplete = false
    end

    if client:supports_method('textDocument/documentHighlight') then
      highlight_references(args.buf)
    end

    if client:supports_method('textDocument/definition') then
      vim.keymap.set('n', 'gd', function()
        vim.lsp.buf.definition()
      end, { buffer = args.buf, desc = 'Go to definition' })
    end

    if client:supports_method('textDocument/codeAction') then
      vim.keymap.set({ 'n', 'x' }, '<leader>ca', vim.lsp.buf.code_action, { buffer = args.buf, desc = 'Code actions' })
    end
  end,
})
