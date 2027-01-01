-- 1. MONITOR
hl.monitor({
	output = "",
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1,
})

-- 2. VARIABILE DE MEDIU
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("MPD_HOST", "127.0.0.1")
hl.env("MPD_PORT", "6500")
hl.env("GDK_BACKEND", "wayland,x11")

-- 3. MODULE
require("autostart")
require("appearance")
require("rules")
require("float")
require("pertag")
require("binds")

--4. TOUCHPAD
hl.config({
	input = {
		touchpad = {
			disable_while_typing = true,
		},
	},
})
