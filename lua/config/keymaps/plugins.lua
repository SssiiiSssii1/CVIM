-- Plugin keymaps.
local map = vim.keymap.set
local util = require("config.keymaps.util")

-- Telescope ------------------------------------------------------------------
-- Telescope is lazy and has no keymap in its spec, so load it explicitly.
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
-- Per-project pinned files, loaded on first use like Telescope.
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
    local s = util.snacks()
    if s and s.picker and s.picker[name] then
      s.picker[name]()
    end
  end
end

map("n", "<C-p>", telescope("find_files"), { desc = "Find Files (Telescope, quick)" })
map("n", "<leader>p", picker("commands"), { desc = "Command palette" })
map("n", "<leader>ft", function()
  util.terminal(util.project_root())
end, { desc = "Open terminal at project root" })
map("n", "<leader>fT", function()
  util.terminal(vim.fn.getcwd())
end, { desc = "Open terminal in current directory" })

-- Git -----------------------------------------------------------------------
map("n", "<leader>gg", function()
  local s = util.snacks()
  if s then
    s.lazygit()
  end
end, { desc = "Open LazyGit" })

map("n", "<leader>gl", function()
  local s = util.snacks()
  if s then
    s.lazygit.log()
  end
end, { desc = "LazyGit log" })

map("n", "<leader>gL", function()
  local s = util.snacks()
  if s then
    s.lazygit.log_file()
  end
end, { desc = "LazyGit log for current file" })

local function browse(what)
  return function()
    local s = util.snacks()
    if s and s.gitbrowse then
      s.gitbrowse({ what = what })
    end
  end
end

map("n", "<leader>gB", browse("file"), { desc = "Browse file on remote" })
map("n", "<leader>gR", browse("repo"), { desc = "Browse repository on remote" })
map("n", "<leader>gO", browse("commit"), { desc = "Browse commit on remote" })
map("n", "<leader>gC", picker("git_branches"), { desc = "Browse/checkout Git branches" })

local function optional(module, method)
  return function()
    local ok, mod = pcall(require, module)
    if ok then
      mod[method]()
    end
  end
end

-- Gitsigns ------------------------------------------------------------------
map("n", "<leader>hs", optional("gitsigns", "stage_hunk"), { desc = "Stage hunk" })
map("x", "<leader>hs", optional("gitsigns", "stage_hunk"), { desc = "Stage selected lines" })
map("n", "<leader>hu", optional("gitsigns", "unstage_hunk"), { desc = "Unstage hunk" })
map("n", "<leader>hr", optional("gitsigns", "reset_hunk"), { desc = "Reset hunk" })
map("n", "<leader>hp", optional("gitsigns", "preview_hunk"), { desc = "Preview hunk" })
map("n", "[c", optional("gitsigns", "prev_hunk"), { desc = "Previous Git hunk" })
map("n", "]c", optional("gitsigns", "next_hunk"), { desc = "Next Git hunk" })
map("n", "<leader>gb", optional("gitsigns", "blame_line"), { desc = "Git blame current line" })
map("n", "<leader>gd", optional("gitsigns", "diffthis"), { desc = "Show full-file Git diff" })

-- Flash ---------------------------------------------------------------------
map("n", "<leader>s", optional("flash", "jump"), { desc = "Flash jump" })
map("n", "<leader>S", optional("flash", "treesitter"), { desc = "Flash treesitter jump" })
