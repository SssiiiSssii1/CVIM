-- Teach LuaLS about lazy.nvim's plugin modules and Neovim's luv API while
-- editing this config. The blink.cmp source is wired up in completion.lua.

return {
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
}
