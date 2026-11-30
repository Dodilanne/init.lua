do -- foundation
  vim.loader.enable()

  vim.g.mapleader = " "
  vim.g.maplocalleader = ","

  vim.g.have_nerd_font = false

  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.mouse = "a"
  vim.o.breakindent = true
  vim.o.undofile = true
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.signcolumn = "yes"
  vim.o.updatetime = 250
  vim.o.timeoutlen = 750
  vim.o.splitright = true
  vim.o.splitbelow = true
  vim.o.list = true
  vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
  vim.o.inccommand = "split"
  vim.o.cursorline = true
  vim.o.scrolloff = 4
  vim.o.confirm = true
  vim.o.winborder = "single"
  vim.o.shell = "env NVIM_SHELL_ALIASES=1 zsh"
  vim.o.shellpipe = "2>&1| tee"
  vim.o.shellredir = ">%s 2>&1"

  vim.opt.foldmethod = "marker"
  vim.opt.foldmarker = "//#region,//#endregion"
  vim.opt.foldlevel = 99
  vim.opt.foldlevelstart = 99
  vim.opt.foldenable = true

  vim.filetype.add({
    extension = {
      fs = "glsl",
      vs = "glsl",
      ak = "aiken",
    },
  })

  vim.opt.tabstop = 4
  vim.opt.softtabstop = 4
  vim.opt.shiftwidth = 4
  vim.opt.expandtab = true

  vim.keymap.set("x", "#", function()
    local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
    for i, l in ipairs(lines) do
      lines[i] = vim.fn.escape(l, [[\/.*$^~[]])
    end
    local pat = table.concat(lines, [[\n]]):gsub("%s+", [[\s*]])
    vim.fn.setreg("/", pat)
    vim.o.hlsearch = true
    vim.api.nvim_feedkeys(vim.keycode("<Esc>") .. "n", "n", false)
  end)

  vim.keymap.set("n", "<leader>P", function()
    local path = vim.fn.expand("%")
    vim.fn.setreg("+", path)
    vim.notify("Copied to system clipboard: " .. path)
  end, { desc = "Copy current buffer path to system clipboard" })

  vim.keymap.set("t", "<C-Space>", "<C-\\><C-n>", { desc = "Exit term mode" })

  vim.keymap.set("n", "<leader>tn", "<cmd>tabnew<cr>", { desc = "New tab" })
  vim.keymap.set("n", "<leader>tl", "<cmd>tabnext<cr>", { desc = "Next tab" })
  vim.keymap.set("n", "<leader>th", "<cmd>tabprevious<cr>", { desc = "Previous tab" })
  vim.keymap.set("n", "<leader>tc", "<cmd>tabclose<cr>", { desc = "Close tab" })

  vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move line down" })
  vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move line up" })
  vim.keymap.set("v", ">", ">gv", { desc = "Indent selection" })
  vim.keymap.set("v", "<", "<gv", { desc = "Deindent selection" })

  vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Write file" })
  vim.keymap.set("n", "<leader>z", "<cmd>wa<cr><cmd>q<cr>", { desc = "Write all then quit" })

  vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

  vim.keymap.set({ "n", "v", "i" }, "<C-b>", "<C-a>", { desc = "Increment number" })

  vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Paste without yanking" })
  vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to clipboard" })
  vim.keymap.set({ "n", "v" }, "<leader>Y", [["+Y]], { desc = "Yank line to clipboard" })

  vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines keeping cursor position" })
  vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
  vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })
  vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result centered" })
  vim.keymap.set("n", "N", "Nzzzv", { desc = "Prev search result centered" })

  vim.keymap.set("n", "<leader>q", function()
    for _, win in pairs(vim.fn.getwininfo()) do
      if win["quickfix"] == 1 then
        vim.cmd("cclose")
        return
      end
    end
    if vim.tbl_isempty(vim.fn.getqflist()) then
      print("quickfix list is empty")
    else
      vim.cmd("copen")
    end
  end, { desc = "Toggle quickfix list" })

  vim.diagnostic.config({
    update_in_insert = false,
    severity_sort = true,
    float = { border = "single", source = true },
    underline = true,
    virtual_text = false,
  })
  local grp = vim.api.nvim_create_augroup("DiagnosticInsertToggle", { clear = true })
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = grp,
    callback = function()
      vim.diagnostic.hide()
    end,
  })
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = grp,
    callback = function()
      vim.diagnostic.show()
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    callback = function()
      vim.opt_local.formatoptions:remove({ "r", "o" })
    end,
  })

  vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("dodi-highlight-yank", { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  local g = vim.api.nvim_create_augroup("EnvNowrap", { clear = true })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = g,
    pattern = ".env*",
    command = "setlocal nowrap",
  })
  vim.api.nvim_create_autocmd("BufLeave", {
    group = g,
    pattern = ".env*",
    command = "setlocal wrap",
  })
