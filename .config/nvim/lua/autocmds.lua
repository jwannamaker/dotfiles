local user_group = vim.api.nvim_create_augroup("ZenUser", { clear = true })

-- Auto-create parent directory on save (handles new files in non-existent dirs)
vim.api.nvim_create_autocmd("BufWritePre", {
    group    = user_group,
    callback = function(event)
        if event.match:match("^%w%w+:[\\/][\\/]") then return end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})

-- Restore last cursor position when reopening a file
vim.api.nvim_create_autocmd("BufReadPost", {
    group    = user_group,
    callback = function(event)
        local mark   = vim.api.nvim_buf_get_mark(event.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(event.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Python: ruff format + pydoc lookup
vim.api.nvim_create_autocmd("FileType", {
    group   = user_group,
    pattern = "python",
    callback = function()
        vim.keymap.set("n", "<leader>cf", function()
            vim.lsp.buf.format({ name = "ruff", async = true })
        end, { buffer = true, desc = "Python: Format with Ruff" })

        vim.keymap.set("n", "<leader>pd", function()
            vim.cmd("split | terminal pydoc " .. vim.fn.expand("<cword>"))
        end, { buffer = true, desc = "Python: Pydoc Lookup" })
    end,
})

-- SQL: format with sqls
vim.api.nvim_create_autocmd("FileType", {
    group   = user_group,
    pattern = { "sql", "mysql" },
    callback = function()
        vim.keymap.set("n", "<leader>cf", function()
            vim.lsp.buf.format({ name = "sqls", async = true })
        end, { buffer = true, desc = "SQL: Format with sqls" })
    end,
})

-- Prose: word wrap + spell check for text-heavy filetypes
vim.api.nvim_create_autocmd("FileType", {
    group   = user_group,
    pattern = { "text", "markdown", "gitcommit", "tex" },
    callback = function()
        vim.opt_local.wrap  = true
        vim.opt_local.spell = true
    end,
})
