local vault = "~/Workspace/github.com/Hashiraee/notes"
if vim.fn.isdirectory(vim.fn.expand(vault)) == 0 then
    return
end

local obsidian = require("obsidian")
obsidian.setup({
    legacy_commands = false,
    ui = {
        enable = false,
    },
    workspaces = {
        {
            name = "notes",
            path = vault,
        },
    },
    daily_notes = {
        folder = "daily",
    },
})

-- Keymaps
vim.keymap.set("n", "<leader>of", "<cmd>Obsidian quick_switch<cr>")
vim.keymap.set("n", "<leader>os", "<cmd>Obsidian search<cr>")
vim.keymap.set("n", "<leader>od", "<cmd>Obsidian dailies<cr>")
vim.keymap.set("n", "<leader>ot", "<cmd>Obsidian today<cr>")
vim.keymap.set("n", "<leader>on", "<cmd>Obsidian tomorrow<cr>")
vim.keymap.set("n", "<leader>op", "<cmd>Obsidian yesterday<cr>")