end

local function gh(repo)
  return "https://github.com/" .. repo
end

-- Prefill the next opened mini.pick picker with `query`.
local function set_next_picker_query(query)
  vim.api.nvim_create_autocmd("User", {
    pattern = "MiniPickStart",
    once = true,
    callback = function()
      require("mini.pick").set_picker_query({ query })
    end,
  })
end

do -- tuis
  local function open_tui(cmd)
    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_open_win(buf, true, {
      relative = "editor",
      width = vim.o.columns - 2,
      height = vim.o.lines - 2,
      row = 1,
      col = 1,
      style = "minimal",
      border = "rounded",
    })
    vim.fn.jobstart(cmd, {
      term = true,
      on_exit = function()
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
      end,
    })

    vim.cmd("startinsert")
  end

  vim.keymap.set("n", "<leader>gu", function()
    open_tui("lazygit")
  end, { desc = "Open lazygit" })

  vim.keymap.set("n", "<leader>gc", function()
    local current_file_path = vim.fn.expand("%:p")
    open_tui({ "lazygit", "--filter", current_file_path })
  end, { desc = "Open lazygit at current file" })
end

do -- plugins
  vim.pack.add({ gh("christoomey/vim-tmux-navigator") })
  if vim.env.REX_SESSION and not vim.env.TMUX then
    vim.g.tmux_navigator_no_mappings = 1
    for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
      vim.keymap.set("n", "<C-" .. key .. ">", function()
        local window = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        if vim.api.nvim_get_current_win() ~= window then
          return
        end
        vim.system({ "rex", "api", "call", "-s", vim.env.REX_SESSION, "session.focus_direction", vim.json.encode({ direction = direction }) })
      end)
    end
  end

  vim.pack.add({ gh("tpope/vim-abolish") })

  do -- guess-indent
    vim.pack.add({ gh("nmac427/guess-indent.nvim") })
    require("guess-indent").setup({})
  end

  do -- octo
    vim.pack.add({
      { src = gh("nvim-tree/nvim-web-devicons") },
      { src = gh("nvim-lua/plenary.nvim") },
      { src = gh("pwntester/octo.nvim") },
    })
    require("octo").setup({
      picker = "default",
    })
  end

  do -- spectre
    vim.pack.add({
      { src = gh("nvim-lua/plenary.nvim") },
      { src = gh("nvim-pack/nvim-spectre") },
    })
    require("spectre").setup({
      replace_engine = { sed = { cmd = "sed", args = { "-i", "", "-E" } } },
    })
    vim.keymap.set("n", "<leader><s-r>", function()
      require("spectre").toggle()
    end, { desc = "Search and replace" })
  end

  do -- obsidian
    vim.pack.add({
      { src = gh("nvim-lua/plenary.nvim") },
      { src = gh("epwalsh/obsidian.nvim") },
    })

    require("obsidian").setup({
      templates = { subdir = "_templates" },
      daily_notes = { folder = "daily", template = "daily.md" },
      workspaces = { { name = "personal", path = "~/Documents/vaults/personal" } },
      open_notes_in = "hsplit",
      ui = { enable = false },
    })

    vim.keymap.set("n", "<leader>on", "<cmd>ObsidianToday<cr>", { desc = "Open today's daily note" })
    vim.keymap.set("n", "<leader>oy", "<cmd>ObsidianYesterday<cr>", { desc = "Open yesterday's daily note" })
    vim.keymap.set("n", "<leader>ot", "<cmd>ObsidianTomorrow<cr>", { desc = "Open tomorrow's daily note" })
    vim.keymap.set("n", "<leader>oc", "<cmd>ObsidianToggleCheckbox<cr>", { desc = "Cycle through checkbox options" })
  end

  do -- dap
    vim.pack.add({
      { src = gh("mfussenegger/nvim-dap") },
      { src = gh("nvim-neotest/nvim-nio") },
      { src = gh("rcarriga/nvim-dap-ui") },
    })

    local dap = require("dap")

    dap.configurations.odin = {
      {
        type = "lldb",
        name = "Attach to process",
        request = "attach",
        mode = "local",
        pid = function()
          local base = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
          set_next_picker_query(base)
          return require("dap.utils").pick_process()
        end,
      },
      {
        name = "Build & launch",
        type = "lldb",
        request = "launch",
        program = function()
          local out = vim.fn.system("odin build . -debug -o:none -out:main")
          if vim.v.shell_error ~= 0 then
            vim.notify(out, vim.log.levels.ERROR)
            return nil
          end
          return vim.fn.getcwd() .. "/main"
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
        args = {},
      },
    }
    dap.configurations.go = {
      {
        type = "delve",
        name = "Attach to process",
        request = "attach",
        mode = "local",
        processId = function()
          local base = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
          set_next_picker_query(base)
          return require("dap.utils").pick_process()
        end,
      },
    }

    -- adapters
    dap.adapters.lldb = {
      type = "executable",
      command = "/opt/homebrew/opt/llvm/bin/lldb-dap",
      name = "lldb",
    }
    dap.adapters.delve = function(callback, config)
      if config.mode == "remote" and config.request == "attach" then
        callback({
          type = "server",
          host = config.host or "127.0.0.1",
          port = config.port or "38697",
        })
      else
        callback({
          type = "server",
          port = "${port}",
          executable = {
            command = "dlv",
            args = { "dap", "-l", "127.0.0.1:${port}", "--log", "--log-output=dap" },
            detached = vim.fn.has("win32") == 0,
          },
        })
      end
    end

    local function focus_repl_if_open()
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].filetype == "dap-repl" then
          vim.api.nvim_set_current_win(win)
          vim.cmd("normal! G")
          vim.cmd("startinsert")
          return
        end
      end
    end

    dap.listeners.before.event_initialized["open_repl_on_start"] = function()
      dap.repl.open()
      focus_repl_if_open()
    end

    vim.keymap.set("n", "<leader>bn", "<cmd>DapNew<cr>", { desc = "New session" })
    vim.keymap.set("n", "<leader>br", function()
      dap.repl.toggle()
      focus_repl_if_open()
    end, { desc = "Toggle REPL" })
    vim.keymap.set("n", "<leader>bb", "<cmd>DapToggleBreakpoint<cr>", { desc = "Toggle breakpoint" })
    vim.keymap.set("n", "<leader>bc", "<cmd>DapContinue<cr>", { desc = "Continue" })
    vim.keymap.set("n", "<leader>bd", "<cmd>DapClearBreakpoints<cr>", { desc = "Clear breakpoints" })
    vim.keymap.set("n", "<leader>bi", "<cmd>DapStepInto<cr>", { desc = "Step into" })
    vim.keymap.set("n", "<leader>bo", "<cmd>DapStepOver<cr>", { desc = "Step over" })
    vim.keymap.set("n", "<leader>be", "<cmd>DapStepOut<cr>", { desc = "Step out" })
    vim.keymap.set("n", "<leader>bh", function()
      require("dap.ui.widgets").hover()
    end, { desc = "Hover" })
    vim.keymap.set("n", "<leader>bu", function()
      require("dapui").toggle()
    end, { desc = "UI" })

    require("dapui").setup()
  end

  do -- harpoon
    vim.pack.add({
      { src = gh("nvim-lua/plenary.nvim") },
      { src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },
    })

    local harpoon = require("harpoon")
    harpoon:setup({
      settings = {
        save_on_ui_close = true,
        save_on_toggle = true,
      },
    })

    local harpoon_extensions = require("harpoon.extensions")
    harpoon:extend(harpoon_extensions.builtins.highlight_current_file())

    vim.keymap.set("n", "<leader>hg", function()
      harpoon:list():add()
    end, { desc = "Harpoon add file" })
    vim.keymap.set("n", "<leader>he", function()
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end, { desc = "Harpoon menu" })
    for idx, key in pairs({ "a", "r", "s", "t", "z", "x", "c", "d", "v" }) do
      vim.keymap.set("n", "<leader>h" .. key, function()
        harpoon:list():select(idx)
      end, { desc = "Harpoon select " .. idx })
    end
  end

  do -- auto-session
    vim.pack.add({ gh("rmagatti/auto-session") })
    require("auto-session").setup()
  end

  do -- undotree
    vim.pack.add({ gh("mbbill/undotree") })
    vim.keymap.set("n", "<leader>u", "<cmd>UndotreeToggle<cr>", { desc = "Toggle undo tree" })
    vim.g.undotree_SplitWidth = 40
    vim.g.undotree_WindowLayout = 3
    vim.g.undotree_SetFocusWhenToggle = 1
  end

  do -- mini
    vim.pack.add({ gh("nvim-mini/mini.nvim") })
    require("mini.extra").setup()
    require("mini.align").setup()
    require("mini.operators").setup()
    require("mini.splitjoin").setup({ mappings = { toggle = "g<s-s>" } })
    require("mini.surround").setup()
    require("mini.bracketed").setup({
      comment = { suffix = "" },
      diagnostic = { options = { float = false } },
    })
    require("mini.icons").setup()
    require("mini.misc").setup()
    require("mini.clue").setup({
      triggers = {
        { mode = "n", keys = "g" },
        { mode = "n", keys = "z" },
        { mode = "n", keys = "<leader>" },
        { mode = "n", keys = "<C-w>" },
        { mode = "i", keys = "<C-x>" },
        { mode = "c", keys = "<C-r>" },
        { mode = "n", keys = '"' },
        { mode = "i", keys = "<C-r>" },
      },
      clues = {
        { mode = "n", keys = "<leader>g", desc = "+Git" },
        { mode = "n", keys = "<leader>h", desc = "+Harpoon" },
        { mode = "n", keys = "<leader>o", desc = "+Obsidian" },
        { mode = "n", keys = "<leader>T", desc = "+Tasks" },
        { mode = "n", keys = "<leader>t", desc = "+Tabs & Toggles" },
        { mode = "n", keys = "<leader>b", desc = "+Debug" },
        require("mini.clue").gen_clues.g(),
        require("mini.clue").gen_clues.builtin_completion(),
        require("mini.clue").gen_clues.marks(),
        require("mini.clue").gen_clues.square_brackets(),
        require("mini.clue").gen_clues.registers(),
        require("mini.clue").gen_clues.windows(),
        require("mini.clue").gen_clues.z(),
      },
      window = { delay = 500, config = { width = "auto" } },
    })

    do -- files
      require("mini.files").setup({
        mappings = { go_in_plus = "<enter>" },
        windows = { preview = true, width_preview = 80 },
      })
      vim.keymap.set("n", "<leader>e", function()
        require("mini.files").open(vim.api.nvim_buf_get_name(0), false)
      end, { desc = "File explorer" })
      vim.keymap.set("n", "<leader><s-e>", function()
        require("mini.files").open(nil, false)
      end, { desc = "File explorer (cwd)" })
    end

    do -- pick
      local run_keys = function(keys, rep)
        vim.api.nvim_input(string.rep(keys, rep or 1))
      end

      local move_caret = function(next_caret)
        local caret = MiniPick.get_picker_state().caret
        local query = MiniPick.get_picker_query()
        next_caret = math.max(1, math.min(next_caret, #query + 1))
        local move = next_caret - caret
        run_keys(move >= 0 and "<Right>" or "<Left>", math.abs(move))
      end

      local prev_word_regex = vim.regex([=[\([^[:keyword:][:space:]]\+\|\k\+\)\s*$]=])
      local next_word_regex = vim.regex([=[^\([^[:keyword:][:space:]]\+\|\k\+\)\s*]=])

      require("mini.pick").setup({
        mappings = {
          mark_all = "<M-a>",
          caret_start = {
            char = "<Home>",
            func = function()
              move_caret(1)
            end,
          },
          caret_end = {
            char = "<End>",
            func = function()
              move_caret(math.huge)
            end,
          },
          prev_word = {
            char = "<C-Left>",
            func = function()
              local query = MiniPick.get_picker_query()
              local query_str = table.concat(query or {})
              local caret = MiniPick.get_picker_state().caret
              local from, _ = prev_word_regex:match_str(string.sub(query_str, 1, caret - 1))
              local prev_word_start = from and from + 1 or nil
              move_caret(prev_word_start or 1)
            end,
          },
          next_word = {
            char = "<C-Right>",
            func = function()
              local query = MiniPick.get_picker_query()
              local query_str = table.concat(query or {})
              local caret = MiniPick.get_picker_state().caret
              local _, to = next_word_regex:match_str(string.sub(query_str, caret))
              local next_word_start = to and to + caret or nil
              move_caret(next_word_start or #query_str + 1)
            end,
          },
        },
      })

      require("mini.pick").registry.dir = function()
        return require("mini.pick").start({
          source = {
            name = "Choose a directory",
            items = function()
              return vim.fn.systemlist({ "fd", "--type", "d" })
            end,
            choose = function() end,
          },
        })
      end

      vim.keymap.set("n", "<leader>f", function()
        require("mini.pick").builtin.files({ tool = "git" })
      end, { desc = "Pick files (git)" })
      vim.keymap.set("n", "<leader><s-f>", function()
        local dir = require("mini.pick").registry.dir()
        if dir then
          require("mini.pick").builtin.files(nil, { source = { cwd = dir } })
        end
      end, { desc = "Pick files in directory" })
      vim.keymap.set("n", "<leader>/", function()
        require("mini.pick").builtin.grep_live()
      end, { desc = "Grep live" })
      vim.keymap.set("n", "<leader>?", function()
        local dir = require("mini.pick").registry.dir()
        if dir then
          require("mini.pick").builtin.grep_live(nil, { source = { cwd = dir } })
        end
      end, { desc = "Grep live in directory" })
      vim.keymap.set("x", "<leader>/", function()
        vim.cmd('noautocmd normal! "vy')
        set_next_picker_query(vim.fn.getreg("v"))
        require("mini.pick").builtin.grep_live()
      end, { desc = "Grep live (selection)" })
      vim.keymap.set("n", "<leader>.", function()
        require("mini.pick").builtin.cli({ command = { "rg", "--files", "-g", "**/.*" } })
      end, { desc = "Pick dotfiles" })
      vim.keymap.set("n", "<leader><leader>f", function()
        require("mini.pick").builtin.cli({
          command = { "rg", "--files", "--hidden", "--no-ignore", "--glob", "!**/.git", "--glob", "!**/node_modules" },
        })
      end, { desc = "Pick all files (no ignore)" })
      vim.keymap.set("n", "<leader><leader>/", function()
        vim.env.RIPGREP_CONFIG_PATH = vim.fn.stdpath("config") .. "/ripgrep-no-ignore.conf"
        vim.api.nvim_create_autocmd("User", {
          pattern = "MiniPickStop",
          once = true,
          callback = function()
            vim.env.RIPGREP_CONFIG_PATH = nil
          end,
        })
        require("mini.pick").builtin.grep_live()
      end, { desc = "Grep live (no ignore)" })
      vim.keymap.set("n", "<leader>m", function()
        require("mini.pick").builtin.help()
      end, { desc = "Pick help tags" })
      vim.keymap.set("n", "<leader>k", function()
        require("mini.extra").pickers.keymaps()
      end, { desc = "Pick keymaps" })
      vim.keymap.del("n", "grr")
      vim.keymap.set("n", "gr", function()
        require("mini.extra").pickers.lsp({ scope = "references" })
      end, { desc = "Pick symbol references" })
      vim.keymap.set("n", "<leader>gh", function()
        require("mini.extra").pickers.git_hunks()
      end, { desc = "Pick git hunks" })
      vim.keymap.set("n", "<leader>d", function()
        require("mini.extra").pickers.diagnostic({ scope = "current" })
      end, { desc = "Pick diagnostics (buffer)" })
      vim.keymap.set("n", "<leader><s-d>", function()
        require("mini.extra").pickers.diagnostic({ scope = "all" })
      end, { desc = "Pick diagnostics (all)" })
      vim.keymap.set("n", "<leader>ts", function()
        require("mini.extra").pickers.treesitter()
      end, { desc = "Pick treesitter symbols" })
      vim.keymap.set("n", "<leader>s", function()
        require("mini.extra").pickers.lsp({ scope = "document_symbol" })
      end, { desc = "Pick document symbols" })
      vim.keymap.set("n", "<leader><s-s>", function()
        require("mini.extra").pickers.lsp({ scope = "workspace_symbol_live" })
      end, { desc = "Pick workspace symbols" })
      vim.keymap.set("n", "<leader>i", function()
        require("mini.extra").pickers.lsp({ scope = "implementation" })
      end, { desc = "Pick implementation" })
    end
  end

  do -- diff
    vim.pack.add({
      { src = gh("sindrets/diffview.nvim") },
      { src = gh("nvim-tree/nvim-web-devicons") },
    })
    require("diffview").setup({ file_panel = { win_config = { width = 50 } } })
    vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Diffview open" })
  end

  do -- tatr
    MiniPick.registry.tatr_ls = function(local_opts)
      local_opts = local_opts or {}
      local query = local_opts.query or ""

      local command = { "tatr", "ls" }
      if query ~= "" then
        vim.list_extend(command, vim.split(query, "%s+"))
      end

      return MiniPick.start({
        source = {
          name = "Tatr tasks",
          items = function()
            MiniPick.set_picker_items_from_cli(command, {
              postprocess = function(lines)
                local items = {}
                for _, line in ipairs(lines) do
                  if line ~= "" then
                    local path, lnum, text = line:match("^(.-):(%d+):%s*%u+%s*%[PRIORITY:%s*%d+%]%s*(.*)$")
                    text = text:gsub("^%[.-%]%s*", "")
                    if path then
                      table.insert(items, { path = path, lnum = tonumber(lnum), text = text })
                    end
                  end
                end
                return items
              end,
            })
          end,
          choose_marked = MiniPick.default_choose_marked,
        },
      })
    end

    vim.keymap.set("n", "<leader>Tl", "<cmd>Pick tatr_ls<cr>", { desc = "List tasks" })
    vim.keymap.set("n", "<leader>Tq", function()
      local query = vim.fn.input("query: ")
      MiniPick.registry.tatr_ls({ query = query })
    end, { desc = "Query tasks" })
  end

  do -- git
    vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
    require("gitsigns").setup({
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        map("n", "]h", function()
          if vim.wo.diff then
            return "]h"
          end
          vim.schedule(function()
            gs.next_hunk()
          end)
          return "<Ignore>"
        end, { expr = true, desc = "Next hunk" })

        map("n", "[h", function()
          if vim.wo.diff then
            return "[h"
          end
          vim.schedule(function()
            gs.prev_hunk()
          end)
          return "<Ignore>"
        end, { expr = true, desc = "Prev hunk" })

        map("n", "<leader>gs", gs.stage_hunk, { desc = "Stage hunk" })
        map("v", "<leader>gs", function()
          gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "Stage selection" })
        map("n", "<leader>gS", gs.stage_buffer, { desc = "Stage buffer" })
        map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset hunk" })
        map("v", "<leader>gr", function()
          gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "Reset selection" })
        map("n", "<leader>gR", gs.reset_buffer, { desc = "Reset buffer" })
        map("n", "<leader>gp", gs.preview_hunk, { desc = "Preview hunk" })
        map("n", "<leader>gb", function()
          gs.blame_line({ full = true })
        end, { desc = "Blame line" })
        map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>")
      end,
    })
  end

  do -- colorscheme
    vim.pack.add({ gh("webhooked/kanso.nvim") })
    require("kanso").setup({
      transparent = true,
      minimal = true,
      foreground = { dark = "saturated", light = "saturated" },
      background = { dark = "zen", light = "pearl" },
    })
    vim.cmd("colorscheme kanso")
  end
end

do -- lsp
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("dodi-lsp-attach", { clear = true }),
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if not client then
        return
      end

      local map = function(keys, func, mode, desc)
        mode = mode or "n"
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = desc })
      end

      if client:supports_method("textDocument/rename", event.buf) then
        map("<leader>r", vim.lsp.buf.rename, "n", "LSP rename")
      end
      if client:supports_method("textDocument/codeAction", event.buf) then
        map("<leader>a", vim.lsp.buf.code_action, { "n", "x" }, "LSP code action")
      end
      if client:supports_method("textDocument/definition", event.buf) then
        map("gd", vim.lsp.buf.definition, "n", "LSP go to definition")
      end

      map("<leader>x", vim.lsp.buf.format, "n", "LSP format")

      map("<leader>X", function()
        for _, action_client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = "textDocument/codeAction" })) do
          local response = action_client:request_sync("textDocument/codeAction", {
            textDocument = { uri = vim.uri_from_bufnr(event.buf) },
            range = {
              start = { line = 0, character = 0 },
              ["end"] = { line = math.max(vim.api.nvim_buf_line_count(event.buf) - 1, 0), character = 0 },
            },
            context = { diagnostics = {}, only = { "source.organizeImports.biome" } },
          }, 2000, event.buf)
          for _, action in ipairs(response and response.result or {}) do
            if action.edit then
              vim.lsp.util.apply_workspace_edit(action.edit, action_client.offset_encoding)
            end
          end
        end
        vim.lsp.buf.format({ bufnr = event.buf })
      end, "n", "LSP organize imports and format")

      map("<leader>x", vim.lsp.buf.format, "x", "LSP range format")

      if client:supports_method("textDocument/inlayHint", event.buf) then
        map("<leader>ti", function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
        end, "n", "Toggle inlay hints")
      end
    end,
  })

  vim.pack.add({
    gh("neovim/nvim-lspconfig"),
    gh("mason-org/mason.nvim"),
    gh("mason-org/mason-lspconfig.nvim"),
    gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
    gh("creativenull/efmls-configs-nvim"),
  })

  local servers = {
    tsc = {
      -- filetypes = { "typescript" },
    },
    -- ts_ls = {
    --   filetypes = {},
    --   on_init = function(client)
    --     client.server_capabilities.documentFormattingProvider = false
    --     client.server_capabilities.documentRangeFormattingProvider = false
    --   end,
    -- },
    biome = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = true
        client.server_capabilities.documentRangeFormattingProvider = true
      end,
    },
    aiken = {},
    efm = {
      filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc", "css", "scss", "html", "markdown", "yaml" },
      root_dir = function(bufnr, on_dir)
        local prettier_root = vim.fs.root(bufnr, { ".prettierrc" })
        if prettier_root then
          on_dir(prettier_root)
        end
      end,
      settings = {
        languages = {
          typescript = {
            require("efmls-configs.formatters.prettier"),
          },
        },
      },
      init_options = {
        documentFormatting = true,
        documentRangeFormatting = true,
      },
    },
    denols = {},
    emmet_language_server = {},
    eslint = {},
    html = {},
    rust_analyzer = {},
    gopls = {},
    stylua = {},
    cssls = {},
    yamlls = {},
    templ = {},
    ols = {},
    clangd = { cmd = { "clangd", "--clang-tidy" } },
    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath("config") and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc")) then
            return
          end
        end

        client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
          runtime = {
            version = "LuaJIT",
            path = { "lua/?.lua", "lua/?/init.lua" },
          },
          workspace = {
            checkThirdParty = false,
            library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
              "${3rd}/luv/library",
              "${3rd}/busted/library",
            }),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false },
        },
      },
    },
  }

  require("mason").setup()
  require("mason-tool-installer").setup({ ensure_installed = vim.tbl_keys(servers) })

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end
end

