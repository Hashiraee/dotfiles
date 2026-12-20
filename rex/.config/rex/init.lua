-- tmux prefix: ctrl+b starts every sequence below.
-- Pressing it twice sends ctrl+b through to the program in the pane.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Reload config (tmux: bind r source-file)
rex.bind("ctrl+b>r", "client.config.reload")

-- Switch panes (tmux: select-pane -L/-D/-U/-R)
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

-- Close pane without confirmation (tmux: kill-pane)
rex.bind("ctrl+b>x", "pane.close")

-- Switch tabs (tmux: select-window -t 1..9, next-window, previous-window)
for i = 1, 9 do
  rex.bind("ctrl+b>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")

-- Picker for tabs, panes and sessions (tmux: choose-tree)
rex.bind("ctrl+b>w", "pane.go_to")

-- Session picker (tmux: choose-session)
rex.bind("ctrl+b>s", "session.switch")

-- Split panes (tmux: % = side by side, " = top and bottom)
-- Rex names keys by the physical key: % is shift+5, " is shift+'
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })

-- Zoom the focused pane to fill the tab; press again to restore (tmux: resize-pane -Z)
rex.bind("ctrl+b>z", "pane.zoom")

-- New tab (tmux: new-window)
rex.bind("ctrl+b>c", "client.tab.new")

-- Close the whole tab (tmux: kill-window). & is shift+7 on a US layout.
rex.bind("ctrl+b>shift+7", "client.tab.close")

-- Toggle the toolbar between tabs across the top and a sidebar
rex.bind("ctrl+b>t", "client.tab_style.toggle")

