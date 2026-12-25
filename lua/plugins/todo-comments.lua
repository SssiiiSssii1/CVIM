-- Highlight and search TODO/FIXME/HACK comments.
-- The Trouble key fits the existing <leader>x group used by lua/plugins/trouble.lua.
--
-- Comment bookmarks (from iknevo/nvim): write a keyword in a comment and
-- todo-comments puts its icon in the sign column (left margin) and
-- highlights the line, so the spot can be found/jumped to later:
--   -- TODO: later          signs: TODO (check), FIX/FIXME (bug),
--   -- FIX: broken here            HACK (flame), WARN (warning),
--   -- NOTE: remember              PERF (gauge), NOTE (note), TEST (timer)
-- Alt spellings: FIXME/BUG/ISSUE -> FIX, WARNING/XXX -> WARN,
-- OPTIM/PERFORMANCE -> PERF, INFO -> NOTE. A colon after the keyword
-- is required by the default search/highlight pattern.

return {
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>xt", "<cmd>TodoTrouble<cr>", desc = "TODO/FIXME (Trouble)" },
      { "<leader>xT", "<cmd>TodoQuickFix<cr>", desc = "TODO/FIXME (Quickfix)" },
      -- Ported from iknevo/nvim (<leader>st / <leader>sT there): in this
      -- config <leader>s is already Flash jump, so the Snacks picker
      -- versions live under the <leader>x group instead.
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
