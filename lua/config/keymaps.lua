local map = vim.keymap.set

local M = {}

--- Which-key group names. Kept here so all user-facing key organization lives
--- in one file; registered by the which-key plugin config when it loads.
M.groups = {
  ["<leader>f"] = "Find",
  ["<leader>g"] = "Git",
  ["<leader>h"] = "Hunks",
  ["<leader>c"] = "Code",
  ["<leader>P"] = "Sessions",
  ["<leader>R"] = "Replace",
  ["<leader>r"] = "Refactor / Run",
  ["<leader>u"] = "UI",
  ["<leader>w"] = "Window",
  ["<leader>x"] = "Trouble",
}

local function snacks()
  local ok, module = pcall(require, "snacks")
  return ok and module or nil
end

local function project_root()
  return vim.fs.root(0, { ".git" }) or vim.fn.getcwd()
end

local function terminal(cwd)
  local s = snacks()
  if s and s.terminal then
    s.terminal(nil, { cwd = cwd })
  end
end

local function explorer()
  local s = snacks()
  if not s or not s.picker or not s.picker.get then
    return nil
  end
  return (s.picker.get({ source = "explorer" }) or {})[1]
end

local function win_id(win)
  if type(win) == "table" and type(win.win) == "number" then
    return win.win
  end
  if type(win) == "number" then
    return win
  end
end

local function valid(win)
  local id = win_id(win)
  return id and vim.api.nvim_win_is_valid(id)
end

local function focus(win)
  local id = win_id(win)
  if id and vim.api.nvim_win_is_valid(id) then
    vim.api.nvim_set_current_win(id)
    return true
  end
  return false
end

function M.focus_explorer()
  local picker = explorer()
  return picker and picker.list and focus(picker.list.win) or false
end

function M.focus_opener()
  local picker = explorer()
  return picker and picker._main and focus(picker._main.win) or false
end

function M.focus_explorer_input()
  local picker = explorer()
  return picker and picker.input and focus(picker.input.win) or false
end

function M.explorer_windows()
  local picker = explorer()
  if not picker then
    return nil
  end
  local current = vim.api.nvim_get_current_win()
  if picker.list and win_id(picker.list.win) == current then
    return picker, "list"
  end
  if picker.input and win_id(picker.input.win) == current then
    return picker, "input"
  end
  return picker, nil
end

local function window_nav(direction)
  return function()
    local _, where = M.explorer_windows()
    if where == nil and direction == "h" and M.focus_explorer() then
      return
    end
    if where and direction == "l" and M.focus_opener() then
      return
    end
    if where == "input" and direction == "j" then
      local picker = explorer()
      if picker and picker.list and focus(picker.list.win) then
        return
      end
    end
    if where == "list" and direction == "k" then
      if M.focus_explorer_input() then
        return
      end
    end
    vim.cmd.wincmd(direction)
  end
end

