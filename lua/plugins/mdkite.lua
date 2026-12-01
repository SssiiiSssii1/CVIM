return {
  {
    "selimacerbas/mdkite.nvim",
    dependencies = {
      "selimacerbas/kitehost.nvim",
    },
    -- Without this, :MdKite is not a lazy-load trigger: typing the command
    -- manually before the key has ever been pressed gives E492.
    cmd = "MdKite",
    keys = {
      {
        "<leader>mp",
        "<cmd>MdKite<cr>",
        desc = "Markdown: Start live preview",
        -- Scopes the mapping to Markdown buffers only.
        ft = "markdown",
      },
    },
  },
}
