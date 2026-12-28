hl.config({
	input = {
		kb_layout = "us",
		follow_mouse = 1,
		sensitivity = 0,
		touchpad = {
			natural_scroll = false,
			tap_to_click = true,
		},
	},
	general = {
		gaps_in = 10,
		gaps_out = 10,
		border_size = 1,
		layout = "master",
		["col.active_border"] = "#FFA900",
		["col.inactive_border"] = "#00D6FF",
	},
	decoration = {
		rounding = 8,
		active_opacity = 0.95,
		inactive_opacity = 0.90,
		blur = {
			enabled = false,
		},
		shadow = {
			enabled = false,
		},
	},
	animations = {
		enabled = false,
	},
	master = {
		new_status = "master",
		mfact = 0.60,
	},
	dwindle = {
		preserve_split = true,
		smart_split = false,
		force_split = 2,
	},
	misc = {
		force_default_wallpaper = 0,
		focus_on_activate = true,
		disable_hyprland_logo = true,
	},
})

-- Animații
hl.curve("snappy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.animation({ leaf = "global", enabled = false, speed = 1, bezier = "snappy" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, bezier = "snappy", style = "slide" })

-- Layer rules (Wofi & Dunst)
hl.layer_rule({
	name = "wofi-blur",
	match = { namespace = "^(wofi)$" },
	blur = false,
	ignore_alpha = 0.2,
})

hl.layer_rule({
	name = "dunst-blur",
	match = { namespace = "^(notifications)$" },
	blur = false,
	ignore_alpha = 0.2,
})
