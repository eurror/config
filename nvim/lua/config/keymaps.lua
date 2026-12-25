local map = vim.keymap.set

map("x", "R", "P", { desc = "Replace selection keeping register" })
map("n", "<A-Down>", "<Cmd>move .+1<CR>==", { desc = "Move line down" })
map("n", "<A-Up>", "<Cmd>move .-2<CR>==", { desc = "Move line up" })
map("x", "<A-Down>", ":move '>+1<CR>gv=gv", { desc = "Move selection down" })
map("x", "<A-Up>", ":move '<-2<CR>gv=gv", { desc = "Move selection up" })
map({ "n", "t" }, "<C-`>", function()
  Snacks.terminal()
end, { desc = "Terminal" })
