-- Project-wide search and replace with a live preview.
-- The <leader>s prefix already belongs to Flash, so replace lives under
-- <leader>R to keep Flash immediate instead of waiting on timeoutlen.
-- grug-far defers every require, making `cmd` and `keys` real lazy triggers.

return {
  {
    "MagicDuck/grug-far.nvim",
    cmd = { "GrugFar", "GrugFarWithin" },
    keys = {
      {
        "<leader>Rr",
        function()
          require("grug-far").open({ visualSelectionUsage = "auto-detect" })
        end,
        mode = { "n", "x" },
        desc = "Replace in project",
      },
      {
        "<leader>Rw",
        function()
          require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
        end,
        desc = "Replace word under cursor",
      },
      {
        "<leader>Rb",
        function()
          require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
        end,
        desc = "Replace in current buffer",
      },
    },
    opts = {},
  },
}
