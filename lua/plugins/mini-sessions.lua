-- Save and restore editor sessions with mini.sessions. Sessions are global by
-- default (stored under stdpath("data")/session) so they do not litter repos.

return {
  {
    "nvim-mini/mini.sessions",
    event = "VeryLazy",
    opts = {
      autoread = false,
      autowrite = true,
    },
    keys = {
      {
        "<leader>Ps",
        function()
          require("mini.sessions").select()
        end,
        desc = "Select session",
      },
      {
        "<leader>Pl",
        function()
          require("mini.sessions").read()
        end,
        desc = "Load latest session",
      },
      {
        "<leader>Pw",
        function()
          local default = vim.fn.fnamemodify(vim.fn.getcwd(), ":t") .. ".vim"
          vim.ui.input({ prompt = "Session name: ", default = default }, function(name)
            if name and vim.trim(name) ~= "" then
              require("mini.sessions").write(vim.trim(name), { force = true })
            end
          end)
        end,
        desc = "Write session",
      },
      {
        "<leader>Pd",
        function()
          require("mini.sessions").select("delete")
        end,
        desc = "Delete session",
      },
    },
  },
}
