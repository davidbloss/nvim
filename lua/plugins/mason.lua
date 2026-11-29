return {
  {
    "mason-org/mason.nvim",
    enabled = true,
    config = true,
  },
  {
    -- Depends on nvim-lspconfig so vim.lsp.config defaults exist before
    -- automatic_enable calls vim.lsp.enable. lsp.lua must not depend back
    -- on this plugin, or lazy.nvim would have a cycle.
    "mason-org/mason-lspconfig.nvim",
    enabled = true,
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = true,
  },
}
