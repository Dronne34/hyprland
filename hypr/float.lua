-- ~/.config/hypr/float.lua

-- Exemple uzuale de ferestre care stau mai bine în modul floating:
hl.window_rule({
	name = "float-pavucontrol",
	match = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$" },
	float = true,
	size = "900 600",
	center = true,
})

hl.window_rule({
	name = "float-nm-editor",
	match = { class = "^(nm-connection-editor)$" },
	float = true,
	center = true,
})

hl.window_rule({
	name = "float-polkit",
	match = { class = "^(polkit-mate-authentication-agent-1)$" },
	float = true,
	center = true,
})

-- Dialoguri de salvare / deschidere fișiere (File Picker)
hl.window_rule({
	name = "float-file-dialogs",
	match = { title = "^(Open File|Save File|Select a File|Choose Files).*$" },
	float = true,
	center = true,
	size = "900 600",
})

-- Exemplu: Kitty pornit cu o clasă specială (ex: kitty --class kitty-float)
hl.window_rule({
	name = "float-kitty-custom",
	match = { class = "^(kitty-float)$" },
	float = true,
	size = "900 550",
	center = true,
})

hl.window_rule({
	name = "float-alacritty",
	match = { class = "^(alacritty-float)$" },
	float = true,
	size = "1000 700",
	center = true,
})

hl.window_rule({
	name = "float-telegram-media",
	match = {
		class = "^(org\\.telegram\\.desktop)$",
		title = "^(Media viewer)$",
	},
	float = true,
	fullscreen_state = "0 0",
	suppress_event = "fullscreen maximize",
	size = "1280 800",
	center = true,
})

hl.window_rule({
	name = "lxappearance",
	match = { class = "^(lxappearance)$" },
	float = true,
	size = "1000 700",
	center = true,
})