-- Files, editing and windows ------------------------------------------------
-- Neovim 0.12 binds <C-s> to signature help in insert/select mode by default,
-- which shows "No available signature" when the cursor isn't inside a call.
-- Use the familiar Ctrl+S for saving instead (blink.cmp keeps <C-k> for
-- signature help). Saving from insert/select mode also returns to normal mode;
-- <C-\><C-n> leaves insert unconditionally, so an open completion menu cannot
-- swallow the exit the way a plain <Esc> can.
map("n", "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
map("i", "<C-s>", "<C-\\><C-n><cmd>write<cr>", { desc = "Save file and return to normal mode" })
map("s", "<C-s>", "<esc><cmd>write<cr>", { desc = "Save file and return to normal mode" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Pressing leader twice now opens the key map instead of doing nothing.
-- which-key is lazy, so load it on demand before calling its public API.
map("n", "<leader><leader>", function()
  require("lazy").load({ plugins = "which-key.nvim" })
  -- Use the plugin's command: it completes which-key's deferred setup before
  -- opening the popup, avoiding a race when pressed immediately at startup.
  vim.cmd("WhichKey")
end, { desc = "Show keybindings (which-key)" })

map("n", "<M-w>", "<cmd>close<cr>", { desc = "Close window" })
map("t", "<M-w>", function()
  vim.cmd.stopinsert()
  vim.cmd.close()
end, { desc = "Close terminal window" })

-- Snacks terminals open in terminal (insert) mode, so the toggle has to be
-- available there too; a normal-only mapping would be swallowed by the shell.
map({ "n", "t" }, "<C-/>", function()
  terminal(project_root())
end, { desc = "Toggle terminal at project root" })
map({ "n", "t" }, "<C-_>", function()
  terminal(project_root())
end, { desc = "Toggle terminal at project root (alternate key)" })

-- Terminal <C-c> should still interrupt the foreground job, but the screen is
-- cleared only after the shell has taken the terminal back (i.e. the prompt is
-- ready). /proc/<pid>/stat gives both the shell's process group and the
-- terminal's foreground group, so we can wait for them to match instead of
-- guessing with a fixed sleep. Nothing here closes the terminal or kills its
-- shell job.
local clear_timers = {}

local shells = {
  bash = true, zsh = true, fish = true, sh = true, dash = true, ksh = true,
  mksh = true, csh = true, tcsh = true, nu = true, elvish = true,
}

local function terminal_info(pid)
  local file = io.open(("/proc/%d/stat"):format(pid), "r")
  if not file then
    return
  end
  local stat = file:read("*l")
  file:close()
  if not stat then
    return
  end
  local comm = stat:match("^%d+ %((.*)%)")
  -- Strip pid and comm (which may contain spaces) before splitting. Fields 3
  -- and 6 of the remainder are pgrp (stat field 5) and tpgid (stat field 8).
  local fields = vim.split(stat:match("^.*%)%s+(.*)$") or "", "%s+")
  return comm, tonumber(fields[3]), tonumber(fields[6])
end

local function clear_terminal(chan)
  -- Ctrl+L is clear-screen in bash/zsh/fish line editors: it wipes the screen
  -- and redraws the prompt instead of erasing the terminal buffer contents.
  vim.fn.chansend(chan, "\x0c")
end

map("t", "<C-c>", function()
  local buf = vim.api.nvim_get_current_buf()
  local chan = vim.bo[buf].channel
  if not chan or chan == 0 then
    return
  end

  -- A second Ctrl+C must not leave an older timer that clears at the wrong
  -- time.
  local previous = clear_timers[buf]
  if previous then
    previous:stop()
    previous:close()
    clear_timers[buf] = nil
  end

  local pid = vim.fn.jobpid(chan)
  local comm, shell_group, foreground_group
  if pid and pid > 0 then
    comm, shell_group, foreground_group = terminal_info(pid)
  end

  if not shell_group or not foreground_group then
    -- No reliable process data: keep the normal interrupt, but do not clear
    -- early because we cannot tell whether the job has exited.
    vim.fn.chansend(chan, "\x03")
    return
  end

  -- An interactive shell owns the terminal's foreground group while sitting
  -- at its prompt. Anything else is a running job, including a command that
  -- replaced the shell as the terminal's direct job.
  local is_shell = shells[comm] == true
  local at_prompt = is_shell and (foreground_group <= 0 or foreground_group == shell_group)
  if at_prompt then
    clear_terminal(chan)
    return
  end

  vim.fn.chansend(chan, "\x03")

  local timer = vim.uv.new_timer()
  if not timer then
    return
  end
  local deadline = vim.uv.now() + 3000
  clear_timers[buf] = timer
  timer:start(25, 25, vim.schedule_wrap(function()
    local alive = vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].channel == chan
    local ready

    if alive then
      if is_shell then
        -- The shell regains the foreground group once the child is gone; wait
        -- for that instead of clearing on a timer while output may still come.
        local current_pid = vim.fn.jobpid(chan)
        local current_group
        if current_pid and current_pid > 0 then
          _, _, current_group = terminal_info(current_pid)
        end
        ready = current_group and (current_group <= 0 or current_group == shell_group)
      else
        -- Non-shell terminal jobs have no prompt to return to; just wait for
        -- the interrupted job to exit before giving up on the clear.
        ready = vim.fn.jobwait({ chan }, 0)[1] ~= -1
      end
    end

    if not alive or ready or vim.uv.now() >= deadline then
      timer:stop()
      timer:close()
      clear_timers[buf] = nil
      -- A direct terminal job closes its channel on exit, so clearing is only
      -- possible/meaningful when the shell is still there to redraw its prompt.
      if ready and is_shell then
        clear_terminal(chan)
      end
    end
  end))
end, { desc = "Interrupt foreground job, then clear terminal" })

map("n", "<leader>wv", "<cmd>vsplit<cr>", { desc = "Split window vertically" })
map("n", "<leader>wh", "<cmd>split<cr>", { desc = "Split window horizontally" })
map("n", "<leader>wd", "<cmd>close<cr>", { desc = "Close window" })
map("n", "<leader>wo", "<cmd>only<cr>", { desc = "Close other windows" })

map("n", "<C-h>", window_nav("h"), { desc = "Window left / focus Explorer" })
map("n", "<C-j>", window_nav("j"), { desc = "Window down / Explorer list" })
map("n", "<C-k>", window_nav("k"), { desc = "Window up / Explorer input" })
map("n", "<C-l>", window_nav("l"), { desc = "Window right / return from Explorer" })

map("n", "[b", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Close buffer" })

map("n", "n", "nzzzv", { desc = "Next search result" })
map("n", "N", "Nzzzv", { desc = "Previous search result" })
map({ "n", "x" }, "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
map({ "n", "x" }, "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })

-- Code -----------------------------------------------------------------------
map("n", "<leader>cf", function()
  require("lazy").load({ plugins = "conform.nvim" })
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>cD", function()
  vim.diagnostic.setqflist()
end, { desc = "All diagnostics" })

map("n", "<leader>uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Toggle inlay hints" })

map("x", ">", ">gv", { desc = "Indent right" })
map("x", "<", "<gv", { desc = "Indent left" })

-- Alt+J / Alt+K move the current line (or the selection) down / up. This is
-- LazyVim's default behaviour, but this config never defined it, so <M-j> and
-- <M-k> were unbound. Keep the maps in normal, insert and visual mode.
map("n", "<M-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<M-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<M-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<M-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<M-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<M-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

map("n", "<leader>e", function()
  local s = snacks()
  if s then
    s.explorer()
  end
end, { desc = "Open Explorer" })

-- Telescope ------------------------------------------------------------------
-- Load the plugin explicitly before touching telescope.builtin so these keys
-- work even though Telescope is lazy and has no mapping in its own spec.
local function telescope(picker)
  return function()
    require("lazy").load({ plugins = "telescope.nvim" })
    require("telescope.builtin")[picker]()
  end
end

map("n", "<leader>ff", telescope("find_files"), { desc = "Find Files (Telescope)" })
map("n", "<leader>fg", telescope("live_grep"), { desc = "Live Grep (Telescope)" })
map("n", "<leader>fb", telescope("buffers"), { desc = "Find Buffers (Telescope)" })
map("n", "<leader>fh", telescope("help_tags"), { desc = "Help Tags (Telescope)" })
map("n", "<leader>fr", telescope("oldfiles"), { desc = "Recent Files (Telescope)" })

-- Harpoon ---------------------------------------------------------------------
-- A per-project list of pinned files. Loaded on first use like Telescope.
-- <leader>a and <leader>1-4 avoid the <C-h/j/k/l> window motions above.
local function harpoon()
  require("lazy").load({ plugins = "harpoon" })
  return require("harpoon")
end

map("n", "<leader>a", function()
  harpoon():list():add()
end, { desc = "Harpoon: add current file" })

map("n", "<C-e>", function()
  harpoon().ui:toggle_quick_menu(harpoon():list())
end, { desc = "Harpoon: open menu" })

for i = 1, 4 do
  map("n", "<leader>" .. i, function()
    harpoon():list():select(i)
  end, { desc = "Harpoon: jump to file " .. i })
end

-- Snacks Picker -------------------------------------------------------------
local function picker(name)
  return function()
    local s = snacks()
    if s and s.picker and s.picker[name] then
      s.picker[name]()
    end
  end
end

-- Ctrl+P is the primary file-finder key; it uses Telescope directly so it
-- works without touching the Space/leader mappings.
map("n", "<C-p>", telescope("find_files"), { desc = "Find Files (Telescope, quick)" })
map("n", "<leader>p", picker("commands"), { desc = "Command palette" })
map("n", "<leader>ft", function()
  terminal(project_root())
end, { desc = "Open terminal at project root" })
map("n", "<leader>fT", function()
  terminal(vim.fn.getcwd())
end, { desc = "Open terminal in current directory" })

-- Git -----------------------------------------------------------------------
map("n", "<leader>gg", function()
  local s = snacks()
  if s then
    s.lazygit()
  end
end, { desc = "Open LazyGit" })

map("n", "<leader>gl", function()
  local s = snacks()
  if s then
    s.lazygit.log()
  end
end, { desc = "LazyGit log" })

map("n", "<leader>gL", function()
  local s = snacks()
  if s then
    s.lazygit.log_file()
  end
end, { desc = "LazyGit log for current file" })

local function browse(what)
  return function()
    local s = snacks()
    if s and s.gitbrowse then
      s.gitbrowse({ what = what })
    end
  end
end

map("n", "<leader>gB", browse("file"), { desc = "Browse file on remote" })
map("n", "<leader>gR", browse("repo"), { desc = "Browse repository on remote" })
map("n", "<leader>gO", browse("commit"), { desc = "Browse commit on remote" })
map("n", "<leader>gC", picker("git_branches"), { desc = "Browse/checkout Git branches" })

local function gitsigns(fn, desc, mode)
  map(mode or "n", "<leader>h" .. fn.key, function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs[fn.name]()
    end
  end, { desc = desc })
end

gitsigns({ key = "s", name = "stage_hunk" }, "Stage hunk")
map("x", "<leader>hs", function()
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    gs.stage_hunk()
  end
end, { desc = "Stage selected lines" })
gitsigns({ key = "u", name = "unstage_hunk" }, "Unstage hunk")
gitsigns({ key = "r", name = "reset_hunk" }, "Reset hunk")
gitsigns({ key = "p", name = "preview_hunk" }, "Preview hunk")

map("n", "[c", function()
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    gs.prev_hunk()
  end
end, { desc = "Previous Git hunk" })

map("n", "]c", function()
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    gs.next_hunk()
  end
end, { desc = "Next Git hunk" })

map("n", "<leader>gb", function()
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    gs.blame_line()
  end
end, { desc = "Git blame current line" })

map("n", "<leader>gd", function()
  local ok, gs = pcall(require, "gitsigns")
  if ok then
    gs.diffthis()
  end
end, { desc = "Show full-file Git diff" })

-- Flash ---------------------------------------------------------------------
map("n", "<leader>s", function()
  local ok, flash = pcall(require, "flash")
  if ok then
    flash.jump()
  end
end, { desc = "Flash jump" })

map("n", "<leader>S", function()
  local ok, flash = pcall(require, "flash")
  if ok then
    flash.treesitter()
  end
end, { desc = "Flash treesitter jump" })

-- Competitive programming ---------------------------------------------------
map("n", "<leader>rN", function()
  local ok, cp = pcall(require, "config.competitive")
  if ok then
    cp.new_prompt()
  end
end, { desc = "CP: New C++ solution" })

function M.register_groups()
  local specs = {}
  for prefix, name in pairs(M.groups) do
    specs[#specs + 1] = { prefix, group = name }
  end
  require("which-key").add(specs)
end

return M
