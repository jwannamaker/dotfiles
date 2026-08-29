vim.pack.add({
    { src = "https://github.com/rebelot/kanagawa.nvim" },
    { src = "https://github.com/nvim-mini/mini.nvim" },
    { src = "https://github.com/folke/trouble.nvim" },
    { src = "https://github.com/frabjous/knap" },
    { src = "https://github.com/selimacerbas/markdown-preview.nvim" },
    { src = "https://github.com/luukvbaal/nnn.nvim" },
    { src = "https://github.com/R-nvim/R.nvim" },
})

vim.cmd("colorscheme kanagawa-wave")

-- mini.pick (fuzzy finder)
require("mini.pick").setup({})

-- trouble.nvim (diagnostic list)
require("trouble").setup({})

-- nnn.nvim (file manager)
local builtin = require("nnn").builtin
local function save_close_open(files)
    vim.cmd("write")
    vim.cmd("edit " .. vim.fn.fnameescape(files[1]))
end
require("nnn").setup({
    explorer = { cmd = "nnn", tabs = false },
    picker   = { border = "rounded" },
    mappings = {
        { "<C-t>", builtin.open_in_tab },
        { "<C-s>", builtin.open_in_split },
        { "<C-v>", builtin.open_in_vsplit },
        { "<C-p>", builtin.open_in_preview },
        { "<C-y>", builtin.copy_to_clipboard },
        { "<C-o>", save_close_open },
    },
    replace_netrw = "explorer",
})

-- knap (LaTeX / Markdown live preview via pandoc + okular/falkon)
vim.g.knap_settings = {
    htmloutputext            = "html",
    htmltohtml               = "none",
    htmltohtmlviewerlaunch   = "falkon %outputfile%",
    htmltohtmlviewerrefresh  = "none",
    mdoutputext              = "html",
    mdtohtml                 = "pandoc --standalone %docroot% -o %outputfile%",
    mdtohtmlviewerlaunch     = "falkon %outputfile%",
    mdtohtmlviewerrefresh    = "none",
    mdtopdf                  = "pandoc %docroot% -o %outputfile%",
    mdtopdfviewerlaunch      = "okular --unique %outputfile%",
    mdtopdfviewerrefresh     = "none",
    markdownoutputext         = "html",
    markdowntohtml            = "pandoc --standalone %docroot% -o %outputfile%",
    markdowntohtmlviewerlaunch = "falkon %outputfile%",
    markdowntohtmlviewerrefresh = "none",
    markdowntopdf             = "pandoc %docroot% -o %outputfile%",
    markdowntopdfviewerlaunch = "okular --unique %outputfile%",
    markdowntopdfviewerrefresh = "none",
    texoutputext             = "pdf",
    textopdf                 = "pdflatex -interaction=batchmode -halt-on-error -synctex=1 %docroot%",
    textopdfviewerlaunch     = "okular --unique %outputfile%",
    textopdfviewerrefresh    = "none",
    textopdfforwardjump      = "okular --unique %outputfile%'#src:%line% '%srcfile%",
    textopdfshorterror       = "A=%outputfile% ; LOGFILE=\"${A%.pdf}.log\" ; rubber-info \"$LOGFILE\" 2>&1 | head -n 1",
    delay                    = 250,
}

-- R.nvim (send code to R console, object browser, inline help)
-- All keymaps are buffer-local to R/Rmd/Quarto files and use <LocalLeader>
-- (space), so they shadow global keymaps only inside R buffers — intentional.
--
-- Essential defaults (in R files):
--   <space>rf   Start R               <space>rq   Quit R
--   <space>l    Send line             <space>d    Send line + move down
--   <space>ss   Send selection        <space>pp   Send paragraph
--   <space>aa   Send whole file       <space>ro   Object browser
--   <space>rh   Help for word         <space>rv   View data frame
require("r").setup({
    rconsole_split  = "h",   -- open R console in a horizontal split below
    rconsole_height = 15,
    min_editor_width = 72,
    pdfviewer = "okular",
})

-- optional: matugen color integration (graceful no-op if not installed)
local ok, matugen = pcall(require, "matugen")
if ok then matugen.setup() end

-- Plugin keymaps
local map = vim.keymap.set

-- mini.pick
map("n", "<leader>f", ":Pick files<CR>", { desc = "Pick files" })
map("n", "<leader>h", ":Pick help<CR>",  { desc = "Pick help" })

-- nnn: open explorer rooted at current file's directory
map("n", "<leader>e", ":NnnExplorer %:p:h<CR>", { desc = "nnn explorer" })

-- nnn: standalone picker in a bottom split; opens picked file in a new tab
map("n", "<leader>n", function()
    local tmp = vim.fn.tempname()
    vim.cmd("botright split | resize 15")
    vim.fn.jobstart("nnn -p " .. tmp, {
        term    = true,
        on_exit = function()
            vim.cmd("bdelete!")
            local f = io.open(tmp, "r")
            if f then
                local path = f:read("*l"); f:close(); os.remove(tmp)
                if path and #path > 0 then vim.cmd("tabedit " .. vim.fn.fnameescape(path)) end
            end
        end,
    })
    vim.cmd("startinsert")
end, { desc = "nnn picker (split)" })

-- trouble.nvim
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>",               { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",  { desc = "Buffer Diagnostics (Trouble)" })

-- knap (live preview)
map({ "n", "v", "i" }, "<F5>", function() require("knap").toggle_autopreviewing() end, { desc = "Knap: Toggle preview" })
map({ "n", "v", "i" }, "<F6>", function() require("knap").forward_jump() end,          { desc = "Knap: Forward jump" })

-- markdown-preview.nvim
map({ "n", "v" }, "<leader>mp", ":MarkdownPreview<CR>",        { desc = "Markdown: Start Preview" })
map({ "n", "v" }, "<leader>mr", ":MarkdownPreviewRefresh<CR>", { desc = "Markdown: Refresh Preview" })
