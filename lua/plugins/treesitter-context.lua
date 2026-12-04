-- Keep the surrounding function/class header visible while scrolling.
-- The plugin needs the parsers already installed by nvim-treesitter.

return {
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      max_lines = 3,
      multiwindow = false,
      mode = "cursor",
      separator = "─",
    },
    keys = {
      {
        "<leader>ut",
        function()
          require("treesitter-context").toggle()
        end,
        desc = "Toggle function context",
      },
    },
  },
}
