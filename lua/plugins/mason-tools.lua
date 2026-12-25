-- CLI tools installed through Mason for conform.nvim.

return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "stylua",
        "shfmt",
        "taplo",
        "prettier",
        "biome",
        "mdformat",
        "clang-format",
      },
      auto_update = false,
      run_on_start = true,
    },
  },
}
