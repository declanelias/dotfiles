-- Rex keybindings migrated from zellij (~/.config/zellij/config.kdl).
-- That file sets clear-defaults=true, so only its own bindings are migrated.
-- zellij's normal mode is Rex with no mode active; its other modes are Rex key modes.

-- zellij bindings that run an action and then `SwitchToMode "Normal"`.
rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

-- Normal mode (config.kdl:8-23 and the shared_except blocks that include normal)
rex.bind("alt+h", "pane.focus", { direction = "left" })
rex.bind("alt+j", "pane.focus", { direction = "down" })
rex.bind("alt+k", "pane.focus", { direction = "up" })
rex.bind("alt+l", "pane.focus", { direction = "right" })
rex.bind("alt+f", "pane.zoom")
rex.bind("alt+[", "client.tab.previous")
rex.bind("alt+-", "client.tab.previous")
rex.bind("alt+]", "client.tab.next")
rex.bind("alt+=", "client.tab.next")
rex.bind("alt+shift+=", "client.tab.next")
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+g", "client.mode.enter", { name = "locked" })
rex.bind("alt+p", "client.mode.enter", { name = "pane" })
rex.bind("alt+t", "client.mode.enter", { name = "tab" })
rex.bind("alt+m", "client.mode.enter", { name = "move" })
rex.bind("alt+r", "pane.split", { direction = "right" })
rex.bind("alt+d", "pane.split", { direction = "down" })

-- Locked mode (config.kdl:25-27). zellij's locked mode passes every key except
-- Ctrl g to the program, so this mode is not exclusive and hands the program
-- the keys bound above instead of running them.
rex.bind("locked/ctrl+g", "client.mode.exit_all")
for _, key in ipairs{
  "esc",
  "alt+h", "alt+j", "alt+k", "alt+l", "alt+f",
  "alt+[", "alt+-", "alt+]", "alt+=", "alt+shift+=",
  "alt+1", "alt+2", "alt+3", "alt+4", "alt+5", "alt+6", "alt+7", "alt+8", "alt+9",
  "alt+p", "alt+t", "alt+m", "alt+r", "alt+d",
} do
  rex.bind("locked/" .. key, "pane.send_key", { key = key })
end

-- Resize mode (config.kdl:28-40). Nothing in config.kdl enters it.
rex.mode("resize", { exclusive = true })
rex.bind("resize/r", "client.mode.exit_all")
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

-- Pane mode (config.kdl:41-59)
rex.mode("pane", { exclusive = true })
rex.bind("pane/p", "client.mode.exit_all")
rex.bind("pane/alt+p", "client.mode.exit_all")
rex.bind("pane/h", "pane.focus", { direction = "left" })
rex.bind("pane/left", "pane.focus", { direction = "left" })
rex.bind("pane/j", "pane.focus", { direction = "down" })
rex.bind("pane/down", "pane.focus", { direction = "down" })
rex.bind("pane/k", "pane.focus", { direction = "up" })
rex.bind("pane/up", "pane.focus", { direction = "up" })
rex.bind("pane/l", "pane.focus", { direction = "right" })
rex.bind("pane/right", "pane.focus", { direction = "right" })
rex.bind("pane/tab", "pane.focus_next")
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/c", "then_normal", { action = "pane.rename" })

-- Move mode (config.kdl:60-68)
rex.mode("move", { exclusive = true })
rex.bind("move/m", "client.mode.exit_all")
rex.bind("move/alt+m", "client.mode.exit_all")
rex.bind("move/h", "pane.move", { direction = "left" })
rex.bind("move/left", "pane.move", { direction = "left" })
rex.bind("move/j", "pane.move", { direction = "down" })
rex.bind("move/down", "pane.move", { direction = "down" })
rex.bind("move/k", "pane.move", { direction = "up" })
rex.bind("move/up", "pane.move", { direction = "up" })
rex.bind("move/l", "pane.move", { direction = "right" })
rex.bind("move/right", "pane.move", { direction = "right" })

-- Tab mode (config.kdl:69-96)
rex.mode("tab", { exclusive = true })
rex.bind("tab/t", "client.mode.exit_all")
rex.bind("tab/alt+t", "client.mode.exit_all")
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/left", "client.tab.previous")
rex.bind("tab/up", "client.tab.previous")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/l", "client.tab.next")
rex.bind("tab/right", "client.tab.next")
rex.bind("tab/down", "client.tab.next")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
rex.bind("tab/1", "then_normal", { action = "client.tab.goto", args = { index = 1 } })
rex.bind("tab/2", "then_normal", { action = "client.tab.goto", args = { index = 2 } })
rex.bind("tab/3", "then_normal", { action = "client.tab.goto", args = { index = 3 } })
rex.bind("tab/4", "then_normal", { action = "client.tab.goto", args = { index = 4 } })
rex.bind("tab/5", "then_normal", { action = "client.tab.goto", args = { index = 5 } })
rex.bind("tab/6", "then_normal", { action = "client.tab.goto", args = { index = 6 } })
rex.bind("tab/7", "then_normal", { action = "client.tab.goto", args = { index = 7 } })
rex.bind("tab/8", "then_normal", { action = "client.tab.goto", args = { index = 8 } })
rex.bind("tab/9", "then_normal", { action = "client.tab.goto", args = { index = 9 } })

-- shared_except blocks (config.kdl:174-202), bound in each migrated mode they cover.
for _, m in ipairs{ "resize", "pane", "move", "tab" } do
  rex.bind(m .. "/ctrl+g", "client.mode.enter", { name = "locked" })
  rex.bind(m .. "/esc", "client.mode.exit_all")
  rex.bind(m .. "/enter", "client.mode.exit_all")
  rex.bind(m .. "/alt+r", "then_normal", { action = "pane.split", args = { direction = "right" } })
  rex.bind(m .. "/alt+d", "then_normal", { action = "pane.split", args = { direction = "down" } })
end
for _, m in ipairs{ "resize", "move", "tab" } do
  rex.bind(m .. "/alt+p", "client.mode.enter", { name = "pane" })
end
for _, m in ipairs{ "resize", "pane", "move" } do
  rex.bind(m .. "/alt+t", "client.mode.enter", { name = "tab" })
end
for _, m in ipairs{ "resize", "pane", "tab" } do
  rex.bind(m .. "/alt+m", "client.mode.enter", { name = "move" })
end
