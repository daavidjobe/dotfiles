vim.g.mapleader = ","
vim.g.maplocalleader = ","

local options = { noremap = true, silent = true }
local term_opts = { silent = true }

-- Normal --
-- vim.keymap.set("n", "<C-h>", "<C-w>h", options)
-- vim.keymap.set("n", "<C-j>", "<C-w>j", options)
-- vim.keymap.set("n", "<C-k>", "<C-w>k", options)
-- vim.keymap.set("n", "<C-l>", "<C-w>l", options)

-- Insert --
vim.keymap.set("i", "jk", "<ESC>", options)

-- Visual --
vim.keymap.set("v", "<", "<gv", options)
vim.keymap.set("v", ">", ">gv", options)

-- Visual Block --
vim.keymap.set("x", "J", ":move '>+1<CR>gv-gv", options)
vim.keymap.set("x", "K", ":move '<-2<CR>gv-gv", options)
vim.keymap.set("x", "<A-j>", ":move '>+1<CR>gv-gv", options)
vim.keymap.set("x", "<A-k>", ":move '<-2<CR>gv-gv", options)

-- Terminal --
vim.keymap.set("t", "<C-h>", "<C-\\><C-N><C-w>h", term_opts)
vim.keymap.set("t", "<C-j>", "<C-\\><C-N><C-w>j", term_opts)
vim.keymap.set("t", "<C-k>", "<C-\\><C-N><C-w>k", term_opts)
vim.keymap.set("t", "<C-l>", "<C-\\><C-N><C-w>l", term_opts)

-- Buffers
vim.keymap.set("n", "<leader><leader>", ":bp<cr>", options)
vim.keymap.set("n", "<leader>;", ":bn<cr>", options)

-- Panes
vim.keymap.set("n", "gn", ":split<cr>", options)
vim.keymap.set("n", "gv", ":vsplit<cr>", options)

vim.keymap.set("n", "<leader>f", vim.lsp.buf.format)

-- Utilities
vim.keymap.set("n", "Q", "<nop>")
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

vim.api.nvim_set_option("clipboard", "unnamed")

-- Tmux
vim.keymap.set("n", "<C-h>", "<cmd> TmuxNavigateLeft<cr>", options)
vim.keymap.set("n", "<C-l>", "<cmd> TmuxNavigateRight<cr>", options)
vim.keymap.set("n", "<C-j>", "<cmd> TmuxNavigateDown<cr>", options)
vim.keymap.set("n", "<C-k>", "<cmd> TmuxNavigateUp<cr>", options)
