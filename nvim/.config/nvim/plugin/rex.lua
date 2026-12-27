-- Yank the selection as a fenced code block under a "file:first-last" header.
local function selection()
  vim.cmd('normal! "zy')
  local code = (vim.fn.getreg("z"):gsub("\n$", ""))
  code = (code:gsub("\t", "  "))
  local header = string.format("%s:%d-%d",
    vim.fn.expand("%:."), vim.fn.line("'<"), vim.fn.line("'>"))
  return string.format("%s\n```%s\n%s\n```\n", header, vim.bo.filetype, code)
end

-- tmux version
local function send_tmux(text)
  vim.fn.system({ "tmux", "load-buffer", "-b", "nvim-sel", "-" }, text)
  vim.fn.system({ "tmux", "paste-buffer", "-d", "-r", "-b", "nvim-sel", "-t", "{left}" })
  vim.fn.system({ "tmux", "select-pane", "-t", "{left}" })
end

-- Rex version
-- Run a rex command. Returns its output, or nil after reporting a failure.
local function rex(args, stdin)
  local res = vim.system(vim.list_extend({ "rex" }, args), { stdin = stdin, text = true }):wait()
  if res.code ~= 0 then
    vim.notify("rex: " .. vim.trim(res.stderr), vim.log.levels.ERROR)
    return nil
  end
  return res.stdout
end

local function send_rex(text)
  if not vim.env.REX_BLOCK then
    vim.notify("Not running inside Rex", vim.log.levels.WARN)
    return
  end

  -- Rex can't address "the pane to the left" directly, so focus it and look up
  -- which pane that was. --wrap matches tmux's {left}.
  if not rex({ "focus", "left", "--wrap" }) then return end
  local out = rex({ "session", "inspect", "--json" })
  if not out then return end

  local session = vim.json.decode(out)
  local target
  for _, window in ipairs(session.windows) do
    if window.window_id == session.active_window_id then
      target = window.focused_block_id
    end
  end
  if not target or target == vim.env.REX_BLOCK then
    vim.notify("No other Rex pane in this tab", vim.log.levels.WARN)
    return
  end

  rex({ "send", "-b", target }, text)
end

-- Rex on macOS, tmux everywhere else.
local send = vim.fn.has("mac") == 1 and send_rex or send_tmux

vim.keymap.set("x", "<leader>cs", function()
  send(selection())
end, { desc = "Send selection to Claude Code pane" })
