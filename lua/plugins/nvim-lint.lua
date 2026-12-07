return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  enabled = true,
  config = function()
    local lint = require("lint")
    lint.linters_by_ft = {
      go = { "golangcilint" },
      javascript = { "eslint_d" },
      javascriptreact = { "eslint_d" },
      json = { "jsonlint" },
      make = { "checkmake" },
      proto = { "buf" },
      -- Python lint comes from the Ruff language server. Running ruff here too
      -- published the same codes a second time.
      sql = { "sqlfluff" },
      svelte = { "eslint_d" },
      typescript = { "eslint_d" },
      typescriptreact = { "eslint_d" },
      -- yaml = { "yamllint" },
    }

    local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = lint_augroup,
      callback = function()
        lint.try_lint()
      end,
    })
  end,
}
