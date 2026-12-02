-- Center screen when jumping
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search result (centered)' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous search result (centered)' })
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Half page down (centered)' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Half page up (centered)' })

-- Buffer navigation
vim.keymap.set('n', '<leader>bn', '<Cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bp', '<Cmd>bprevious<CR>', { desc = 'Previous buffer' })

-- Better window navigation
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Move to left window' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Move to bottom window' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Move to top window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Move to right window' })

-- Splitting and resizing
vim.keymap.set('n', '<leader>sv', '<Cmd>vsplit<CR>', { desc = 'Split window vertically' })
vim.keymap.set('n', '<leader>sh', '<Cmd>split<CR>', { desc = 'Split window horizontally' })
vim.keymap.set('n', '<leader><Up>', '<Cmd>resize -5<CR>', { desc = 'Increase window height' })
vim.keymap.set('n', '<leader><Down>', '<Cmd>resize +5<CR>', { desc = 'Decrease window height' })
vim.keymap.set('n', '<leader><Right>', '<Cmd>vertical resize +5<CR>', { desc = 'Decrease window width' })
vim.keymap.set('n', '<leader><Left>', '<Cmd>vertical resize -5<CR>', { desc = 'Increase window width' })

-- Better indenting in visual mode
vim.keymap.set('v', '<', '<gv', { desc = 'Indent left and reselect' })
vim.keymap.set('v', '>', '>gv', { desc = 'Indent right and reselect' })

vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Moves line down in visual mode' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Moves line up in visual mode' })

vim.keymap.set('x', '<leader>p', [["_dP]], { desc = 'Paste without replacing clipboard content' })
vim.keymap.set('v', 'p', '"_dp', { desc = 'Prevents pasting from replacing clibboard in visual mode' })
vim.keymap.set({ "n", "v" }, '<leader>d', [["_d]], { desc = 'Delete without putting into clipboard' })
vim.keymap.set('n', '<C-c>', ":nohl<CR>", { desc = 'Clear search highlights', silent = true })
vim.keymap.set('n', '<leader>s', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = 'Replace word under cursor globally' })

-- Better J bahaviour
vim.keymap.set('n', 'J', "mzJ`z", { desc = 'Join lines and keep cursor position' })

-- Quick config editing
vim.keymap.set('n', '<leader>rc', "<Cmd>e ~/.config/nvim/init.lua<CR>", { desc = 'Edit nvim config' })

vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Highlight yank

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})
