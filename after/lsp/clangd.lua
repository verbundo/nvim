-- Merged on top of nvim-lspconfig's clangd defaults (Neovim 0.11+ `lsp/` runtime config)
return {
  cmd = {
    "clangd",
    "--background-index", -- index the whole project for references / workspace symbols
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders=true",
    -- let clangd ask Apple's clang for its system include paths
    "--query-driver=/usr/bin/clang*,/Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang*",
    "-j=8",
  },
}
