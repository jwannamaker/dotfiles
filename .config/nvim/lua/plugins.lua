local map = vim.keymap.set

vim.pack.add({
    { src = "https://github.com/rebelot/kanagawa.nvim" },
    { src = "https://github.com/nvim-mini/mini.nvim" },
    { src = "https://github.com/folke/trouble.nvim" },
    { src = "https://github.com/frabjous/knap" },
    { src = "https://github.com/selimacerbas/live-server.nvim" },
    { src = "https://github.com/selimacerbas/markdown-preview.nvim" },
    { src = "https://github.com/folke/snacks.nvim" },
    { src = "https://github.com/luukvbaal/nnn.nvim" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter",          version = "main" },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
    { src = "https://github.com/R-nvim/R.nvim" },
    { src = "https://github.com/nvim-lua/plenary.nvim" },
    { src = "https://github.com/Civitasv/cmake-tools.nvim" },
    { src = "https://github.com/pimalaya/himalaya-vim9" },
    { src = "https://github.com/magicmonty/sonicpi.nvim" },
    { src = "https://github.com/martineausimon/nvim-lilypond-suite" },
})

vim.cmd("colorscheme kanagawa-wave")

--========================================================================================================

-- Start tree-sitter highlighting for any filetype with an installed parser
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if lang and vim.treesitter.language.add(lang) then
            pcall(vim.treesitter.start, args.buf, lang)
        end
    end,
})

--========================================================================================================

-- Inline markdown + LaTeX rendering
-- snacks.image draws math as images via kitty graphics; render-markdown styles everything else
require("snacks").setup({
    image = {
        enabled = true,
        doc     = { enabled = true, inline = true, float = false },
        math    = { enabled = true },
    },
})

require("mini.icons").setup({

})
require("render-markdown").setup({
    latex = { enabled = false }, -- let snacks handle math
})

map("n", "<leader>tm", "<cmd>RenderMarkdown toggle<cr>", { desc = "Markdown: Toggle render" })

--========================================================================================================

-- mini.pick (fuzzy finder)
require("mini.pick").setup({})
map("n", "<leader>f", ":Pick files<CR>", { desc = "Pick files" })
map("n", "<leader>h", ":Pick help<CR>", { desc = "Pick help" })

--========================================================================================================

-- trouble.nvim (diagnostic list)
require("trouble").setup({})
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })

--========================================================================================================

-- nnn.nvim (file manager)
local builtin = require("nnn").builtin
local function save_close_open(files)
    vim.cmd("write")
    vim.cmd("edit " .. vim.fn.fnameescape(files[1]))
end
require("nnn").setup({
    explorer      = { cmd = "nnn", tabs = false },
    picker        = { border = "rounded" },
    mappings      = {
        { "<C-t>", builtin.open_in_tab },
        { "<C-s>", builtin.open_in_split },
        { "<C-v>", builtin.open_in_vsplit },
        { "<C-p>", builtin.open_in_preview },
        { "<C-y>", builtin.copy_to_clipboard },
        { "<C-o>", save_close_open },
    },
    replace_netrw = "explorer",
})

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

--========================================================================================================

-- knap (LaTeX / Markdown live preview via pandoc + okular/falkon)
vim.g.knap_settings = {
    htmloutputext               = "html",
    htmltohtml                  = "none",
    htmltohtmlviewerlaunch      = "falkon %outputfile%",
    htmltohtmlviewerrefresh     = "none",
    mdoutputext                 = "html",
    mdtohtml                    = "pandoc --standalone %docroot% -o %outputfile%",
    mdtohtmlviewerlaunch        = "falkon %outputfile%",
    mdtohtmlviewerrefresh       = "none",
    mdtopdf                     = "pandoc %docroot% -o %outputfile%",
    mdtopdfviewerlaunch         = "okular --unique %outputfile%",
    mdtopdfviewerrefresh        = "none",
    markdownoutputext           = "html",
    markdowntohtml              = "pandoc --standalone %docroot% -o %outputfile%",
    markdowntohtmlviewerlaunch  = "falkon %outputfile%",
    markdowntohtmlviewerrefresh = "none",
    markdowntopdf               = "pandoc %docroot% -o %outputfile%",
    markdowntopdfviewerlaunch   = "okular --unique %outputfile%",
    markdowntopdfviewerrefresh  = "none",
    texoutputext                = "pdf",
    textopdf                    = "pdflatex -interaction=batchmode -halt-on-error -synctex=1 %docroot%",
    textopdfviewerlaunch        = "okular --unique %outputfile%",
    textopdfviewerrefresh       = "none",
    textopdfforwardjump         = "okular --unique %outputfile%'#src:%line% '%srcfile%",
    textopdfshorterror          = "A=%outputfile% ; LOGFILE=\"${A%.pdf}.log\" ; rubber-info \"$LOGFILE\" 2>&1 | head -n 1",
    delay                       = 250,
}

