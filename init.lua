vim.env.CC = "gcc"
vim.env.CXX = "g++"
vim.env.CC_x86_64_pc_windows_msvc = "gcc"
vim.env.CXX_x86_64_pc_windows_msvc = "g++"

if vim.fn.has("win32") == 1 then
  -- Windows: Use PowerShell (pwsh if installed, otherwise Windows PowerShell)
  vim.opt.shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell"
  vim.opt.shellcmdflag = "-NoLogo -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
  vim.opt.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
  vim.opt.shellpipe = '2>&1 | %%{ "$_" } | Tee-Object %s; exit $LastExitCode'
  vim.opt.shellquote = ""
  vim.opt.shellxquote = ""
end

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)
vim.opt.autoindent = false

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("options")
require("keymaps")
-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    { import = "plugins" },
    { import = "plugins/lsp" }
  }
})

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP Actions with Telescope Integration',
  callback = function(event)
    local builtin = require('telescope.builtin')
    local opts = { buffer = event.buf }

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    -- Completion is provided by blink.cmp (lua/plugins/blink-cmp.lua)

    -- Inline parameter names / deduced types
    if client and client:supports_method('textDocument/inlayHint') then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end

    -- Fuzzy-searchable LSP navigation via Telescope
    vim.keymap.set('n', 'gd', builtin.lsp_definitions, opts)
    vim.keymap.set('n', 'gr', builtin.lsp_references, opts)
    vim.keymap.set('n', 'gi', builtin.lsp_implementations, opts)
    vim.keymap.set('n', '<leader>ds', builtin.lsp_document_symbols, opts)
    vim.keymap.set('n', '<leader>D', builtin.diagnostics, opts)

    -- Built-in LSP actions
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', '<leader>cf', function() vim.lsp.buf.format() end, opts)
    vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
    vim.keymap.set('n', '<leader>ih', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }), { bufnr = event.buf })
    end, opts)

    -- C/C++: jump between header and source
    if client and client.name == 'clangd' then
      vim.keymap.set('n', '<leader>h', '<cmd>LspClangdSwitchSourceHeader<cr>', opts)
    end
  end,
})

-- Nerd Font icons for diagnostics (sign column + inline prefix)
local diagnostic_icons = {
  [vim.diagnostic.severity.ERROR] = ' ',
  [vim.diagnostic.severity.WARN]  = ' ',
  [vim.diagnostic.severity.INFO]  = ' ',
  [vim.diagnostic.severity.HINT]  = '󰌵 ',
}

-- Show diagnostics inline (off by default since Neovim 0.11)
vim.diagnostic.config({
  signs = { text = diagnostic_icons },
  virtual_text = {
    spacing = 2,
    prefix = function(diagnostic) return diagnostic_icons[diagnostic.severity] end,
  },
  severity_sort = true,
  float = { border = 'rounded', source = true },
})

