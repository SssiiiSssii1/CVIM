-- Harpoon 2: a small per-project list of pinned files for instant jumping.
-- Keymaps live in lua/config/keymaps.lua, following the Telescope pattern:
-- they load this plugin on first use and call harpoon:setup() via config.
return {
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      -- setup() must run before list()/ui are used. Defaults are fine: the
      -- list is keyed per project and persisted under stdpath("data").
      require("harpoon"):setup()
    end,
  },
}
