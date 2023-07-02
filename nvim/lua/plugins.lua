return require "packer".startup(function(use)
  use "wbthomason/packer.nvim"

  use({ "catppuccin/nvim", as = "catppuccin" })
  use "f-person/auto-dark-mode.nvim"

  use "christoomey/vim-tmux-navigator"

  use { "nvim-treesitter/nvim-treesitter", { run = ":TSUpdate" } }

  use { "luochen1990/rainbow" }

  use { "rest-nvim/rest.nvim" }


  use { "airblade/vim-rooter" }

  use { "m4xshen/autoclose.nvim" }

  use {
    "nvim-telescope/telescope.nvim", tag = "0.1.0",
    requires = { { "nvim-lua/plenary.nvim" } }
  }

  use {
    "nvim-telescope/telescope-file-browser.nvim",
    requires = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" }
  }

  use {
    "nvim-telescope/telescope-project.nvim",
    requires = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" }
  }

  use {
    "VonHeikemen/lsp-zero.nvim",
    requires = {
      -- LSP Support
      { "neovim/nvim-lspconfig" },
      { "williamboman/mason.nvim" },
      { "williamboman/mason-lspconfig.nvim" },

      -- Autocompletion
      { "hrsh7th/nvim-cmp" },
      { "hrsh7th/cmp-buffer" },
      { "hrsh7th/cmp-path" },
      { "saadparwaiz1/cmp_luasnip" },
      { "hrsh7th/cmp-nvim-lsp" },
      { "hrsh7th/cmp-nvim-lua" },

      -- Snippets
      { "L3MON4D3/LuaSnip" },
      { "rafamadriz/friendly-snippets" },
    }
  }

  use { "jose-elias-alvarez/typescript.nvim" }
  use { "jose-elias-alvarez/null-ls.nvim" }

  use {
    "nvim-tree/nvim-tree.lua",
    requires = {
      "nvim-tree/nvim-web-devicons", -- optional, for file icons
    },
    tag = "nightly"                  -- optional, updated every week. (see issue #1193)
  }

  use { "akinsho/toggleterm.nvim", tag = "*" }

  use "amadeus/vim-mjml"
  use "vimwiki/vimwiki"

  use "nvim-lua/plenary.nvim"

  use { "tpope/vim-dispatch", opt = true, cmd = { "Dispatch", "Make", "Focus", "Start" } }
  use "tpope/vim-fugitive"
end)
