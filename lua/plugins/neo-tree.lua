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

    -- Share the sidebar's width and open/closed state across tabs for the rest of the session
    -- (both reset on restart)
    local saved_width = nil
    local tree_open = false
    local function is_neotree_win(winid)
      return vim.api.nvim_win_is_valid(winid)
        and vim.bo[vim.api.nvim_win_get_buf(winid)].filetype == "neo-tree"
    end
    local function tab_tree_win(tab)
      for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(tab or 0)) do
        if is_neotree_win(winid) then return winid end
      end
    end
    -- True if the tab still has a regular window besides the tree (i.e. the tree is not closing with its tab)
    local function tab_has_other_windows(tab)
      for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(tab or 0)) do
        if not is_neotree_win(winid) and vim.api.nvim_win_get_config(winid).relative == "" then return true end
      end
      return false
    end

    local width_group = vim.api.nvim_create_augroup("neotree-remember-width", { clear = true })
    -- On entering a tab, bring its tree in line with the shared state: open/close it and apply the width
    vim.api.nvim_create_autocmd("TabEnter", {
      group = width_group,
      callback = function()
        vim.schedule(function()
          local winid = tab_tree_win(0)
          if tree_open and not winid then
            vim.cmd("Neotree filesystem show left") -- `show` keeps the cursor in the file window
          elseif not tree_open and winid then
            vim.cmd("Neotree close")
          elseif winid and saved_width and vim.api.nvim_win_get_width(winid) ~= saved_width then
            vim.api.nvim_win_set_width(winid, saved_width)
          end
        end)
      end,
    })
    vim.api.nvim_create_autocmd("WinResized", {
      group = width_group,
      callback = function()
        for _, winid in ipairs(vim.v.event.windows or {}) do
          if is_neotree_win(winid) then
            saved_width = vim.api.nvim_win_get_width(winid)
          end
        end
      end,
    })

    require("neo-tree").setup({
      -- When only the tree is left in a tab (file closed), close it too, which closes the tab
      close_if_last_window = true,
      event_handlers = {
        {
          event = "neo_tree_window_before_close",
          handler = function(args)
            if args and args.winid and is_neotree_win(args.winid) then
              saved_width = vim.api.nvim_win_get_width(args.winid)
            end
            -- Closed by the user (not just going away together with its tab) -> closed everywhere
            if tab_has_other_windows(0) then
              tree_open = false
            end
          end,
        },
        {
          event = "neo_tree_window_after_open",
          handler = function(args)
            tree_open = true
            if saved_width and args and args.winid and vim.api.nvim_win_is_valid(args.winid) then
              vim.api.nvim_win_set_width(args.winid, saved_width)
            end
          end,
        },
      },
      enable_git_status = true,
      enable_diagnostics = true,
      filesystem = {
        -- Reveal and highlight the active file whenever the current buffer changes (Telescope, gd, :e, ...)
        follow_current_file = {
          enabled = true,
          leave_dirs_open = false, -- collapse folders that were auto-expanded once you move away
        },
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
