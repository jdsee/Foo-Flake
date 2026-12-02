-- Rex config, tmux style. Linked from ~/.config/rex/init.lua via
-- mkOutOfStoreSymlink (home/desktop/rex/default.nix): edit here, then ctrl+f r.
--
-- Rex matches the character the active layout types, unshifted. These keys
-- assume a US-based layout (EurKEY, home/desktop/eurkey.nix): " is shift+'.

require("sessionizer")

local prefix = "ctrl+f"
local function bind(key, action, args)
  rex.bind(prefix .. ">" .. key, action, args)
end

-- Prefix ----------------------------------------------------------------------

bind("ctrl+f", "pane.send_key", { key = "ctrl+f" }) -- send-prefix
bind("r", "client.config.reload")                   -- source-file
bind("shift+;", "client.palette.toggle")            -- :  command-prompt

-- Tabs (tmux windows) -----------------------------------------------------------

bind("c", "client.tab.new")
bind("ctrl+c", "client.tab.new")
bind("shift+7", "client.tab.close")                 -- &  kill-window
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
bind(",", "client.tab.rename")
for i = 1, 9 do                                     -- base-index 1
  bind(tostring(i), "client.tab.goto", { index = i })
end

-- Sessions ------------------------------------------------------------------------

bind("s", "session.switch")
bind("g", "sessionizer")                            -- tmux-sessionizer.sh
bind("shift+l", "last_session")                     -- L  switch-client -l
bind("shift+h", "home_session")                     -- H  main session (sessionizer.lua)

rex.action{
  name  = "last_session",
  title = "Go to Last Session",
  run   = function(ctx, args)
    local r, err = rex.call("focus_history.reverse", { not_session_id = ctx.session_id })
    if r == nil then error(err, 0) end
    if r.reversed then
      rex.client.queue("session.select", { session_id = r.session_id, window_id = r.window_id })
    end
  end,
}
bind("shift+4", "session.rename")                   -- $
bind("shift+9", "session.previous")                 -- (
bind("shift+0", "session.next")                     -- )

-- Panes ---------------------------------------------------------------------------

bind("shift+'", "pane.split", { direction = "right" }) -- "  split-window -h
bind("shift+5", "pane.split", { direction = "down" })  -- %  split-window
bind("x", "client.close")                              -- kill-pane: pane, else tab
bind("z", "pane.zoom")                                 -- resize-pane -Z
bind("o", "pane.focus_next")                           -- select-pane -t :.+
bind(";", "client.navigate.back")                      -- last-pane
bind("shift+1", "pane.move_to_new_tab")                -- !  break-pane
bind("shift+e", "pane.balance")                        -- E  select-layout -E

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  bind(key, "pane.focus", { direction = dir })
  bind(dir, "pane.focus", { direction = dir })
end

-- Resize: ctrl+hjkl by 5 (bind -r), ctrl+arrows by 1, alt+arrows by 5.
-- ctrl+f ctrl+r enters repeat mode to resize without the prefix.
rex.mode("repeat", { exclusive = true })
bind("ctrl+r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  bind("ctrl+" .. key, "pane.resize", { amount = 5, direction = dir })
  rex.bind("repeat/ctrl+" .. key, "pane.resize", { amount = 5, direction = dir })
  bind("ctrl+" .. dir, "pane.resize", { amount = 1, direction = dir })
  bind("alt+" .. dir, "pane.resize", { amount = 5, direction = dir })
end

-- Copy mode: Rex's copy mode already has vi keys (v, y, /, ?).
bind("[", "pane.copy_mode.enter")                   -- copy-mode
bind("pageup", "pane.copy_mode.enter")
bind("]", "pane.paste")                             -- paste-buffer

-- Ghostty -------------------------------------------------------------------------

rex.bind("alt+r", "client.config.reload")
rex.bind("ctrl+shift+c", "pane.copy")
rex.bind("ctrl+shift+v", "pane.paste")
