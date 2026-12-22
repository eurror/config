local update_imports = { updateImportsOnFileMove = { enabled = 'always' } }

return {
  settings = {
    javascript = update_imports,
    typescript = update_imports,
  },
}
