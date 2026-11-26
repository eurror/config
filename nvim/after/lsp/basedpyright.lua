return {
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
}