map({ "n", "v", "i" }, "<F5>", function() require("knap").toggle_autopreviewing() end, { desc = "Knap: Toggle preview" })
map({ "n", "v", "i" }, "<F6>", function() require("knap").forward_jump() end, { desc = "Knap: Forward jump" })

--========================================================================================================


map({ "n", "v" }, "<leader>mp", ":MarkdownPreview<CR>", { desc = "Markdown: Start Preview" })
map({ "n", "v" }, "<leader>mr", ":MarkdownPreviewRefresh<CR>", { desc = "Markdown: Refresh Preview" })

--========================================================================================================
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
    rconsole_split   = "h", -- open R console in a horizontal split below
    rconsole_height  = 15,
    min_editor_width = 72,
    pdfviewer        = "zathura",
})

--========================================================================================================

-- cmake-tools.nvim (configure / build / run CMake projects)
-- Symlinks build/compile_commands.json into the project root so clangd sees the flags.
require("cmake-tools").setup({
    cmake_build_directory            = "build",
    cmake_soft_link_compile_commands = true,
})
map("n", "<leader>cg", "<cmd>CMakeGenerate<CR>", { desc = "CMake: Configure" })
map("n", "<leader>cb", "<cmd>CMakeBuild<CR>", { desc = "CMake: Build" })
map("n", "<leader>cx", "<cmd>CMakeRun<CR>", { desc = "CMake: Run" })
map("n", "<leader>ct", "<cmd>CMakeSelectLaunchTarget<CR>", { desc = "CMake: Pick target" })


--========================================================================================================

-- Sonic Pi for nvim
require("sonicpi").setup({
    server_dir = "/home/johnny/.local/opt/sonic-pi/usr/share/sonic-pi/app/server",
    lsp_diagnostics = false,
    mappings = {},
})

-- Sonic Pi log windows: fixed-width sidebar + toggle
local sp_log = require("sonicpi.log")
local SP_LOG_WIDTH = 0.3 -- fraction of the screen the log column may use

local function sp_valid(cfg)
    return cfg and cfg.window and vim.api.nvim_win_is_valid(cfg.window)
end

local function sp_layout()
    local width = math.floor(vim.o.columns * SP_LOG_WIDTH)
    for _, cfg in ipairs({ sp_log.log, sp_log.cue }) do
        if sp_valid(cfg) then
            vim.api.nvim_win_set_width(cfg.window, width)
            vim.wo[cfg.window].winfixwidth = true -- stop later splits from resizing it
        end
    end
    if sp_valid(sp_log.log) and sp_valid(sp_log.cue) then
        local total = vim.api.nvim_win_get_height(sp_log.log.window)
            + vim.api.nvim_win_get_height(sp_log.cue.window)
        vim.api.nvim_win_set_height(sp_log.log.window, math.floor(total / 2))
    end
end

-- apply the layout when the daemon first opens the windows
local sp_init = sp_log.init
sp_log.init = function()
    sp_init()
    sp_layout()
end

vim.api.nvim_create_user_command("SonicPiToggleLogs", function()
    if sp_valid(sp_log.log) or sp_valid(sp_log.cue) then
        sp_log.hide_logs() -- closes windows, keeps buffers and logging
    elseif sp_log.log or sp_log.cue then
        sp_log.force_log_window()
        sp_log.force_cue_window()
        sp_layout()
    else
        vim.notify("Sonic Pi daemon isn't running (:SonicPiStartDaemon)")
    end
end, {})

vim.api.nvim_create_autocmd("BufEnter", {
    pattern = vim.fn.expand("~/music/sonic-pi") .. "/*.sonicpi",
    callback = function(ev)
        local o = { buffer = ev.buf, silent = true }
        vim.keymap.set("n", "<localleader>sr", "<cmd>SonicPiSendBuffer<cr>", o)
        vim.keymap.set("n", "<localleader>s.", "<cmd>SonicPiStop<cr>", o)
        vim.keymap.set("n", "<localleader>sl", "<cmd>SonicPiToggleLogs<cr>", o)
    end,
})



--========================================================================================================

require("nvls").setup({
    lilypond = {
        options = {
            pdf_viewer = "zathura",
        },
    },
    player = {
        options = {
            midi_synth = "fluidsynth",
            audio_format = "wav",
        },
    },
})

-- recompile on save so zathura reloads the PDF
vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = { "*.ly", "*.ily" },
    callback = function() vim.cmd("LilyCmp") end,
})

