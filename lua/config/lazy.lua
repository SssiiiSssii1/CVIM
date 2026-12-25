local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local uv = vim.uv or vim.loop

if not uv.fs_stat(lazypath) then
  if vim.fn.executable("git") ~= 1 then
    vim.api.nvim_echo({
      { "lazy.nvim requires git, but git was not found in PATH.\n", "ErrorMsg" },
      { "Install git and restart Neovim.\n", "WarningMsg" },
    }, true, {})
    os.exit(1)
  end

  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { output, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

local ok, lazy = pcall(require, "lazy")
if not ok then
  vim.api.nvim_echo({
    { "Failed to load lazy.nvim:\n", "ErrorMsg" },
    { tostring(lazy), "WarningMsg" },
    { "\nPress any key to exit..." },
  }, true, {})
  vim.fn.getchar()
  os.exit(1)
end

lazy.setup("plugins")
