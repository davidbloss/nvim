-- General
vim.keymap.set("n", "<leader>w", function()
  vim.cmd("write")
end)
vim.keymap.set("n", "<leader>q", "<CMD>confirm quitall<CR>")
vim.keymap.set("n", "<leader>h", "<CMD>set hlsearch!<CR>")

-- Text movements
vim.keymap.set("n", "Y", "yy")
vim.keymap.set("n", "Y", "yy")
-- `-` opens the parent directory in oil.nvim. Move a line down with <leader>-.
vim.keymap.set("n", "<leader>-", "ddp")
vim.keymap.set("n", "_", "ddkP")

-- Surround text
vim.keymap.set("n", '<leader>"', 'viw<ESC>a"<ESC>bi"<ESC>lel')
vim.keymap.set("n", "<leader>'", "viw<ESC>a'<ESC>bi'<ESC>lel")
vim.keymap.set("n", "<leader>[", "viw<ESC>a]<ESC>bi[<ESC>lel")
vim.keymap.set("n", "<leader>(", "viw<ESC>a)<ESC>bi(<ESC>lel")
vim.keymap.set("n", "<leader>{", "viw<ESC>a}<ESC>bi{<ESC>lel")
vim.keymap.set("n", "<leader><", "viw<ESC>a><ESC>bi<<ESC>lel")

-- Buffer navigation
vim.keymap.set("n", "<C-d>", "<C-d>M")
vim.keymap.set("n", "<C-u>", "<C-u>M")
vim.keymap.set("n", "<C-f>", "<C-f>M")
vim.keymap.set("n", "<C-b>", "<C-b>M")
vim.keymap.set("n", "H", "<CMD>bprevious<CR>")
vim.keymap.set("n", "L", "<CMD>bnext<CR>")

-- TELESCOPE TODO
-- actions.delete_buffer({prompt_bufnr})

-- Window navigation
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<F1>", "<ESC>")
vim.keymap.set("n", "+", "<CMD>NvimTreeFindFileToggle!<CR>")

vim.keymap.set("n", "gd", "<CMD>lua vim.lsp.buf.definition()<CR>")

-- Git
vim.keymap.set("n", "<leader>G", "<CMD>G<CR>")
vim.keymap.set("n", "<leader>gb", "<CMD>Git blame<CR>")

-- Edit thing
vim.keymap.set("n", "<leader>ez", "<CMD>edit ~/.zshrc<CR>")

-- Lua execute
vim.keymap.set("n", "<leader><leader>x", "<cmd>source %<CR>")
vim.keymap.set("n", "<leader>x", ":<CMD>lua<CR>")
vim.keymap.set("v", "<leader>x", ":lua<CR>")

-- `float = true` is deprecated (Nvim 0.12+); open the float from on_jump instead
local function open_diagnostic_float(diagnostic, bufnr)
  if diagnostic then
    vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
  end
end
vim.keymap.set("n", "[d", function()
  vim.diagnostic.jump({ count = -1, on_jump = open_diagnostic_float })
end)
vim.keymap.set("n", "]d", function()
  vim.diagnostic.jump({ count = 1, on_jump = open_diagnostic_float })
end)
vim.keymap.set("n", "<leader>yd", function()
  local lines = {}
  for _, d in ipairs(vim.diagnostic.get(0)) do
    table.insert(lines, string.format("%s:%d:%d: %s", vim.fn.expand("%:."), d.lnum + 1, d.col + 1, d.message))
  end
  vim.fn.setreg("+", table.concat(lines, "\n"))
  vim.notify(("%d diagnostics copied"):format(#lines))
end, { desc = "Copy buffer diagnostics" })

-- Terminal
vim.keymap.set("n", "T", function()
  vim.cmd.vnew()
  vim.cmd.term()
  vim.cmd.wincmd("J")
  vim.cmd.resize(20)
  vim.cmd("startinsert")
end)
