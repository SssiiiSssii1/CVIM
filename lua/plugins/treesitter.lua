return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()

      -- Re-register aliases after nvim-treesitter setup, which overwrites them.
      vim.treesitter.language.register("yaml", "yaml.docker-compose")
      vim.treesitter.language.register("json5", "jsonc")
      vim.treesitter.language.register("cpp", "c")

      require("nvim-treesitter").install({
        "lua",
        "cpp",
        "javascript",
        "typescript",
        "tsx",
        "go",
        "rust",
        "json",
        "json5",
        "yaml",
        "toml",
        "html",
        "css",
        "bash",
        "markdown",
        "markdown_inline",
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("cvim_treesitter", { clear = true }),
        pattern = {
          "lua",
          "c",
          "cpp",
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "go",
          "rust",
          "json",
          "jsonc",
          "yaml",
          "toml",
          "html",
          "css",
          "sh",
          "bash",
          "markdown",
        },
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)
        end,
      })
    end,
  },
}
