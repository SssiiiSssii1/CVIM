-- Shared helpers for the keymap modules.
local M = {}

function M.snacks()
  local ok, module = pcall(require, "snacks")
  return ok and module or nil
end

function M.project_root()
  return vim.fs.root(0, { ".git" }) or vim.fn.getcwd()
end

function M.terminal(cwd)
  local s = M.snacks()
  if s and s.terminal then
    s.terminal(nil, { cwd = cwd })
  end
end

return M
