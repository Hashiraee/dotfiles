local assets = {
    dir = " ",
    file = " ",
    lsp = {
        server = " ",
        error = " ",
        warning = " ",
        info = " ",
        hint = " ",
    },
    git = {
        branch = "󰘬 ",
        added = " ",
        changed = " ",
        removed = " ",
    },
}


local severity = vim.diagnostic.severity
local diagnostics = {
    { level = severity.ERROR, hl = "DiagnosticError", icon = assets.lsp.error },
    { level = severity.WARN, hl = "DiagnosticWarn", icon = assets.lsp.warning },
    { level = severity.HINT, hl = "DiagnosticHint", icon = assets.lsp.hint },
    { level = severity.INFO, hl = "DiagnosticInfo", icon = assets.lsp.info },
}

-- clashes[kind][hl]: that diagnostic color is the bar color in that mode.
local clashes = {}


-- Colors come from the colorscheme, unless it defines these groups itself.
local function set_highlights()
    local function color(group, attr)
        return vim.api.nvim_get_hl(0, { name = group, link = false })[attr]
    end

    local sources = {
        Normal = "Function",
        Insert = "Type",
        Visual = "PreProc",
        Replace = "Keyword",
        Command = "DiagnosticError",
        Inactive = "String",
    }
    local text = color("CurSearch", "fg") or color("Normal", "bg")

    for kind, source in pairs(sources) do
        vim.api.nvim_set_hl(0, "Statusline" .. kind, { fg = text, bg = color(source, "fg"), default = true })

        local bar = color("Statusline" .. kind, "bg")
        clashes[kind] = {}
        for _, d in ipairs(diagnostics) do
            clashes[kind][d.hl] = color(d.hl, "fg") == bar
        end
    end
end


local modes = {
    ["n"] = "NORMAL",
    ["no"] = "NORMAL",
    ["v"] = "VISUAL",
    ["V"] = "VISUAL-LINE",
    [""] = "VISUAL-BLOCK",
    ["s"] = "SELECT",
    ["S"] = "SELECT-LINE",
    [""] = "SELECT-BLOCK",
    ["i"] = "INSERT",
    ["ic"] = "INSERT",
    ["R"] = "REPLACE",
    ["Rv"] = "VISUAL-REPLACE",
    ["c"] = "COMMAND",
    ["cv"] = "VIM-EX",
    ["ce"] = "EX",
    ["r"] = "PROMPT",
    ["rm"] = "MOAR",
    ["r?"] = "CONFIRM",
    ["!"] = "SHELL",
    ["t"] = "TERMINAL",
}


local mode_kinds = {
    ["n"] = "Normal",
    ["i"] = "Insert",
    ["v"] = "Visual",
    ["V"] = "Visual",
    ["\22"] = "Visual",
    ["R"] = "Replace",
    ["c"] = "Command",
    ["t"] = "Command",
}


local function mode()
    local current_mode = vim.api.nvim_get_mode().mode
    local name = modes[current_mode] or modes[current_mode:sub(1, 1)] or current_mode
    return string.format(" %s ", name):upper()
end


local function mode_kind()
    return mode_kinds[vim.api.nvim_get_mode().mode:sub(1, 1)] or "Normal"
end


local function accent()
    return "%#Statusline" .. mode_kind() .. "#"
end


local function git()
---@diagnostic disable-next-line: undefined-field
    local git_info = vim.b.gitsigns_status_dict
    if not git_info or git_info.head == "" then
        return ""
    end

    local added = git_info.added and (assets.git.added .. git_info.added .. " ") or ""
    local changed = git_info.changed and (assets.git.changed .. git_info.changed .. " ") or ""
    local removed = git_info.removed and (assets.git.removed .. git_info.removed .. " ") or ""

    if git_info.added == 0 then
        added = ""
    end
    if git_info.changed == 0 then
        changed = ""
    end
    if git_info.removed == 0 then
        removed = ""
    end

    return " " .. assets.git.branch .. git_info.head .. " " .. added .. changed .. removed
end


local function lsp_progress()
    local Lsp = vim.lsp.status()
    if not Lsp or Lsp == "" then
        return ""
    end

    -- Extract the percentage using pattern matching
    local percentage = tonumber(string.match(Lsp, "(%d+)%%")) or 0

    -- Extract the operation or title (optional customization)
    local title = string.match(Lsp, ": ([^:]+)") or "Processing"

    -- Spinner animation frames
    local spinners = {
        "", "", "",
    }

    -- Success icons
    local success_icon = {
        "", "", "",
    }

    -- Calculate the spinner frame based on time
    local ms = vim.uv.hrtime() / 1000000
    local frame = math.floor(ms / 120) % #spinners

    -- Format the output based on the percentage
    if percentage >= 50 then
        return string.format(" %%<%s %s (%d%%%%) ", success_icon[frame + 1], title, percentage)
    else
        return string.format(" %%<%s %s (%d%%%%) ", spinners[frame + 1], title, percentage)
    end
end


-- Format of vim.diagnostic.status()
vim.diagnostic.config({
    status = {
        format = function(counts)
            local hidden = clashes[mode_kind()]
            local parts = {}
            for _, d in ipairs(diagnostics) do
                if counts[d.level] then
                    local hl = hidden[d.hl] and accent() or ("%$" .. d.hl .. "$")
                    table.insert(parts, hl .. d.icon .. counts[d.level] .. " ")
                end
            end
            return table.concat(parts)
        end,
    },
})


local function lsp_status()
    if next(vim.lsp.get_clients()) == nil then
        return ""
    end

    return " " .. assets.lsp.server .. "LSP "
end


local function file_position()
    local current_line = vim.fn.line(".")
    local total_line = vim.fn.line("$")

    if current_line == 1 then
        return " Top "
    elseif current_line == vim.fn.line("$") then
        return " Bottom "
    end

    local result, _ = math.modf((current_line / total_line) * 100)
    return " " .. result .. "%%" .. " "
end


local function line_info()
    local row = vim.fn.line(".")
    local column = vim.fn.col(".")
    return " " .. row .. ":" .. column .. " "
end


local function filetype()
    local file_name = vim.fn.expand("%:t")
    local extension = vim.fn.expand("%:e")
    local icon = require("nvim-web-devicons").get_icon(file_name, extension)

    if icon == nil then
        return " %(%m %)" .. assets.file .. " "
    else
        return " %(%m %)" .. icon .. " " .. file_name .. " "
    end
end


local function directory()
    local dir_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
    return " " .. assets.dir .. dir_name .. " "
end


Statusline = {}

function Statusline.active()
    return table.concat({
        accent(),
        mode(),
        git(),
        lsp_progress(),
        vim.diagnostic.status(),
        "%=",
        lsp_status(),
        file_position(),
        line_info(),
        filetype(),
        directory(),
    })
end

function Statusline.inactive()
    return table.concat({
        "%#StatuslineInactive#",
        " %f",
        "%=",
        directory(),
    })
end

local statusline_group = vim.api.nvim_create_augroup("Statusline", { clear = true })

vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
    group = statusline_group,
    callback = function()
        if vim.api.nvim_win_get_config(0).relative ~= "" then
            return
        end
        vim.opt_local.statusline = "%!v:lua.Statusline.active()"
    end,
})

vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
    group = statusline_group,
    callback = function()
        if vim.api.nvim_win_get_config(0).relative ~= "" then
            return
        end
        vim.opt_local.statusline = "%!v:lua.Statusline.inactive()"
    end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
    group = statusline_group,
    callback = set_highlights,
})

set_highlights()
