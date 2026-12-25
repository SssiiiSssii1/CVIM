-- Language servers enabled by Neovim and installed by Mason.
-- `install = false` marks binaries installed outside Mason.
local M = {}

---@type (string|{ name: string, install: boolean })[]
M.servers = {
  "lua_ls",
  "ts_ls",
  -- Mason's gopls needs Go >= 1.27; use the binary from `go install` instead.
  { name = "gopls", install = false },
  "rust_analyzer",
  "clangd",
  "marksman",
  "yamlls",
}

local function name(entry)
  return type(entry) == "string" and entry or entry.name
end

---@return string[]
function M.names()
  local result = {}
  for _, entry in ipairs(M.servers) do
    result[#result + 1] = name(entry)
  end
  return result
end

---@return string[]
function M.mason_install_names()
  local result = {}
  for _, entry in ipairs(M.servers) do
    if type(entry) == "string" or entry.install ~= false then
      result[#result + 1] = name(entry)
    end
  end
  return result
end

return M
