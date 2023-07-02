local nvimtree = require 'nvim-tree'
nvimtree.setup({
  sort_by = "case_sensitive",
  root_dirs = { "Cargo.toml", "deno.json", "deno.jsonc" },
  renderer = {
    group_empty = true,
  },
  filters = {
    dotfiles = false,
  },
  git = {
    ignore = false,
  },
})

vim.keymap.set('n', '<leader>pv', ':NvimTreeToggle<cr>')
