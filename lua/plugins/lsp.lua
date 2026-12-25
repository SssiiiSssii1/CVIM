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

      -- Prefer path aliases and package.json auto-imports; keep legacy
      -- decorators working in files outside a tsconfig.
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

      -- Compose schema for the yaml.docker-compose filetype set in autocmds.lua.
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

      -- Use the gopls from `go install`; Mason's package needs Go >= 1.27.
      local gopls = vim.fn.expand("~/go/bin/gopls")
      if vim.fn.executable(gopls) == 1 then
        vim.lsp.config("gopls", {
          cmd = { gopls },
        })
      end

      vim.lsp.enable(servers.names())

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("cvim_lsp_attach", { clear = true }),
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
      ensure_installed = require("config.lsp").mason_install_names(),
      automatic_enable = true,
    },
  },
  {
    "mason-org/mason.nvim",
    -- Load at startup so Mason's bin dir is on PATH before vim.lsp.enable().
    lazy = false,
    opts = {},
  },
}
