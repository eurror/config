return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      settings = {
        java = {
          configuration = {
            runtimes = {
              { name = "JavaSE-17", path = "/usr/lib/jvm/java-17-openjdk" },
              { name = "JavaSE-21", path = "/usr/lib/jvm/java-21-openjdk", default = true },
              { name = "JavaSE-25", path = "/usr/lib/jvm/java-25-openjdk" },
            },
          },
        },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        kotlin_language_server = { enabled = false },
        kotlin_lsp = {},
        sourcekit = { mason = false, filetypes = { "swift" } },
      },
    },
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "google-java-format", "ktfmt" } },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        java = { "google-java-format" },
        kotlin = { "ktfmt" },
        swift = { "swift" },
      },
      formatters = { ktfmt = { prepend_args = { "--google-style" } } },
    },
  },
}
