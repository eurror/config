return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      jdtls = { cmd_env = { JAVA_HOME = "/usr/lib/jvm/java-25-openjdk" } },
      cmd = {
        "/usr/bin/jdtls",
        "--jvm-arg=-javaagent:"
          .. vim.fn.expand("~/.m2/repository/org/projectlombok/lombok/1.18.46/lombok-1.18.46.jar"),
      },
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
        jdtls = { mason = false },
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
