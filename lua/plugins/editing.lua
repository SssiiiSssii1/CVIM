-- Flash's default s/S mappings are disabled; native substitute/change stay available.

return {
  {
    "nvim-mini/mini.comment",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
  {
    -- gs prefix keeps native s available.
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
