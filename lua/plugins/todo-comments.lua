-- Highlight and search TODO/FIXME/HACK comments.
-- The Trouble key fits the existing <leader>x group used by lua/plugins/trouble.lua.

return {
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>xt", "<cmd>TodoTrouble<cr>", desc = "TODO/FIXME (Trouble)" },
      { "<leader>xT", "<cmd>TodoQuickFix<cr>", desc = "TODO/FIXME (Quickfix)" },
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next TODO",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Previous TODO",
      },
    },
  },
}
