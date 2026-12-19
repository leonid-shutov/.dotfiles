-- Desktop layout: what launches at startup, where each app is pinned, and the
-- SUPER + <letter> keys that jump to the lettered workspaces. This is a
-- personal file (not an Omarchy default), so `omarchy refresh hyprland` will
-- never recreate or overwrite it.
--
-- One row per app, launched by `launch` (a desktop app), `webapp` (a URL in the
-- browser), or `tui` (a terminal command, wrapped in a terminal window). `key` is
-- optional; when set, SUPER + <key> focuses that workspace, overriding whatever
-- Omarchy bound the key to. `move_key` binds a second combo that sends the
-- focused window there.

local layout = {
  -- Numbered workspaces
  { ws = "1", class = "kitty", launch = "kitty" },
  { ws = "2", class = "firefox", launch = "firefox" },
  -- tuigram is a TUI, so it runs inside a terminal window; omarchy-launch-tui
  -- gives it the app-id org.omarchy.tuigram and Omarchy's terminal styling.
  { ws = "3", class = "org.omarchy.tuigram", tui = "tuigram" },
  { ws = "4", class = "chromium", launch = "chromium" },
  { ws = "5", class = "org.omarchy.rptui", tui = "rptui" },

  -- Lettered workspaces are named, not numbered: Omarchy's per-monitor
  -- workspaces give 11-20 to the external LG monitor and renumber them onto
  -- the laptop's 1-10 whenever it is unplugged. Named workspaces are left alone,
  -- though the bar doesn't list them.
  -- SUPER + P was "Pseudo window", SUPER + SHIFT + P was "Google Photos".
  { ws = "name:Passwords", class = "Bitwarden", launch = "bitwarden-desktop", key = "P", move_key = "SUPER + SHIFT + P", name = "Passwords" },
  { ws = "name:Email", class = "chrome-app.hey.com__-Default", webapp = "https://app.hey.com", key = "E", name = "Email" },
  -- SUPER + C was quattro's "Universal copy", so universal copy is gone here;
  -- plain CTRL + C is unaffected.
  { ws = "name:Claude", class = "chrome-claude.ai__-Default", webapp = "https://claude.ai", key = "C", name = "Claude" },
}

local wait_for_chromium =
  'for _ in $(seq 100); do [ -S "${XDG_CONFIG_HOME:-$HOME/.config}/chromium/SingletonSocket" ] && break; sleep 0.1; done; '

for _, app in ipairs(layout) do
  if app.webapp then
    o.exec_on_start(wait_for_chromium .. o.launch_webapp(app.webapp))
  elseif app.tui then
    -- Not o.launch_on_start: omarchy-launch-tui already wraps the command in
    -- `setsid uwsm-app --` itself, so o.launch would double-wrap it.
    o.exec_on_start("omarchy-launch-tui " .. app.tui)
  elseif app.launch then
    o.launch_on_start(app.launch)
  end

  if app.class then
    o.window(app.class, { workspace = app.ws })
  end

  if app.key then
    hl.unbind("SUPER + " .. app.key)
    o.bind("SUPER + " .. app.key, app.name .. " workspace", hl.dsp.focus({ workspace = app.ws }))
  end

  if app.move_key then
    hl.unbind(app.move_key)
    o.bind(app.move_key, "Move window to " .. app.name .. " workspace", hl.dsp.window.move({ workspace = app.ws }))
  end
end
