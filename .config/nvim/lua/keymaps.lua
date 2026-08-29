local map = vim.keymap.set

-- ==========================================================================
-- Completion menu
-- ==========================================================================
map("i", "<C-Space>", "<C-x><C-o>", { desc = "Trigger completion" })

map("i", "<Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, noremap = true, desc = "Completion: next / indent" })

map("i", "<S-Tab>", function()
    return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, noremap = true, desc = "Completion: prev / unindent" })

-- Single <CR> binding: accept completion if menu is open, otherwise insert
-- newline and set an undo break-point so u rolls back one "sentence" at a time.
map("i", "<CR>", function()
    if vim.fn.pumvisible() == 1 then return "<C-y>" end
    return "<CR><C-g>u"
end, { expr = true, noremap = true })

-- ==========================================================================
-- Essentials
-- ==========================================================================
map("n", "<leader>w",  ":update<CR>",        { desc = "Save" })
map("n", "<leader>q",  ":quit<CR>",          { desc = "Quit" })
map("n", "<leader>so", ":source %<CR>",       { desc = "Source file" })
map("n", "<leader>cf", vim.lsp.buf.format,    { desc = "Format buffer" })

-- ==========================================================================
-- Movement
-- ==========================================================================
map("i", "<C-l>", "<C-o>$", { desc = "End of line" })
map("i", "<C-h>", "<C-o>^", { desc = "Start of line" })
map({ "n", "v" }, "<C-h>", "^", { desc = "Start of line" })
map({ "n", "v" }, "<C-l>", "$", { desc = "End of line" })

-- Visual-line-aware j/k (real lines when a count is given, e.g. 5j)
map({ "n", "v" }, "j",      "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "v" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "v" }, "k",      "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map({ "n", "v" }, "<Up>",   "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- ==========================================================================
-- Editing
-- ==========================================================================
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==",           { desc = "Move line down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==",     { desc = "Move line up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi",                           { desc = "Move line down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi",                           { desc = "Move line up" })
map("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv",       { desc = "Move block down" })
map("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move block up" })
map("v", "J",     ":move '>+1<CR>gv=gv", { desc = "Move block down" })
map("v", "K",     ":move '<-2<CR>gv=gv", { desc = "Move block up" })

-- Undo break-points at common punctuation (u rolls back one "sentence" at a time)
map("i", ",",  ",<C-g>u")
map("i", ".",  ".<C-g>u")
map("i", ":",  ":<C-g>u")
map("i", ";",  ";<C-g>u")

-- Indenting: stay in visual mode after < / >
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Paste without clobbering clipboard (visual mode)
map("v", "p", '"_dP', { silent = true })

-- Select / yank whole file
map("n", "<C-a>", "gg<S-v>G",  { desc = "Select all",          noremap = true, silent = true })
map("n", "<C-c>", ":%y+<CR>",  { desc = "Copy file to clipboard", silent = true })

-- Comment helpers (open a commented blank line above/below without leaving normal mode)
map("n", "gco", "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Below" })
map("n", "gcO", "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>", { desc = "Add Comment Above" })

-- ==========================================================================
-- Folding
-- ==========================================================================
map("n", "zv", "zMzvzz",  { desc = "Focus current fold" })
map("n", "zj", "zcjzOzz", { desc = "Next fold" })
map("n", "zk", "zckzOzz", { desc = "Prev fold" })

-- ==========================================================================
-- Language-specific
-- ==========================================================================

-- C++: compile with g++ -std=c++20 and run in the kitty "output" tab
local function run_cpp()
    vim.cmd("write")
    local file = vim.fn.expand("%:p")
    local bin  = vim.fn.expand("%:p:r")
    local cmd  = string.format(
        "g++ -std=c++20 -o %s %s && %s\r",
        vim.fn.shellescape(bin), vim.fn.shellescape(file), vim.fn.shellescape(bin)
    )
    vim.fn.system({
        "kitty", "@", "--to", os.getenv("KITTY_LISTEN_ON"),
        "send-text", "--match", "title:output", cmd,
    })
end
map("n", "<C-5>", run_cpp, { desc = "C++: compile and run" })
