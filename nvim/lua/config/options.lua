-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Python provider za Molten i druge plugine
vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim/python-venv/bin/python")

-- Clipboard - eksplicitno sync sa system clipboard
vim.opt.clipboard = "unnamedplus"
