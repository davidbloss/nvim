return {
  {
    "olexsmir/gopher.nvim",
    ft = "go",
    build = function()
      require("gopher").install_deps({ sync = true })
    end,
    opts = {},
  },
}
