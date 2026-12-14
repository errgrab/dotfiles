local opt = vim.opt

opt.tabstop = 4
opt.shiftwidth = 4
opt.number = true
opt.relativenumber = true
opt.colorcolumn = "80"
--opt.termguicolors = true
opt.clipboard = "unnamedplus"

opt.list = true
opt.listchars = {
	tab = "| ",
	extends = ">",
	precedes = "<",
	nbsp = ".",
	trail = ".",
}

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Lazy
-- require("config.lazy")
vim.cmd.colorscheme("quiet")

-- Keybinds
vim.keymap.set("n", "<leader>w", "<C-w>", { desc = "Window commands" })
vim.keymap.set("n", "<leader>t", "<cmd>term<CR>", { desc = "Open terminal" })
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })

-- Old config:
--vim.cmd [[source $HOME/.config/nvim/old.vim]]