do -- snippets & completions
  vim.pack.add({ { src = gh("L3MON4D3/LuaSnip"), version = vim.version.range("2.*") } })
  require("luasnip").setup({})

  vim.pack.add({ gh("rafamadriz/friendly-snippets") })
  require("luasnip.loaders.from_vscode").lazy_load()

  vim.pack.add({ { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") } })
  require("blink.cmp").setup({
    keymap = {
      preset = "default",
      ["<C-y>"] = {
        function(cmp)
          return cmp.select_and_accept({ force = true })
        end,
        "fallback",
      },
    },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      menu = { auto_show = false },
      documentation = { auto_show = false },
      accept = { auto_brackets = { enabled = false } },
    },
    sources = { default = { "lsp", "buffer", "snippets", "path" } },
    snippets = { preset = "luasnip" },
    fuzzy = { implementation = "prefer_rust_with_warning" },
    signature = { enabled = true, trigger = { enabled = false } },
  })
end

do -- debug logging
  local debug_log = function(yank_motion, mode)
    if vim.bo.filetype == "lua" then
      vim.fn.feedkeys(vim.api.nvim_replace_termcodes('"ny' .. yank_motion .. 'oprint("<C-r>n " .. <C-r>n)<Esc>', true, false, true))
    elseif vim.bo.filetype == "go" then
      vim.fn.feedkeys(vim.api.nvim_replace_termcodes('"ny' .. yank_motion .. 'oprintln("<C-r>n", <C-r>n)<Esc>', true, false, true))
    elseif vim.bo.filetype == "dart" then
      if mode == "v" then
        vim.fn.feedkeys(vim.api.nvim_replace_termcodes('"ny' .. yank_motion .. "oprint('<C-r>n: ${<C-r>n}');<Esc>", true, false, true))
      else
        vim.fn.feedkeys(vim.api.nvim_replace_termcodes('"ny' .. yank_motion .. "oprint('<C-r>n: $<C-r>n');<Esc>", true, false, true))
      end
    else
      vim.fn.feedkeys(vim.api.nvim_replace_termcodes('"ny' .. yank_motion .. 'oconsole.log("<C-r>n", <C-r>n);<Esc>', true, false, true))
    end
  end

  vim.keymap.set("n", "<leader>l", function()
    debug_log("iw", "n")
  end, { desc = "Add console log on next line" })
  vim.keymap.set("v", "<leader>l", function()
    debug_log("", "v")
  end, { desc = "Add console log on next line" })
  vim.keymap.set(
    "n",
    "<leader>L",
    [["nyiwoconsole.log("<C-r>n", JSON.stringify(<C-r>n, null, 2));<Esc>]],
    { desc = "Add stringified console log on next line" }
  )
  vim.keymap.set(
    "v",
    "<leader>L",
    [["nyoconsole.log("<C-r>n", JSON.stringify(<C-r>n, null, 2));<Esc>]],
    { desc = "Add stringified console log on next line" }
  )
end

do -- treesitter
  vim.pack.add({
    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
    { src = gh("nvim-treesitter/nvim-treesitter-context") },
  })

  vim.api.nvim_create_autocmd("User", {
    pattern = "TSUpdate",
    callback = function()
      require("nvim-treesitter.parsers").aiken = {
        install_info = {
          url = "https://github.com/aiken-lang/tree-sitter-aiken",
          queries = "queries",
        },
      }
    end,
  })
  vim.treesitter.language.register("aiken", { "ak" })

  require("treesitter-context").setup({
    max_lines = 5,
    mode = "cursor",
    multiline_threshold = 1,
  })

  local parsers = {
    "aiken",
    "nu",
    "templ",
    "javascript",
    "jsdoc",
    "typescript",
    "tsx",
    "markdown",
    "markdown_inline",
    "json",
    "svelte",
    "css",
    "awk",
    "gitignore",
    "jq",
    "regex",
    "ron",
    "rust",
    "toml",
    "sql",
    "xml",
    "go",
    "python",
    "bash",
    "c",
    "diff",
    "html",
    "lua",
    "luadoc",
    "query",
    "vim",
    "vimdoc",
    "glsl",
  }
  require("nvim-treesitter").install(parsers)

  local available_parsers = require("nvim-treesitter").get_available()
  vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
      local buf, filetype = args.buf, args.match
      local language = vim.treesitter.language.get_lang(filetype)
      if not language then
        return
      end
      local installed_parsers = require("nvim-treesitter").get_installed("parsers")

      local function try_attach()
        if not vim.treesitter.language.add(language) then
          return
        end
        vim.treesitter.start(buf, language)
      end

      if vim.tbl_contains(installed_parsers, language) then
        try_attach()
      elseif vim.tbl_contains(available_parsers, language) then
        require("nvim-treesitter").install(language):await(try_attach)
      else
        try_attach()
      end
    end,
  })
end

if vim.g.neovide then
  vim.g.neovide_cursor_short_animation_length = 0.04
  vim.g.neovide_cursor_trail_size = 0.2
end
