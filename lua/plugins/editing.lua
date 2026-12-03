-- Editing helpers. Global keymaps live in lua/config/keymaps.lua; these specs
-- only configure the plugins and deliberately disable Flash's default s/S keys
-- so native Vim substitute/change commands are preserved.

return {
  {
    "nvim-mini/mini.comment",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  {
    -- Use a gs prefix so native `s` (substitute) stays immediate.
    "nvim-mini/mini.surround",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        replace = "gsr",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
      },
    },
  },
  {
    "nvim-mini/mini.pairs",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        char = { enabled = false },
        search = { enabled = false },
        treesitter = { enabled = false },
      },
    },
  },
}
