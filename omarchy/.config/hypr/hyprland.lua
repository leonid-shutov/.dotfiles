-- Hyprland entry point: Omarchy's defaults first, then the personal files,
-- which override them. Omarchy's templates for these files, with every option
-- it offers commented out, are in $OMARCHY_PATH/config/hypr/.
-- https://wiki.hypr.land/Configuring/Start/

dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

require("default.hypr.omarchy")

require("hypr.monitors")
require("hypr.input")
require("hypr.layout")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

require("default.hypr.toggles")
