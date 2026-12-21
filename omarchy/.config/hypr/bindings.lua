-- Personal keybindings on top of Omarchy's. List them all with:
--   omarchy menu keybindings --print

-- Applications ---------------------------------------------------------------

-- Omarchy's default for SUPER + SHIFT + W is Omawrite.
o.rebind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })

o.rebind("SUPER + SHIFT + M", "Music", "omarchy-launch-or-focus-tui rptui")

-- SUPER + SPACE switches the keyboard layout, so the Omarchy menu moves here.
o.rebind("SUPER + M", "Omarchy menu", "omarchy-menu toggle")

o.rebind("SUPER + SHIFT + E", "Email addresses", [[email=$(omarchy-menu-select Email leonid.shutov@hey.com leonid.shutov.main@gmail.com -- --width 450) && sleep 0.2 && wtype "$email"]])

-- No HEY Calendar web app on SUPER + SHIFT + C.
hl.unbind("SUPER + SHIFT + C")

-- Keyboard layout ------------------------------------------------------------

-- Cycle between the us and ru layouts set in input.lua. SUPER + SPACE is Mac-style: SUPER
-- is the key next to the spacebar on both keyboards -- physically Alt on the Surface
-- (altwin swap in input.lua), physically Command on the Mac-mode Bluetooth keyboard.
o.rebind("SUPER + SPACE", "Switch keyboard layout", "hyprctl switchxkblayout all next")

-- Navigation -----------------------------------------------------------------

-- Vim-style focus movement. SUPER + L defaults to "Toggle workspace layout".
o.rebind("SUPER + H", "Focus left", hl.dsp.focus({ direction = "l" }))
o.rebind("SUPER + L", "Focus right", hl.dsp.focus({ direction = "r" }))
