-- LSP rename with live in-buffer preview. The command itself is a lazy-load
-- trigger, and the key loads the plugin before invoking it.

local function rename()
  local word = vim.fn.expand("<cword>")
  if word == "" then
    vim.notify("Rename: no word under cursor", vim.log.levels.WARN)
    return
  end
  vim.cmd("IncRename " .. word)
end

return {
  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    keys = {
      {
        "<leader>cr",
        function()
          require("lazy").load({ plugins = "inc-rename.nvim" })
          rename()
        end,
        desc = "Rename symbol (live preview)",
      },
      {
        "<leader>rn",
        function()
          require("lazy").load({ plugins = "inc-rename.nvim" })
          rename()
        end,
        desc = "Rename symbol (live preview)",
      },
    },
    opts = {
      input_buffer_type = "snacks",
    },
  },
}
