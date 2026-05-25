-- Global Options
vim.filetype.add {
    extension = {
        vert = "glsl",
        frag = "glsl",
        geom = "glsl",
        comp = "glsl",
    },
}

vim.opt.clipboard = 'unnamedplus' -- use system clipboard
vim.opt.completeopt = {'menu', 'menuone', 'noselect'}
vim.opt.mouse = 'a'		-- allow mouse to be used

-- UI config
vim.opt.number = true	        -- show absolute number
vim.opt.relativenumber = true   -- add numbers to each line on left side
vim.opt.splitbelow = true	-- open new vertical split bottom
vim.opt.splitright = true	-- open new horizontal split right

-- Searching
vim.opt.incsearch = true	-- search as characters are entered
vim.opt.hlsearch = false	-- do not highlight matches (annoying)
vim.opt.ignorecase = true	-- ignore case in searches by default
vim.opt.smartcase = true	-- but make it case sensitive if an uppercase is entered

-- Tabs
vim.opt.tabstop = 4		-- number of visual spaces per TAB
vim.opt.softtabstop = 4		-- number of spaces in tab when editing
vim.opt.shiftwidth = 4		-- insert 4 spaces on TAB
vim.opt.expandtab = true	-- tabs are spaces (mainly for Python)
