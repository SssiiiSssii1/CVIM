-- Alternate colors for nested delimiters. The default highlight groups are
-- theme-agnostic, so point them at Cyberdream's palette and refresh on
-- ColorScheme to survive theme changes.

return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("rainbow-delimiters.setup").setup({})

      local function apply_highlights()
        local p = require("config.palette").get()
        if not p then
          return
        end

        for group, fg in pairs({
          RainbowDelimiterRed = p.red,
          RainbowDelimiterYellow = p.yellow,
          RainbowDelimiterBlue = p.blue,
          RainbowDelimiterOrange = p.orange,
          RainbowDelimiterGreen = p.green,
          RainbowDelimiterViolet = p.purple,
          RainbowDelimiterCyan = p.cyan,
        }) do
          vim.api.nvim_set_hl(0, group, { fg = fg })
        end
      end

      apply_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("cvim_rainbow_delimiters", { clear = true }),
        callback = apply_highlights,
      })
    end,
  },
}
