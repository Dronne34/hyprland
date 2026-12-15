require("float")
require("binds")

-- 1. MONITOR (Rezoluție nativă 1920x1080 la scară 100%)
hl.monitor({
	output = "eDP-1",
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1,
})

-- 2. PORNIRE AUTOMATĂ
hl.on("hyprland.start", function()
	hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
	hl.exec_cmd("dunst")
end, { once = true })

-- 3. VARIABILE DE MEDIU
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("GDK_BACKEND", "wayland,x11")

-- 4. CONFIGURARE GENERALĂ, INPUT & ASPECT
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
		gaps_in = 5,
		gaps_out = 5,
		border_size = 1,
		layout = "master",
		["col.inactive_border"] = "rgba(3,152,158, 0.8)",
		["col.active_border"] = "rgba(254,246,91, 0.8)", -- Mov (inactiv)
	},
	decoration = {
		rounding = 6,
		active_opacity = 0.90,
		inactive_opacity = 0.80,
		blur = {
			enabled = false,
			size = 6,
			passes = 3,
		},
	},
	master = {
		new_status = "master",
		mfact = 0.58,
	},
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
	},
})
-- Animații ultra-rapide (100ms)
hl.curve("snappy", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.animation({ leaf = "global", enabled = false, speed = 1, bezier = "snappy" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, bezier = "snappy", style = "slide" })

-- 5. SCURTĂTURI TASTATURĂ (Stil DWM)
local mainMod = "ALT"

-- 6. REGULI PENTRU SPAȚIILE DE LUCRU
hl.window_rule({
	name = "thunar-ws1",
	match = { class = "^(thunar|Thunar)$" },
	workspace = "1",
})

hl.window_rule({
	name = "mousepad-ws1",
	match = { class = "^(mousepad|org\\.xfce\\.mousepad)$" },
	workspace = "1",
})

hl.window_rule({
	name = "brave-ws3",
	match = { class = "^(brave-browser)$" },
	workspace = "3",
})

hl.window_rule({
	name = "kitty-ws4",
	match = { class = "^(Alacritty)$" },
	workspace = "4",
})

hl.window_rule({
	name = "telegram-ws5",
	match = { class = "^(org\\.telegram\\.desktop)$" },
	workspace = "5",
})

-- Mută automat focusul pe următorul spațiu ocupat când spațiul curent rămâne gol
-- Mută automat focusul pe următorul spațiu ocupat când spațiul curent rămâne gol
hl.on("window.destroy", function()
	local ws = hl.get_active_workspace()
	if not ws then
		return
	end

	-- Numără ferestrele rămase pe spațiul curent
	local remaining = hl.get_windows({ workspace = ws })
	if #remaining == 0 then
		local all = hl.get_workspaces()
		table.sort(all, function(a, b)
			return a.id < b.id
		end)
		for _, w in ipairs(all) do
			if w.id > 0 and #hl.get_windows({ workspace = w }) > 0 then
				hl.dispatch(hl.dsp.focus({ workspace = w.id }))
				break
			end
		end
	end
end)

-- Activează blur-ul și colțurile rotunjite pe meniul Wofi
hl.layer_rule({
	name = "wofi-blur",
	match = { namespace = "^(wofi)$" },
	blur = false,
	ignore_alpha = 0.2,
})
