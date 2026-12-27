vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.api.nvim_create_autocmd("PackChanged", {
    desc = "Run :TSUpdate after nvim-treesitter is installed or updated",
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
            if not ev.data.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            vim.cmd("TSUpdate")
        end
    end,
})

local function gh(repo)
    return "https://github.com/" .. repo
end

vim.pack.add({
    -- Colorschemes
    { src = gh("rose-pine/neovim"), name = "rose-pine" },
    gh("EdenEast/nightfox.nvim"),

    -- Libraries
    gh("nvim-lua/plenary.nvim"),
    gh("nvim-tree/nvim-web-devicons"),
    gh("b0o/SchemaStore.nvim"),

    -- Editor
    gh("folke/snacks.nvim"),
    gh("lewis6991/gitsigns.nvim"),
    { src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },
    { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
    gh("obsidian-nvim/obsidian.nvim"),

    -- Treesitter
    { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
    { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
    gh("nvim-treesitter/nvim-treesitter-context"),
})
