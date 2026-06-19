-- =======================================================================
-- 1. GLOBAL & PRIORITY SETTINGS
-- =======================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.loader.enable() -- Byte compile for speed suggested by Gemini

-- =======================================================================
-- 2. OPTIONS (Grouped Logically)
-- =======================================================================
local opt = vim.opt

-- UI & Focus
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.scrolloff = 999     -- Keep cursor centered vertically
opt.sidescrolloff = 999 -- Natural horizontal scroll
opt.signcolumn = "yes"
opt.termguicolors = true
opt.laststatus = 3 -- Global statusline (minimalist)
opt.winblend = 10  -- Slight transparency for floating windows
opt.winborder = "rounded"

-- vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "InsertEnter", "InsertLeave" }, {
--     callback = function()
--         vim.cmd("normal! zz")
--     end,
-- })

-- Text Formatting
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true
opt.wrap = true
opt.linebreak = true -- Don't break words

-- Search settings
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- File handling
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.updatetime = 300
opt.autowrite = true

-- Clipboard integration
opt.clipboard = vim.env.SSH_TTY and "" or "unnamedplus" -- Sync with system clipboard

-- Completion
opt.complete = ".,w,b,u,i,o"
opt.completeopt = "menuone,fuzzy,noselect"
opt.shortmess:append("c")
opt.pumheight = 5
opt.pumblend = 10 -- Popup menu transparency

-- Folding
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = true -- Start with folds open

-- =======================================================================
-- 3. PLUGINS & THEME
-- =======================================================================
vim.pack.add({
    { src = "https://github.com/rebelot/kanagawa.nvim" },
    { src = "https://github.com/nvim-mini/mini.nvim" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/folke/trouble.nvim" },
    { src = "https://github.com/frabjous/knap" },
    { src = "https://github.com/selimacerbas/live-server.nvim" },
    { src = "https://github.com/selimacerbas/markdown-preview.nvim" },
})

vim.cmd("colorscheme kanagawa-wave")
require("mini.pick").setup({})
require("mini.surround").setup({})
require("oil").setup({ columns = { "icon" }, view_options = { show_hidden = true } })
require("trouble").setup({})


-- =======================================================================
-- 4. VIRTUAL LSP ENGINE (Core Logic)
-- =======================================================================
local lsp_ns = vim.api.nvim_create_namespace("lsp_zen")
local sig_timer = (vim.uv or vim.loop).new_timer()

-- Custom virtual line signature handler
vim.lsp.handlers["textDocument/signatureHelp"] = function(_, result, ctx)
    vim.api.nvim_buf_clear_namespace(ctx.bufnr, lsp_ns, 0 - 1)
    if result and result.signatures[1] then
        local row = vim.api.nvim_win_get_cursor(0)[1] - 1
        vim.api.nvim_buf_set_extmark(ctx.bufnr, lsp_ns, row, 0, {
            virt_lines = { { { " ╭ " .. result.signatures[1].label, "Comment" } } },
            virt_lines_above = true,
        })
    end
end

-- Clear the signature helper when leaving insert mode or moving away
vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
    callback = function()
        vim.api.nvim_buf_clear_namespace(0, lsp_ns, 0, -1)
    end,
})

-- Main LSP hook
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        local buf = args.buf

        local function supports(method)
            return client:supports_method(method)
        end
        -- Enable native completion
        if supports("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, buf, { autoselect = true })
        end

        -- Deloyed signature trigger (minimize distraction)
        if supports("textDocument/signatureHelp") then
            vim.api.nvim_create_autocmd("TextChangedI", {
                buffer = buf,
                callback = function()
                    sig_timer:stop()
                    sig_timer:start(600, 0, vim.schedule_wrap(function()
                        if vim.api.nvim_get_mode().mode == 'i' then
                            vim.lsp.buf.signature_help()
                        end
                    end))
                end,
            })
        end

        -- Keymaps (standard lsp)
        local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = buf, desc = "LSP: " .. desc })
        end
        map("K", vim.lsp.buf.hover, "Hover")
        map("gd", vim.lsp.buf.definition, "Go to Definition")
        map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
        map("<leader>cr", vim.lsp.buf.rename, "Rename")
        -- map("<leader>cf", vim.lsp.buf.fomat, "Code Format")
    end,
})

