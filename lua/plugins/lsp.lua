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
      -- https://github.com/Freed-Wu/autotools-language-server
      lspconfig.autotools_ls = { capabilities = capabilities }
      lspconfig.awk_ls = { capabilities = capabilities }
      lspconfig.bashls = { capabilities = capabilities }
      lspconfig.clangd = { capabilities = capabilities }
      -- lspconfig.dockerls = { capabilities = capabilities }
      -- prettier formats css/scss. provideFormatter would also register the
      -- server's formatter and run it after conform on save.
      lspconfig.cssls = {
        capabilities = capabilities,
        init_options = { provideFormatter = false },
      }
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
      -- prettier formats html. See cssls for why provideFormatter is off.
      lspconfig.html = {
        capabilities = capabilities,
        init_options = { provideFormatter = false },
      }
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
      -- https://rust-analyzer.github.io/book/configuration.html
      -- Merges with nvim-lspconfig's lsp/rust_analyzer.lua (cmd, root_dir, lens).
      -- Inlay hints are enabled for every attached client in LspAttach below.
      vim.lsp.config("rust_analyzer", {
        capabilities = capabilities,
        settings = {
          ["rust-analyzer"] = {
            check = { command = "clippy" },
            cargo = { allFeatures = true },
          },
        },
      })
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

          -- conform formats these. A second LSP format would undo gofumpt,
          -- prettier, or rustfmt. Make stays unformatted so recipe tabs survive.
          local skip_lsp_format = {
            css = true,
            go = true,
            html = true,
            make = true,
            rust = true,
            scss = true,
          }
          if client:supports_method("textDocument/formatting") and not skip_lsp_format[vim.bo[args.buf].filetype] then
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
