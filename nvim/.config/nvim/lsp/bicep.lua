return {
    cmd = {
        "dotnet",
        "--roll-forward-on-no-candidate-fx",
        "2",
        vim.fs.normalize("~/.local/bin/bicep-langserver/Bicep.LangServer.dll")
    },
    filetypes = { 'bicep' },
    root_markers = { 'main.bicep', '.git' },
    get_language_id = function(bufnr, filetype)
        if vim.api.nvim_buf_get_name(bufnr):match('%.bicepparam$') then
            return 'bicep-params'
        end
        return filetype
    end,
    settings = {
        bicep = {
            diagnostics = {
                enable = true,
            },
            formatting = {
                enable = true,
            },
            hover = {
                enable = true,
            },
            completions = {
                enable = true,
            },
            validation = {
                enable = true,
            },
            trace = {
                server = "off",
            }
        }
    },
    init_options = {
        enableSnippets = true
    }
}
