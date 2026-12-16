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

-- Dialoguri și ferestre de progres Thunar
hl.window_rule({
	name = "thunar-dialogs",
	match = {
		class = "^(thunar)$",
		title = "^(File Operation Progress|Confirm to replace files|Confirm Replace|Rename.*|.*Properties)$",
	},
	float = true,
	center = true,
})

-- Dimensiune fixă pentru bara de progres la copiere/mutare
hl.window_rule({
	name = "thunar-progress-size",
	match = {
		class = "^(thunar)$",
		title = "^(File Operation Progress)$",
	},
	size = "500 180",
})

-- Dialoguri standard de sistem (Open File, Save As, etc.) în orice aplicație
hl.window_rule({
	name = "system-file-dialogs",
	match = {
		title = "^(Open File|Select a File|Choose wallpaper|Open Folder|Save As|Save File|File Upload)(.*)$",
	},
	float = true,
	center = true,
	size = "900 600",
})
