return {
  {
    "mason-org/mason-lspconfig.nvim",
    -- mason must put its binaries on PATH before any server is enabled
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "ts_ls",
          "html",
          "pyright",
          "eslint",
          "jdtls",
          "bashls",
          "azure_pipelines_ls",
          "clangd",
          "cmake",
          "dockerls",
          "gopls",
          "groovyls",
          "jinja_lsp",
          "kotlin_lsp",
          "pylsp",
          "sqlls",
          "yamlls"
        }
      })
    end
  },
  {
    "neovim/nvim-lspconfig",
  }
}
