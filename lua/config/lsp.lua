-- Single source of truth for language servers.
--
-- Names are nvim-lspconfig server names, not Mason package names. Formatters
-- (clang-format, prettier, ...) and debuggers do not belong here. An entry may
-- be a plain string, or a table with `install = false` when the binary is
-- provided outside Mason.
local M = {}

---@type (string|{ name: string, install: boolean })[]
M.servers = {
  "lua_ls",
  "ts_ls",
  -- Mason's gopls package needs Go >= 1.27, but this system has Go 1.26.
  -- plugins/lsp.lua points gopls at the binary installed by `go install`.
  { name = "gopls", install = false },
  "rust_analyzer",
  "clangd",
  "marksman",
  "yamlls",
}

local function name(entry)
  return type(entry) == "string" and entry or entry.name
end

---All servers Neovim should enable, including externally installed ones.
function M.names()
  local result = {}
  for _, entry in ipairs(M.servers) do
    result[#result + 1] = name(entry)
  end
  return result
end

---Servers Mason should ensure are installed.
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
