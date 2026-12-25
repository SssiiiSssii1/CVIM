-- Highlight and search TODO/FIXME comments.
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
        "<leader>xs",
        function()
          Snacks.picker.todo_comments()
        end,
        desc = "Todo (Snacks)",
      },
      {
        "<leader>xS",
        function()
          Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } })
        end,
        desc = "Todo/Fix/Fixme (Snacks)",
      },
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
