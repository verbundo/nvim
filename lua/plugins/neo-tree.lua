return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons", -- optional, but recommended
  },
  lazy = false, -- neo-tree will lazily load itself
  config = function()
    -- Neotree
    vim.keymap.set('n', '<leader>n', ':Neotree filesystem reveal left toggle<CR>')
    require("neo-tree").setup({
      enable_git_status = true,
      enable_diagnostics = true,
      filesystem = {
        filtered_items = {
          visible = true,        -- Show filtered items dimmed instead of completely hidden
          hide_dotfiles = false, -- Always show dotfiles (like .gitignore, .env, .github)
          hide_gitignored = false, -- Optional: also show gitignored files (like target/ or node_modules/)
        },
      },
      window = {
        position = "left",
        width = 30,
      }
    })
  end
}
