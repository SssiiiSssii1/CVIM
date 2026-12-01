return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  -- Lazy-loaded by the :Telescope command and by the Telescope keymaps in
  -- lua/config/keymaps.lua. Empty opts still runs telescope.setup().
  cmd = "Telescope",
  opts = {},
}
