-- Core keymaps and which-key group labels. Terminal and plugin maps live in
-- sibling modules.
local map = vim.keymap.set
local util = require("config.keymaps.util")

local M = {}

---@type table<string, string>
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

local function explorer()
  local s = util.snacks()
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
-- <C-s> saves in every mode; this overrides Neovim 0.12's insert-mode
-- signature help. <C-\><C-n> exits insert even when a completion menu is open.
map("n", "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
map("i", "<C-s>", "<C-\\><C-n><cmd>write<cr>", { desc = "Save file and return to normal mode" })
map("s", "<C-s>", "<esc><cmd>write<cr>", { desc = "Save file and return to normal mode" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- which-key is lazy, so load it on demand before opening the popup.
map("n", "<leader><leader>", function()
  require("lazy").load({ plugins = "which-key.nvim" })
  -- The command waits for setup; show() can race at startup.
  vim.cmd("WhichKey")
end, { desc = "Show keybindings (which-key)" })

map("n", "<M-w>", "<cmd>close<cr>", { desc = "Close window" })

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

map("n", "<M-j>", "<cmd>m .+1<cr>==", { desc = "Move line down" })
map("n", "<M-k>", "<cmd>m .-2<cr>==", { desc = "Move line up" })
map("i", "<M-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
map("i", "<M-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
map("x", "<M-j>", ":m '>+1<cr>gv=gv", { desc = "Move selection down" })
map("x", "<M-k>", ":m '<-2<cr>gv=gv", { desc = "Move selection up" })

map("n", "<leader>e", function()
  local s = util.snacks()
  if s then
    s.explorer()
  end
end, { desc = "Open Explorer" })

-- Competitive programming ---------------------------------------------------
map("n", "<leader>rN", function()
  local ok, cp = pcall(require, "config.competitive")
  if ok then
    cp.new_prompt()
  end
end, { desc = "CP: New C++ solution" })

require("config.keymaps.terminal")
require("config.keymaps.plugins")

function M.register_groups()
  local specs = {}
  for prefix, name in pairs(M.groups) do
    specs[#specs + 1] = { prefix, group = name }
  end
  require("which-key").add(specs)
end

return M