-- =======================================================================
-- 5. LANGUAGE SPECIFICS (FileType Refactor)
-- =======================================================================
vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function()
        vim.keymap.set("n", "<leader>cf", function()
            vim.lsp.buf.format({ name = "ruff", async = true })
        end, { buffer = true, desc = "Python: Format with Ruff" })

        -- Custom Pydoc lookup in a floating term
        vim.keymap.set("n", "<leader>pd", function()
            local word = vim.fn.expand("<cword>")
            vim.cmd("split | terminal pydoc " .. word)
        end, { buffer = true, desc = "Python: Pydoc Lookup" })
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = { "text", "markdown", "gitcommit", "tex" },
    callback = function()
        vim.opt_local.wrap = true
        vim.opt_local.spell = true
    end,
})


-- =======================================================================
-- 6. SYSTEM & UTILITY AUTOCMDs
-- =======================================================================
local user_group = vim.api.nvim_create_augroup("ZenUser", { clear = true })

-- Compile and run current file with Ctrl+5
vim.keymap.set('n', '<C-5>', function()
    local file = vim.fn.expand('%')
    local out = vim.fn.expand('%:r')
    vim.cmd('split | terminal g++-15 -std=c++23 -o ' .. out .. ' ' .. file .. ' && ./' .. out)
end)

-- Auto-create directory on save
vim.api.nvim_create_autocmd("BufWritePre", {
    group = user_group,
    callback = function(event)
        if event.match:match("^%w%w+:[\\/][\\/]") then return end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})

-- Restore cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
    group = user_group,
    callback = function(event)
        local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(event.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})


-- =======================================================================
-- 7. KEYMAPS
-- =======================================================================
local map = vim.keymap.set
local opts = { silent = true }

-- Manual completion trigger
map("i", "<C-Space>", "<C-x><C-o>", { desc = "Trigger Autocomplete Options" })

-- Tab selection of complete
map("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-n>" -- if menu is open, tab moves down to select options
    else
        return "<Tab>" -- if menu is closed, tab behaves normally as indent
    end
end, { expr = true, noremap = true, desc = "Select Next Autocomplete Option" })

map("i", "<S-Tab>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-p>" -- shift + tab moves up the autocomplete
    else
        return "<S-Tab>"
    end
end, { expr = true, noremap = true, desc = "Select Previous Autocomplete Option" })

-- Confirm selection by pressing enter to close the menu and accept the text match
map("i", "<CR>", function()
    if vim.fn.pumvisible() == 1 then
        return "<C-y>" -- accept completion choice natively
    else
        return "<CR>"
    end
end, { expr = true, noremap = true })

-- System and essentials
map("n", "<leader>w", ":update<CR>", { desc = "Update" })
map("n", "<leader>q", ":quit<CR>", { desc = "Quit" })
map("n", "<leader>so", ":source %<CR>", { desc = "Source current file" })
map("n", "<leader>cf", vim.lsp.buf.format, { desc = "Format buffer" })

-- Better line start/end (more comfortable than $ and ^)
map("i", "<C-l>", "<C-o>$", { desc = "Go to end of line" })
map("i", "<C-h>", "<C-o>^", { desc = "Go to start of line" })
map({ "n", "v" }, "<C-h>", "^", { desc = "Go to start of line" })
map({ "n", "v" }, "<C-l>", "$", { desc = "Go to end of line" })

-- Smart j/k: moves by visual lines when no count, real lines with count
map({ "n", "v" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "v" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "v" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "v" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- Move lines up/down (Alt+j/k like VSCode)
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })
map("v", "J", ":move '>+1<CR>gv=gv", { desc = "Move Block Down" })
map("v", "K", ":move '<-2<CR>gv=gv", { desc = "Move Block Up" })

-- Undo break points (really useful for u not undoing EVERYTHING)
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ":", ":<c-g>u")
map("i", "<CR>", "<CR><c-g>u")
map("i", ";", ";<c-g>u")

