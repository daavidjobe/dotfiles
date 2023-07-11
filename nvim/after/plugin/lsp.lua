local lsp = require('lsp-zero').preset({})
local lspconfig = require 'lspconfig'
local cmp = require 'cmp'

-- lsp.preset('recommended')

lspconfig.lua_ls.setup {
  settings = {
    Lua = {
      diagnostics = {
        -- Get the language server to recognize the `vim` global
        globals = { 'vim' },
      },
    },
  },
}

lspconfig.denols.setup({
  root_dir = lspconfig.util.root_pattern("deno.json", "deno.jsonc"),
})

lspconfig.tsserver.setup({
  root_dir = lspconfig.util.root_pattern("package.json"),
  single_file_support = false
})


local keymap = vim.keymap.set

lsp.on_attach(function(client, bufnr)
  local opts = { buffer = bufnr, remap = false }
  keymap("n", "gd", function() vim.lsp.buf.definition() end, opts)
  keymap("n", "K", function() vim.lsp.buf.hover() end, opts)
  keymap("n", "<leader>dw", function() vim.lsp.buf.workspace_symbol() end, opts)
  keymap("n", "<leader>ds", function() vim.diagnostic.open_float() end, opts)
  keymap("n", "<leader>ca", function() vim.lsp.buf.code_action() end, opts)
  keymap("n", "<leader>vr", function() vim.lsp.buf.references() end, opts)
  keymap("n", "<leader>qq", function() vim.lsp.buf.hover() end, opts)
  keymap("i", "<C-i>", function() vim.lsp.buf.signature_help() end, opts)
  keymap("n", "<C-p>", cmp.mapping.select_prev_item, opts)
  keymap("n", "<C-n>", cmp.mapping.select_next_item, opts)

  if lspconfig.util.root_pattern("deno.json", "deno.jsonc")(vim.fn.getcwd()) then
    if client.name == "tsserver" then
      print "Deno project recognized. Stopping tsserver..."
      client.stop()
      return
    end
  end
end)

require("typescript").setup({
  disable_commands = false, -- prevent the plugin from creating Vim commands
  debug = false,            -- enable debug logging for commands
  go_to_source_definition = {
    fallback = true,        -- fall back to standard LSP definition on failure
  },
  single_file_support = false,
})

lsp.setup()
