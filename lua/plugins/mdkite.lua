return {
  {
    "selimacerbas/mdkite.nvim",
    dependencies = {
      "selimacerbas/kitehost.nvim",
    },
    -- Register cmd so :MdKite works before the key is used (otherwise E492).
    cmd = "MdKite",
    keys = {
      {
        "<leader>mp",
        "<cmd>MdKite<cr>",
        desc = "Markdown: Start live preview",
        ft = "markdown",
      },
    },
  },
}
