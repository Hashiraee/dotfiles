-- Install with: brew install terraform-ls

---@type vim.lsp.Config
return {
    cmd = { "terraform-ls", "serve" },
    filetypes = { 'terraform' },
    root_markers = { '.terraform', '.git' },
    init_options = {
        ignoreSingleFileWarning = true,
        experimentalFeatures = {
            validateOnSave = true,
        },
    },
    get_language_id = function(bufnr, filetype)
        if vim.api.nvim_buf_get_name(bufnr):match('%.tfvars$') then
            return 'terraform-vars'
        end
        return filetype
    end,
}
