return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    popup_border_style = "rounded",
    sources = { "filesystem", "buffers", "git_status", "document_symbols" },
    source_selector = {
      winbar = true,
      truncation_character = "..",
      sources = {
        { source = "filesystem" },
        { source = "buffers" },
        { source = "git_status" },
        { source = "document_symbols" },
      },
    },
    filesystem = {
      hijack_netrw_behavior = "open_default",
      group_empty_dirs = true,
      scan_mode = "deep",
      filtered_items = {
        hide_dotfiles = false,
      },
      commands = {
        find_files = function(state)
          Snacks.picker.files({ cwd = state.path, hidden = true })
        end,
      },
      window = {
        mappings = {
          ["/"] = "find_files",
        },
      },
    },
    window = {
      -- position = "float",
      popup = {
        size = { height = "80%", width = "80%" },
      },
    },
  },
}
