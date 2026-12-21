-- Personal input settings on top of Omarchy's.
-- https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    -- US + Russian. Switch layouts with SUPER + SPACE (bound in bindings.lua).
    kb_layout = "us,ru",

    -- Caps Lock acts as Ctrl. Note this replaces Omarchy's default
    -- "compose:caps,shift:both_capslock_cancel", so Caps Lock is no longer the
    -- compose key and Shift+Shift no longer toggles Caps Lock.
    --
    -- Left Alt and Win are swapped so SUPER sits next to the spacebar, matching the
    -- Mac-order Bluetooth keyboard (exempted below). Right Alt is left alone: this
    -- keyboard has no Right Win to swap it with.
    kb_options = "ctrl:nocaps,altwin:swap_lalt_lwin",
  },
})

-- The Bluetooth keyboard is in Mac mode (Apple 05AC:024F over Bluetooth, 05AC:0256 over
-- USB), so its bottom row is already Ctrl-Option-Command with SUPER next to the spacebar.
-- Skip the global altwin swap here; applying it would move SUPER back onto the outboard
-- key. Over the cable it shows up under different names, so those need the exemption too.
-- Per-device kb_options replace the global value rather than merging, so ctrl:nocaps
-- has to be repeated.
for _, name in ipairs({ "bt-keyboard", "hfd.cn-usb-device", "hfd.cn-usb-device-keyboard" }) do
  hl.device({
    name = name,
    kb_layout = "us,ru",
    kb_options = "ctrl:nocaps",
  })
end

-- Kensington Expert trackball: no pointer acceleration (1:1 movement).
-- sensitivity ranges -1.0 to 1.0; with the flat profile -1.0 stops the pointer entirely.
hl.device({
  name = "kensington-expert-wireless-tb-mouse",
  accel_profile = "flat",
  sensitivity = -0.3,
})
