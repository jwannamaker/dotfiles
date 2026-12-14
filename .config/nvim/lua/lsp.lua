-- nvim-lspconfig sits in pack/*/opt/; load it now so its lsp/*.lua configs
-- are on the runtimepath before vim.lsp.enable() runs below.
vim.cmd("packadd nvim-lspconfig")

-- ==========================================================================
-- Signature help: render as a virtual line above the cursor
-- ==========================================================================
local lsp_ns    = vim.api.nvim_create_namespace("lsp_zen")
local sig_timer = (vim.uv or vim.loop).new_timer()

vim.lsp.handlers["textDocument/signatureHelp"] = function(_, result, ctx)
    vim.api.nvim_buf_clear_namespace(ctx.bufnr, lsp_ns, 0, -1)
    if result and result.signatures and result.signatures[1] then
        local row = vim.api.nvim_win_get_cursor(0)[1] - 1
        vim.api.nvim_buf_set_extmark(ctx.bufnr, lsp_ns, row, 0, {
            virt_lines       = { { { " ╭ " .. result.signatures[1].label, "Comment" } } },
            virt_lines_above = true,
        })
    end
end

vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave" }, {
    callback = function()
        vim.api.nvim_buf_clear_namespace(0, lsp_ns, 0, -1)
    end,
})

-- ==========================================================================
-- LspAttach: completion, signature help, buffer keymaps
-- ==========================================================================
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        local buf    = args.buf

        local function supports(method)
            return client:supports_method(method)
        end

        if supports("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, buf, { autoselect = true })
        end

        if supports("textDocument/signatureHelp") then
            vim.api.nvim_create_autocmd("TextChangedI", {
                buffer   = buf,
                callback = function()
                    sig_timer:stop()
                    sig_timer:start(600, 0, vim.schedule_wrap(function()
                        if vim.api.nvim_get_mode().mode == "i" then
                            vim.lsp.buf.signature_help()
                        end
                    end))
                end,
            })
        end

        local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = buf, desc = "LSP: " .. desc })
        end
        map("K",            vim.lsp.buf.hover,       "Hover")
        map("gd",           vim.lsp.buf.definition,  "Go to Definition")
        map("<leader>ca",   vim.lsp.buf.code_action, "Code Action")
        map("<leader>cr",   vim.lsp.buf.rename,      "Rename")
    end,
})

-- ==========================================================================
-- Diagnostics
-- ==========================================================================
local vl_enabled = true
vim.diagnostic.config({ virtual_text = false, virtual_lines = { current_line = true } })

vim.keymap.set("n", "<leader>td", function()
    vl_enabled = not vl_enabled
    vim.diagnostic.config({ virtual_lines = vl_enabled and { current_line = true } or false })
    vim.notify("Virtual lines: " .. (vl_enabled and "Enabled" or "Disabled"), vim.log.levels.INFO)
end, { desc = "Toggle Virtual Line Diagnostics" })

-- ==========================================================================
-- Servers
-- ==========================================================================
vim.lsp.config("*", {
    capabilities = { textDocument = { semanticTokens = { multilineTokenSupport = true } } },
})

-- sqls: use the project's config.yml (DB connection) when the root has one
vim.lsp.config("sqls", {
    cmd = function(dispatchers, config)
        local cmd = { "sqls" }
        local cfg = config.root_dir and (config.root_dir .. "/config.yml")
        if cfg and vim.uv.fs_stat(cfg) then
            vim.list_extend(cmd, { "-config", cfg })
        end
        return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir })
    end,
})

vim.lsp.enable({
    "arduino_language_server",
    "bashls",
    "clangd",
    "cmake",
    "copilot",
    "cssls",
    "html",
    "jinja_lsp",
    "jsonls",
    "lua_ls",
    "pyright",
    "r_language_server",
    "ruff",
    "sqls",
    "texlab",
    "ts_ls",
})
