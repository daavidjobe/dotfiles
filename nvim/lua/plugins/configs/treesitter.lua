local options = {
  auto_install = true,
  ensure_installed = { "lua", "rust", "typescript", "jsonc", "http" },

  highlight = {
    enable = true,
    use_languagetree = true,
  },

  indent = { enable = true },
}

return options
