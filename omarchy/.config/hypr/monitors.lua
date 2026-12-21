-- Personal monitor settings on top of Omarchy's. A scale, mode or position
-- chosen in the monitor panel on the bar still wins over this file for that
-- monitor (saved in ~/.local/state/omarchy/monitors/settings).
-- https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List monitors and their modes with: hyprctl monitors all

-- Internal panel. The mode is pinned because "preferred" selects 60Hz on this
-- display. Scale 2.5 gives 1152x768 logical pixels.
hl.monitor({
  output = "eDP-1",
  mode = "2880x1920@120",
  position = "auto",
  scale = 2.5,
})

-- Dell U2725QE (27" 4K). Scale 2 gives 1920x1080 logical pixels: the monitor
-- sits further away than the laptop panel, so it needs ~1.33x the laptop's
-- physical size per logical pixel. Integer scale also keeps XWayland apps sharp.
-- Pinned to 120Hz because "preferred" selects 60Hz.
hl.monitor({
  output = "desc:Dell Inc. DELL U2725QE 9JP0C34",
  mode = "3840x2160@120",
  position = "auto",
  scale = 2,
})

-- Other external displays fall back to Hyprland's auto-detection.
