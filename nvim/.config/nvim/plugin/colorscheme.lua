local rose_pine = require("rose-pine")
rose_pine.setup({
    variant = "main",
    extend_background_behind_borders = true,
    styles = {
        transparency = true,
    },
})

local nightfox = require("nightfox")
nightfox.setup({
    options = {
        transparent = false,
    },
})

vim.cmd.colorscheme("rose-pine")
-- vim.cmd.colorscheme("terafox")
