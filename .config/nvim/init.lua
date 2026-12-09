vim.g.mapleader = ' '

-- Plugins ---------------------------------------------------------------------
-- Update: :lua vim.pack.update(), review, :w

vim.pack.add({
  'https://github.com/rebelot/kanagawa.nvim',
  'https://github.com/nvim-lua/plenary.nvim', -- needed by telescope
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/stevearc/oil.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/stevearc/overseer.nvim',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/mfussenegger/nvim-dap',
  { src = 'https://github.com/igorlfs/nvim-dap-view', version = vim.version.range('1') },
  -- Releases come with the prebuilt fuzzy matcher
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1') },
})

-- Domains ---------------------------------------------------------------------

require('options')
require('appearance')
require('files')
require('git')
require('code')
require('languages')
require('debugging')
require('notes')
require('keymaps')
