return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "mason-org/mason.nvim" },
      {
        "folke/lazydev.nvim",
        ft = "lua", -- only load on lua files
        opts = {
          library = {
            -- See the configuration section for more details
            -- Load luvit types when the `vim.uv` word is found
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          },
        },
      },
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      local lspconfig = vim.lsp.config
      lspconfig.astro = { capabilities = capabilities }
      lspconfig.awk_ls = { capabilities = capabilities }
      lspconfig.bashls = { capabilities = capabilities }
      lspconfig.clangd = { capabilities = capabilities }
      -- lspconfig.dockerls = { capabilities = capabilities }
      lspconfig.gitlab_ci_ls = { capabilities = capabilities }
      -- https://go.dev/gopls/settings
      -- Merges with nvim-lspconfig's lsp/gopls.lua (cmd, filetypes, semanticTokens).
      vim.lsp.config("gopls", {
        capabilities = capabilities,
        settings = {
          gopls = {
            gofumpt = true,
            staticcheck = true,
            usePlaceholders = true,
            analyses = {
              shadow = true,
            },
            hints = {
              assignVariableTypes = true,
              compositeLiteralFields = true,
              compositeLiteralTypes = true,
              constantValues = true,
              functionTypeParameters = true,
              ignoredError = true,
              parameterNames = true,
              rangeVariableTypes = true,
            },
          },
        },
      })
      lspconfig.graphql = { capabilities = capabilities }
      -- helm_ls - experimental
      -- Hover and navigation. Jedi's diagnostics are syntax errors that ruff
      -- also publishes, so drop them and leave diagnostics to ruff.
      lspconfig.jedi_language_server = {
        capabilities = capabilities,
        handlers = {
          ["textDocument/publishDiagnostics"] = function() end,
        },
      }
      lspconfig.ruff = { -- not workin
        init_options = {
          settings = {
            logLevel = "debug",
          },
        },
      }
      lspconfig.lua_ls = { capabilities = capabilities }
      lspconfig.terraformls = {
        capabilities = capabilities,
        filetypes = { "hcl", "terraform", "terraform-vars" },
      }
      lspconfig.ts_ls = {
        capabilities = capabilities,
        filetypes = { "typescript", "typescriptreact" },
      }

      vim.g.markdown_fenced_languages = {
        "ts=typescript",
      }
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end

          -- Ruff advertises hover, so K would merge it with jedi. Ruff's Neovim
          -- guide turns hover off and leaves it to the other Python server.
          if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end

          if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
          end
          if client:supports_method("textDocument/codeLens") then
            vim.lsp.codelens.enable(true, { bufnr = args.buf })
          end

          -- Go is formatted by conform (goimports, then gofumpt). gopls format
          -- would run gofmt afterwards and undo gofumpt.
          if client:supports_method("textDocument/formatting") and vim.bo[args.buf].filetype ~= "go" then
            vim.api.nvim_create_autocmd("BufWritePre", {
              buf = args.buf,
              callback = function()
                vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
              end,
            })
          end
        end,
      })
    end,
  },
}
