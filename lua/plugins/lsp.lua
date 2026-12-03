return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "saghen/blink.cmp",
    },
    config = function()
      local servers = require("config.lsp")
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim" },
            },
          },
        },
      })

      -- Single TypeScript server. These are the ts_ls equivalents of the CVIM
      -- vtsls preferences: prefer path aliases, include package.json sources in
      -- auto-imports, keep alias-style renames, and offer module exports as
      -- completion items. The js/ts key mirrors VS Code's inferred-project
      -- setting so legacy NestJS/TypeORM decorators do not produce false errors
      -- in files outside a tsconfig.
      vim.lsp.config("ts_ls", {
        settings = {
          typescript = {
            preferences = {
              importModuleSpecifier = "non-relative",
              includePackageJsonAutoImports = "on",
              useAliasesForRenames = true,
            },
            suggest = {
              autoImports = true,
              includeCompletionsForModuleExports = true,
            },
          },
          javascript = {
            preferences = {
              importModuleSpecifier = "non-relative",
              includePackageJsonAutoImports = "on",
              useAliasesForRenames = true,
            },
            suggest = {
              autoImports = true,
              includeCompletionsForModuleExports = true,
            },
          },
          ["js/ts"] = {
            implicitProjectConfig = {
              experimentalDecorators = true,
            },
          },
        },
      })

      -- Compose files are detected in lua/config/autocmds.lua and set to
      -- yaml.docker-compose. Associate the Compose spec schema so the server
      -- validates service keys instead of only generic YAML syntax.
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = {
              enable = true,
              url = "https://www.schemastore.org/api/json/catalog.json",
            },
            schemas = {
              ["https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json"] = {
                "docker-compose*.yml",
                "docker-compose*.yaml",
                "compose*.yml",
                "compose*.yaml",
              },
            },
          },
        },
      })

      -- Mason's gopls package currently requires Go >= 1.27, but this
      -- system has Go 1.26. Use the gopls already installed via `go install`.
      local gopls = vim.fn.expand("~/go/bin/gopls")
      if vim.fn.executable(gopls) == 1 then
        vim.lsp.config("gopls", {
          cmd = { gopls },
        })
      end

      -- Enable every server from the shared list. mason-lspconfig.nvim also
      -- enables any additional server installed through Mason (:LspInstall).
      vim.lsp.enable(servers.names())

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(key, action, desc)
            vim.keymap.set("n", key, action, {
              buffer = args.buf,
              desc = desc,
            })
          end

          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gI", vim.lsp.buf.implementation, "Go to implementation")
          map("gy", vim.lsp.buf.type_definition, "Go to type definition")
          map("gr", vim.lsp.buf.references, "Find references")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    version = "2.*",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "neovim/nvim-lspconfig",
      "mason-org/mason.nvim",
    },
    opts = {
      -- One list drives both installation and enablement. automatic_enable
      -- also enables anything installed later with :LspInstall.
      ensure_installed = require("config.lsp").mason_install_names(),
      automatic_enable = true,
    },
  },
  {
    "mason-org/mason.nvim",
    -- Load at startup so Mason prepends its bin directory to PATH before
    -- vim.lsp.enable() tries to start the servers it installed.
    lazy = false,
    opts = {},
  },
}
