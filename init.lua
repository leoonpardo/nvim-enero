
vim.opt.termguicolors = true
vim.opt.background = "dark" -- o "light", según tu terminal
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

-- Carga de módulos personalizados (asegúrate de que existan en lua/)
require('buscar')
require('toggle')
require('fzfConf')
require('neotree')
require('sqlServer')
require('lspx')
require("treesitter")
require("numera_relativa")
require("flashx")
require('basicSetup')
require('git_net')
-- Configuración de plugins con packer
require('packer').startup(function(use)
  use 'wbthomason/packer.nvim'     -- Packer se gestiona a sí mismo
    use({
  "folke/flash.nvim",
  config = function()
    require("flash").setup({
      mappings = false, -- Desactiva mapeos globales
      modes = {
        char = {
          enabled = false, -- Esto evita que 't', 'f', etc. activen flash
        },
      },
    })
  end,
})
use{
  "nvim-treesitter/nvim-treesitter",
  branch = "master",
  lazy = false,
}
use 'rebelot/kanagawa.nvim'
use {
  "nvim-treesitter/nvim-treesitter-context",
  config = function()
    require("treesitter-context").setup{}
  end
}
use({
  "L3MON4D3/LuaSnip", -- motor de snippets moderno
  requires = { "rafamadriz/friendly-snippets" }, -- colección gigante de snippets
  config = function()
    -- Carga los snippets estilo VSCode (como los de HTML)
    require("luasnip.loaders.from_vscode").lazy_load()
  end,
})

use 'neovim/nvim-lspconfig'
use {
  'williamboman/mason.nvim'
}
use 'williamboman/mason-lspconfig.nvim'

use {
  "SmiteshP/nvim-navic",
  requires = "neovim/nvim-lspconfig"
}
-- Autocompletado
use 'saadparwaiz1/cmp_luasnip'
  use 'hrsh7th/nvim-cmp'
  use 'hrsh7th/cmp-buffer'
  use 'hrsh7th/cmp-nvim-lsp'
  -- Indentación visual
  use {
    "lukas-reineke/indent-blankline.nvim",
    config = function()
      require("ibl").setup({
        indent = { char = "│" },
        scope = { enabled = false },
        exclude = {
          filetypes = { "help", "terminal", "dashboard", "lazy" },
        },
      })
    end
  }

  -- FZF con Lua
  use {
    "ibhagwan/fzf-lua",
    requires = { "nvim-tree/nvim-web-devicons" }
  }
  -- Explorador de archivos
    use {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    requires = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- opcional, para íconos bonitos
      "MunifTanjim/nui.nvim",
    }
  }
  

  
end)
