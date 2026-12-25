-- Named groups clear on reload.
local function augroup(name)
  return vim.api.nvim_create_augroup("cvim_" .. name, { clear = true })
end

local filetype_group = augroup("filetype")

-- colorcolumn is window-local; refresh it on buffer switches too.
local function update_colorcolumn(buf)
  local ft = vim.bo[buf].filetype
  if ft == "gitcommit" then
    vim.wo.colorcolumn = "72"
  elseif ft == "c" or ft == "cpp" or ft == "rust" then
    vim.wo.colorcolumn = "120"
  else
    vim.wo.colorcolumn = ""
  end
end

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = filetype_group,
  pattern = "*",
  callback = function(args)
    update_colorcolumn(args.buf)
  end,
})

local function set_indent(buf, expandtab)
  vim.bo[buf].expandtab = expandtab
  vim.bo[buf].shiftwidth = 4
  vim.bo[buf].tabstop = 4
  vim.bo[buf].softtabstop = 4
end

vim.api.nvim_create_autocmd("FileType", {
  group = filetype_group,
  pattern = { "go", "gomod", "gowork", "gotmpl" },
  callback = function(args)
    set_indent(args.buf, false)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = filetype_group,
  pattern = { "c", "cpp", "rust" },
  callback = function(args)
    set_indent(args.buf, true)
  end,
})

-- Compose files need the yaml.docker-compose filetype for yamlls.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("docker_compose"),
  pattern = "yaml",
  callback = function(args)
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":t")
    if name:match("^docker%-compose.*%.ya?ml$") or name:match("^compose.*%.ya?ml$") then
      vim.bo[args.buf].filetype = "yaml.docker-compose"
    end
  end,
})

vim.treesitter.language.register("yaml", "yaml.docker-compose")

-- JSON5 parser handles JSONC comments and trailing commas.
vim.treesitter.language.register("json5", "jsonc")

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("yank_highlight"),
  callback = function()
    vim.hl.on_yank({ timeout = 200 })
  end,
})

-- Restore the last cursor position on first read only; reloads keep the cursor
-- where the user left it. Commit messages are skipped on purpose.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_cursor"),
  callback = function(args)
    if vim.bo[args.buf].filetype == "gitcommit" or vim.b[args.buf].last_cursor_restored then
      return
    end
    vim.b[args.buf].last_cursor_restored = true
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local row = mark[1]
    if row > 0 and row <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = filetype_group,
  pattern = { "markdown", "gitcommit" },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})

-- Pick up files changed outside Neovim.
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})