-- Better indenting (stay in visual mode)
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Better paste (doesn't replace clipboard with deleted text)
map("v", "p", '"_dP', opts)

-- Select all content
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all", noremap = true, silent = true })

-- Copy whole file to clipboard
map("n", "<C-c>", ":%y+<CR>", opts)

-- Close all folds except current one (for focus)
map("n", "zv", "zMzvzz", { desc = "Close all folds except the current one" })

-- Smart fold navigation (close current, open next/previous)
map("n", "zj", "zcjzOzz", { desc = "Close current fold when open. Always open next fold." })
map("n", "zk", "zckzOzz", { desc = "Close current fold when open. Always open previous fold." })

-- Commenting (add comment above/below current line)
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- Plugin keymaps -------------------------------
map("n", "<leader>e", ":Oil<CR>", { desc = "Oil" })
map("n", "<leader>h", ":Pick help<CR>", { desc = "Mini.Pick help" })
map("n", "<leader>f", ":Pick files<CR>", { desc = "Mini.Pick files" })

map({ "n", "v" }, "<leader>mp", ":MarkdownPreview<CR>", { desc = "Markdown: Start Preview" })
map({ "n", "v" }, "<leader>mr", ":MarkdownPreviewRefresh<CR>", { desc = "Markdown: Refresh Preview" })

-- Virtual lines & Diagnostic messages
local virtual_lines_enabled = true
vim.diagnostic.config({ virtual_text = false, virtual_lines = { current_line = true } })
map("n", "<leader>td", function()
    virtual_lines_enabled = not virtual_lines_enabled

    vim.diagnostic.config({
        virtual_lines = virtual_lines_enabled and { current_line = false } or false
    })

    local status = virtual_lines_enabled and "Enabled" or "Disabled"
    vim.notify("Virtual lines: " .. status, vim.log.levels.INFO)
end, { desc = "Toggle Virtual Line Diagnostics" })

-- REPLACING WITH TROUBLE.NVIM
-- -- Toggle window for ALL diagnostic messages across the entire project
-- map("n", "<leader>qfa", function()
--     vim.diagnostic.setqflist()
-- end, { desc = "Diagnostics: Open Project Quickfix Window" })
--
-- -- Toggle window for diagnostics ONLY in the current active file
-- map("n", "<leader>qf", function()
--     vim.diagnostic.setloclist()
-- end, { desc = "Diagnostics: Open File Location Window" })

vim.g.knap_settings = {
    htmloutputext = "html",
    htmltohtml = "none",
    htmltohtmlviewerlaunch = "falkon %outputfile%",
    htmltohtmlviewerrefresh = "none",
    mdoutputext = "html",
    mdtohtml = "pandoc --standalone %docroot% -o %outputfile%",
    mdtohtmlviewerlaunch = "falkon %outputfile%",
    mdtohtmlviewerrefresh = "none",
    mdtopdf = "pandoc %docroot% -o %outputfile%",
    mdtopdfviewerlaunch = "okular --unique %outputfile%",
    mdtopdfviewerrefresh = "none",
    markdownoutputext = "html",
    markdowntohtml = "pandoc --standalone %docroot% -o %outputfile%",
    markdowntohtmlviewerlaunch = "falkon %outputfile%",
    markdowntohtmlviewerrefresh = "none",
    markdowntopdf = "pandoc %docroot% -o %outputfile%",
    markdowntopdfviewerlaunch = "okular --unique %outputfile%",
    markdowntopdfviewerrefresh = "none",
    texoutputext = "pdf",
    textopdf = "pdflatex -interaction=batchmode -halt-on-error -synctex=1 %docroot%",
    textopdfviewerlaunch = "okular --unique %outputfile%",
    textopdfviewerrefresh = "none",
    textopdfforwardjump = "okular --unique %outputfile%'#src:%line% '%srcfile%",
    textopdfshorterror = "A=%outputfile% ; LOGFILE=\"${A%.pdf}.log\" ; rubber-info \"$LOGFILE\" 2>&1 | head -n 1",
    delay = 250
}

-- Force native pack system to load lspconfig
vim.cmd("packadd nvim-lspconfig")

-- LSP server startup
vim.lsp.enable({
    "arduino_language_server",
    "bashls",
    "clangd",
    "cssls",
    "cmake",
    "copilot",
    "html",
    "jinja_lsp",
    "jsonls",
    "lua_ls",
    "pyright",
    "ruff",
    "texlab",
    "ts_ls",
})


vim.lsp.config('*', { capabilities = { textDocument = { semanticTokens = { multilineTokenSupport = true } } } })

vim.filetype.add {
    extension = {
        html = { 'jinja', 'html' },
    },
}
