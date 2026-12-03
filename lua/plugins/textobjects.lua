-- Treesitter textobjects: select and move by syntax under the cursor.
-- The `main` branch uses explicit keymaps instead of a `keymaps` table.
-- Function motions use ]f/[f and ]F/[F so they do not collide with the
-- Git hunk mappings ([c/]c) configured in lua/config/keymaps.lua.

local map = vim.keymap.set

return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")

      local function select_textobject(query)
        return function()
          select.select_textobject(query, "textobjects")
        end
      end

      local function movement(query, fn)
        return function()
          move[fn](query, "textobjects")
        end
      end

      local function set(mode, lhs, rhs, desc)
        map(mode, lhs, rhs, { desc = desc })
      end

      set({ "x", "o" }, "af", select_textobject("@function.outer"), "Select outer function")
      set({ "x", "o" }, "if", select_textobject("@function.inner"), "Select inner function")
      set({ "x", "o" }, "ac", select_textobject("@class.outer"), "Select outer class")
      set({ "x", "o" }, "ic", select_textobject("@class.inner"), "Select inner class")

      set({ "n", "x", "o" }, "]f", movement("@function.outer", "goto_next_start"), "Next function start")
      set({ "n", "x", "o" }, "[f", movement("@function.outer", "goto_previous_start"), "Previous function start")
      set({ "n", "x", "o" }, "]F", movement("@function.outer", "goto_next_end"), "Next function end")
      set({ "n", "x", "o" }, "[F", movement("@function.outer", "goto_previous_end"), "Previous function end")
    end,
  },
}
