-- Single source of truth for the Cyberdream palette.
--
-- The colorscheme, statusline and picker highlights all need the same colors,
-- including the variant/saturation/override handling. Resolve it in one place
-- so a theme change cannot make one component disagree with the others.

local M = {}

---@return table<string, string>|nil palette Resolved palette, or nil before Cyberdream is available.
function M.get()
  local ok_colors, colors = pcall(require, "cyberdream.colors")
  if not ok_colors then
    return nil
  end

  local ok_config, cyberdream = pcall(require, "cyberdream.config")
  local options = ok_config and cyberdream.options or {}

  local active = options.variant or "auto"
  local name = active
  if name == "auto" then
    name = vim.o.background == "light" and "light" or "default"
  elseif name == "dark" then
    name = "default"
  end

  local palette = vim.deepcopy(colors[name] or colors.default)

  local ok_util, util = pcall(require, "cyberdream.util")
  if ok_util and util.apply_saturation and options.saturation ~= nil then
    palette = util.apply_saturation(palette, options.saturation)
  end

  local overrides = options.colors or {}
  local general = vim.tbl_deep_extend("keep", {}, overrides)
  for _, key in ipairs({ "dark", "light", "muted", "auto", "default" }) do
    general[key] = nil
  end
  palette = vim.tbl_deep_extend("force", palette, general)

  -- Mirror Cyberdream's own override lookup: "auto" on a dark background and
  -- the literal "dark" variant both use the `dark` override when it exists,
  -- falling back to the legacy `default` key.
  local lookup = active == "auto" and vim.o.background or active
  if lookup == "default" or lookup == "dark" then
    lookup = overrides.dark and "dark" or "default"
  end
  palette = vim.tbl_deep_extend("force", palette, overrides[lookup] or {})

  return palette
end

return M
