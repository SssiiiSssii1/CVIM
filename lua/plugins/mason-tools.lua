-- Formatters and other CLI tools that Mason should keep installed.
-- mason-lspconfig only manages language servers, so tools used by conform.nvim
-- need to be declared here to make formatting work on a fresh machine.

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
