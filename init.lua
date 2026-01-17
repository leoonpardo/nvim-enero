
vim.cmd.colorscheme("lunaperche")

vim.opt.termguicolors = true
vim.opt.background = "dark" -- o "light", según tu terminal
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

if vim.g.neovide then
  vim.o.guifont = "VictorMono Nerd Font:h13"
end
-- Carga de módulos personalizados (asegúrate de que existan en lua/)
require('basicSetup')
require('buscar')
require('toggle')
require('fzfConf')
require('neotree')
require('sqlServer')
require('lspx')
require("treesitter")
require("numera_relativa")
-- Configuración de plugins con packer
require('packer').startup(function(use)
  use 'wbthomason/packer.nvim'     -- Packer se gestiona a sí mismo
use{
  "nvim-treesitter/nvim-treesitter",
  branch = "master",
  lazy = false,
}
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
