local opt = vim.opt

-- UI
opt.number         = true
opt.relativenumber = true
opt.cursorline     = true
opt.scrolloff      = 999
opt.sidescrolloff  = 999
opt.signcolumn     = "yes"
opt.termguicolors  = true
opt.laststatus     = 3
opt.winblend       = 10
opt.winborder      = "rounded"

-- Text
opt.tabstop     = 4
opt.softtabstop = 4
opt.shiftwidth  = 4
opt.expandtab   = true
opt.smartindent = true
opt.wrap        = true
opt.linebreak   = true

-- Search
opt.ignorecase = true
opt.smartcase  = true
opt.hlsearch   = false
opt.incsearch  = true

-- Files
opt.swapfile    = false
opt.backup      = false
opt.undofile    = true
opt.updatetime  = 300
opt.autowrite   = true

-- Clipboard (skip sync over SSH)
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus"

-- Completion
opt.complete     = ".,w,b,u,i,o"
opt.completeopt  = "menuone,fuzzy,noselect"
opt.shortmess:append("c")
opt.pumheight = 5
opt.pumblend  = 10

-- Folding: foldlevel=99 keeps all folds open when a buffer is first opened
opt.foldmethod = "expr"
opt.foldexpr   = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = true
opt.foldlevel  = 99

-- Folding from https://github.com/nvim-treesitter/nvim-treesitter
vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.wo[0][0].foldmethod = "expr"

-- Treat .html files as jinja+html (needed for jinja_lsp + html LSP to both attach)
vim.filetype.add({ extension = { html = { "jinja", "html" } } })
