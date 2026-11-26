require('intellij-lsp').setup({
  jdk = '/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home',
  jvm_args = { '-Xmx4096m' },
  organize_imports_on_save = true,
  build_tool = 'maven',
  accept_eula = true,
  data_sharing = 'none',
})
