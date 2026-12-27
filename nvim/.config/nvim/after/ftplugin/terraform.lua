-- Tab options for terraform files
vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2

vim.bo.commentstring = '# %s'

-- Automatically format .tf and .tfvars files on save
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
    group = vim.api.nvim_create_augroup("terraform_format", { clear = true }),
    pattern = { "*.tf", "*.tfvars" },
    callback = function(args)
        if #vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" }) > 0 then
            vim.lsp.buf.format({ bufnr = args.buf })
        end
    end,
})
