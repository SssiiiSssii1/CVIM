return {
  {
    "folke/which-key.nvim",
    -- Load at VimEnter so leader hints are ready with the UI.
    event = "VimEnter",
    opts = {
      delay = 300,
      preset = "modern",
      win = {
        -- which-key v3 uses col/row; col = -1 anchors to the right edge.
        col = -1,
        row = 1,
        width = { min = 30, max = 60 },
        border = "rounded",
      },
    },
    config = function(_, opts)
      require("which-key").setup(opts)
      require("config.keymaps").register_groups()
    end,
  },
}
