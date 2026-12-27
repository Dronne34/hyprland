require("float")
require("binds")

-- 1. MONITOR (Rezoluție nativă 1920x1080 la scară 100%)
hl.monitor({
	output = "",
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1,
})

-- 2. PORNIRE AUTOMATĂ
hl.on("hyprland.start", function()
	hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
	hl.exec_cmd("dunst")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("waybar")
	hl.exec_cmd("swaybg -i .config/screen/Desktop-60.jpg -m fill")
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
		gaps_in = 10, -- 12 + 12 = ~24-25px între ferestre, ca în dwm
		gaps_out = 10, -- 25px față de marginile ecranului
		border_size = 1,
		layout = "master",
		["col.active_border"] = "#FFA900", -- #cc3399 (col_cyan2 din dwm)
		["col.inactive_border"] = "#00D6FF", -- #99cc00 (col_cyan1 din dwm)
	},
	decoration = {
		rounding = 15, -- colțuri drepte, stil clasic dwm
		active_opacity = 0.95, -- opacitate 100% implicită
		inactive_opacity = 0.90,
		blur = {
			enabled = false, -- oprește efectul de blur (consumă mult GPU pe Intel)
		},
		shadow = {
			enabled = false, -- oprește umbrele ferestrelor
		},
	},
	animations = {
		enabled = false,
	},
	master = {
		new_status = "master",
		mfact = 0.58,
	},
	misc = {
		force_default_wallpaper = 0,
		focus_on_activate = true,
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
-- Tag 1: Thunar, Pcmanfm, Mousepad
hl.window_rule({
	name = "fm-ws1",
	match = { class = "^(thunar|Thunar|pcmanfm|mousepad|org\\.xfce\\.mousepad)$" },
	workspace = "1",
})

-- Tag 2: Telegram, Sublime Text, Meld, Yazi
hl.window_rule({
	name = "telegram-ws2",
	match = { class = "^(org\\.telegram\\.desktop|TelegramDesktop)$" },
	workspace = "2",
})
hl.window_rule({
	name = "editors-ws2",
	match = { class = "^(sublime_text|Sublime_text|meld|Meld|yazi)$" },
	workspace = "2",
})

-- Tag 3: Browsere (Brave, Firefox, Chromium, Vivaldi)
hl.window_rule({
	name = "browsers-ws3",
	match = { class = "^(brave-browser|Brave-browser|firefox|chromium|vivaldi-stable)$" },
	workspace = "3",
})

-- Tag 4: Terminal principal, Media & Terminale secundare
hl.window_rule({
	name = "kitty-ws4",
	match = { class = "^(Alacritty)$" },
	workspace = "4",
})
hl.window_rule({
	name = "St-ws4",
	match = { class = "^(St|st-256color)$" },
	workspace = "4",
})
hl.window_rule({
	name = "media-ws4",
	match = { class = "^(mpv|st-256color)$" },
	workspace = "4",
})

-- Tag 5: Muzică & Vizualizatoare (ncmpcpp, cava, ffplay)
hl.window_rule({
	name = "audio-ws5",
	match = { class = "^(ncmpcpp|cava|ffplay)$" },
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
