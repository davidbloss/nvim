local set = vim.opt_local
set.expandtab = false
set.tabstop = 4
set.shiftwidth = 0

local map = function(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = true, desc = desc })
end

map("<localleader>ie", "<cmd>GoIfErr<cr>", "if err != nil")
map("<localleader>ta", "<cmd>GoTagAdd json<cr>", "add json tag")
map("<localleader>tr", "<cmd>GoTagRm json<cr>", "remove json tag")
map("<localleader>ga", "<cmd>GoTestAdd<cr>", "gotests for function")
map("<localleader>gA", "<cmd>GoTestsAll<cr>", "gotests for file")
map("<localleader>im", "<cmd>GoImpl<cr>", "impl interface")
