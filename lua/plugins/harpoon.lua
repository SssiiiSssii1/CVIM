-- Harpoon 2 pinned-file list; keymaps live in lua/config/keymaps/plugins.lua.
return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      -- setup() must run before list()/ui are used.
      require("harpoon"):setup()
    end,
  },
}
