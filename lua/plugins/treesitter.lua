return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    -- Treesitter
    require('nvim-treesitter').setup {
      install_dir = vim.fn.stdpath('data') .. '/site'
    }
    require('nvim-treesitter').install {
      'python', 'javascript', 'java', 'go', 'c', 'cpp', 'cmake', 'dockerfile', 'html', 'json', 'lua', 
      'make', 'sql', 'yaml'
    }
  end
}
