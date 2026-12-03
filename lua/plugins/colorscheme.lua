local function set_hl(name, values)
  values.link = ""
  vim.api.nvim_set_hl(0, name, values)
end

local function apply_gutter_highlights()
  local p = require("config.palette").get()
  if not p then
    return
  end

  -- Transparent terminals remove the normal background, so Cyberdream's very
  -- dark default line numbers disappear. Use brighter palette colors while
  -- keeping the gutter transparent like the rest of the theme.
  for _, name in ipairs({ "LineNr", "LineNrAbove", "LineNrBelow", "SignColumn", "FoldColumn" }) do
    set_hl(name, { fg = p.grey, bg = "NONE" })
  end
  set_hl("CursorLineNr", { fg = p.fg, bg = "NONE" })
end

return {
  {
    "scottmckendry/cyberdream.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,
    },
    config = function(_, opts)
      require("cyberdream").setup(opts)
      vim.cmd.colorscheme("cyberdream")
      apply_gutter_highlights()

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("cyberdream_gutter", { clear = true }),
        pattern = "cyberdream",
        callback = apply_gutter_highlights,
      })
    end,
  },
}
