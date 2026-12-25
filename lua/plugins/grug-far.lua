-- <leader>R for replace; <leader>s belongs to Flash.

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
