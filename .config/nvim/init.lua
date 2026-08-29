vim.g.mapleader      = " "
vim.g.maplocalleader = " "
vim.loader.enable()

require("options")
require("plugins")
require("lsp")
require("autocmds")
require("keymaps")
