return {
  'nvim-telescope/telescope.nvim', version = '*',
  dependencies = {
      'nvim-lua/plenary.nvim',
      -- optional but recommended
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
  },
  config = function()
    -- "filename_first" splits paths on the OS separator, but git_status builds its
    -- paths from `git status`, which always prints "/". On Windows that leaves the
    -- path unsplit, so it is shown as-is. This version accepts either separator.
    local function git_filename_first(opts, path)
      local norm = (path:gsub("\\", "/"))
      local cwd = opts.cwd and opts.cwd:gsub("\\", "/"):gsub("/$", "")
      if cwd and norm:sub(1, #cwd + 1):lower() == (cwd .. "/"):lower() then
        norm = norm:sub(#cwd + 2)
      end
      local dir, name = norm:match("^(.*)/([^/]+)$")
      if not dir then return norm end
      local display = name .. " " .. dir
      return display, { { { #name, #display }, "TelescopeResultsComment" } }
    end

    -- Git reports the repo root as "C:/...", which telescope mistakes for a URI (like
    -- "file:/...") and then skips path_display entirely. "C:\..." is recognised as a path.
    if vim.fn.has("win32") == 1 then
      local make_entry = require("telescope.make_entry")
      local gen_from_git_status = make_entry.gen_from_git_status
      make_entry.gen_from_git_status = function(opts)
        opts = vim.tbl_extend("force", {}, opts or {})
        opts.cwd = opts.cwd and opts.cwd:gsub("/", "\\") or nil
        return gen_from_git_status(opts)
      end
    end

    -- By default the status icons only get a dim diff background; use bright text colours.
    -- Reapplied on ColorScheme because switching schemes clears highlights.
    local function set_git_status_highlights()
      for name, link in pairs({ Add = "Added", Change = "Changed", Delete = "DiagnosticError", Untracked = "Added" }) do
        vim.api.nvim_set_hl(0, "TelescopeResultsDiff" .. name, { link = link })
      end
    end
    set_git_status_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("telescope-git-status-highlights", { clear = true }),
      callback = set_git_status_highlights,
    })

    -- Discard the unstaged changes of the selected file in the git_status picker.
    -- Staged changes are kept, and untracked files are never touched.
    local function git_discard_unstaged(prompt_bufnr)
      local action_state = require("telescope.actions.state")
      local entry = action_state.get_selected_entry()
      if not entry then return end
      local picker = action_state.get_current_picker(prompt_bufnr)
      local file, status = entry.value, entry.status

      if status == "??" then
        return vim.notify(file .. " is untracked, so there is nothing to restore", vim.log.levels.WARN)
      elseif status == "DD" or status:find("U") then
        return vim.notify(file .. " has merge conflicts; resolve them first", vim.log.levels.WARN)
      elseif not status:sub(2, 2):match("[MDT]") then
        return vim.notify(file .. " has no unstaged changes", vim.log.levels.WARN)
      end

      -- Default is "No", so a stray <CR> or <Esc> discards nothing
      if vim.fn.confirm("Discard changes to " .. file .. "?", "&Yes\n&No", 2) ~= 1 then return end

      -- --literal-pathspecs: names like "[id].ts" must not act as patterns matching other files
      local res = vim.system(
        { "git", "--literal-pathspecs", "restore", "--worktree", "--", file },
        { cwd = picker.cwd, text = true }
      ):wait()
      if res.code ~= 0 then
        return vim.notify("git restore failed:\n" .. vim.trim(res.stderr or ""), vim.log.levels.ERROR)
      end

      -- Reload the file if it is open. A bare :checktime may be postponed, so name the buffer.
      local path = vim.fs.normalize(entry.path):lower()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.fs.normalize(vim.api.nvim_buf_get_name(buf)):lower() == path then
          vim.cmd("checktime " .. buf)
        end
      end

      -- Reload the list, keeping the cursor on the same row
      local row = picker:get_selection_row()
      local callbacks = { unpack(picker._completion_callbacks) }
      picker:register_completion_callback(function(self)
        self:set_selection(row)
        self._completion_callbacks = callbacks
      end)
      picker:refresh(require("telescope.finders").new_oneshot_job(
        { "git", "status", "-z", "-uall", "--", "." },
        { cwd = picker.cwd, entry_maker = picker.finder.entry_maker, split_char = "\0" }
      ), { reset_prompt = false })
    end

    require("telescope").setup({
      defaults = {
        -- Show "file.lua  path/to/dir" so the filename stays visible in narrow result panes
        path_display = { "filename_first" },
      },
      pickers = {
        find_files = {
          layout_config = {
            width = 0.99,
            preview_width = 0.65,
          },
        },
        git_status = {
          path_display = git_filename_first,
          mappings = {
            i = { ["<C-z>"] = git_discard_unstaged },
            n = { ["<C-z>"] = git_discard_unstaged },
          },
          -- Same letters as `git status --short`: 1st column = staged, 2nd = not staged
          git_icons = {
            added = "A",
            changed = "M",
            deleted = "D",
            renamed = "R",
            copied = "C",
            unmerged = "U",
            untracked = "?",
          },
          layout_config = {
            width = 0.99,
            preview_width = 0.65,
          },
        },
        git_commits = {
          layout_config = {
            width = 0.99,
            preview_width = 0.65,
          },
        },
        live_grep = {
          layout_config = {
            width = 0.99,
            preview_width = 0.65,
          },
        },
      },
    })
    local builtin = require("telescope.builtin")

    -- Replacement for telescope's git_status previewer, which runs only
    -- `git diff HEAD -- file` and shows a blank pane when that prints nothing:
    --   * "AD" files (staged as new, then deleted from disk)
    --   * repos with no commits yet (HEAD doesn't exist; the error goes to stderr)
    --   * untracked directories, e.g. a nested git repo ("?? dir/")
    --   * changes with no textual diff
    -- This version falls back to something useful, or says why the diff is empty.
    local function git_status_previewer(root)
      local previewers = require("telescope.previewers")
      local putils = require("telescope.previewers.utils")
      local conf = require("telescope.config").values

      local function git(args, cb)
        vim.system(vim.list_extend({ "git", "--no-pager" }, args), { cwd = root, text = true }, function(res)
          vim.schedule(function() cb(res) end)
        end)
      end

      local function show(bufnr, lines, ft)
        if not vim.api.nvim_buf_is_valid(bufnr) then return end
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
        if ft then putils.highlighter(bufnr, ft) end
      end

      local function split(s) return vim.split(vim.trim(s or ""), "\n") end

      return previewers.new_buffer_previewer({
        title = "Git File Diff Preview",
        define_preview = function(self, entry)
          local bufnr, status, file = self.state.bufnr, entry.status, entry.value

          if vim.fn.isdirectory(entry.path) == 1 then
            local lines = { "Untracked directory (often a nested git repository):", "" }
            for _, name in ipairs(vim.fn.readdir(entry.path)) do table.insert(lines, "  " .. name) end
            return show(bufnr, lines)
          end

          if status == "??" or status == "A " then
            if vim.fn.getfsize(entry.path) == 0 then
              return show(bufnr, { "(empty file)" })
            end
            return conf.buffer_previewer_maker(entry.path, bufnr, { bufname = self.state.bufname, winid = self.state.winid })
          end

          git({ "rev-parse", "--verify", "--quiet", "HEAD" }, function(head)
            -- No commits yet: diff against the empty tree instead of HEAD
            local base = head.code == 0 and "HEAD" or "4b825dc642cb6eb9a060e54bf8d69288fbee4904"
            git({ "diff", base, "--", file }, function(res)
              if vim.trim(res.stdout or "") ~= "" then
                return show(bufnr, split(res.stdout), "diff")
              end
              if res.code ~= 0 then
                return show(bufnr, vim.list_extend({ "git diff failed:", "" }, split(res.stderr)))
              end
              if status == "AD" then
                return git({ "show", ":" .. file }, function(staged)
                  show(bufnr, vim.list_extend({ "Staged as new file, then deleted from disk. Staged content:", "" }, split(staged.stdout)))
                end)
              end
              show(bufnr, {
                "git status reports '" .. status .. "', but `git diff " .. base .. "` shows no changes.",
                "",
                "Usually line-ending (CRLF/LF) or .gitattributes normalization,",
                "or the index was stale. Running `git add --renormalize .` or `git status` may clear it.",
              })
            end)
          end)
        end,
      })
    end

    local function git_status()
      local root = vim.trim(vim.fn.system({ "git", "rev-parse", "--show-toplevel" }))
      if vim.v.shell_error ~= 0 then
        return builtin.git_status()
      end
      builtin.git_status({ cwd = root, previewer = git_status_previewer(root) })
    end
    vim.api.nvim_create_user_command("GitStatus", git_status, { desc = "Telescope git status with better preview" })
    vim.keymap.set('n', '<leader>gs', git_status, { desc = 'Telescope git status' })

    vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
    vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
    vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
    vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
  end
}

