-- ~/.config/hypr/binds.lua
local mainMod = "ALT"

-- Aplicații și control sistem
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("alacritty -e nvim"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("killall waybar || waybar"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exit())
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + Space", hl.dsp.window.float({ action = "toggle" }))

-- Navigare și control Master-Stack (Stil DWM)
hl.bind(mainMod .. " + J", hl.dsp.layout("cyclenext"))
hl.bind(mainMod .. " + K", hl.dsp.layout("cycleprev"))
hl.bind(mainMod .. " + H", hl.dsp.layout("mfact -0.05"))
hl.bind(mainMod .. " + L", hl.dsp.layout("mfact +0.05"))
hl.bind(mainMod .. " + Return", hl.dsp.layout("swapwithmaster"))
hl.bind(mainMod .. " + I", hl.dsp.layout("addmaster"))
hl.bind(mainMod .. " + O", hl.dsp.layout("removemaster"))
hl.bind("SHIFT + Alt + H", hl.dsp.layout("swapwithmaster"))
hl.bind("SHIFT + Alt + L", hl.dsp.layout("swapwithmaster")) -- Schimbare spațiu de lucru (ALT + 1..6) hl.bind("ALT + 1", hl.dsp.focus({ workspace = 1 })) hl.bind("ALT + 2", hl.dsp.focus({ workspace = 2 })) hl.bind("ALT + 3", hl.dsp.focus({ workspace = 3 })) hl.bind("ALT + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind("ALT + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind("ALT + 6", hl.dsp.focus({ workspace = 6 }))

-- Mutare fereastră pe spațiul de lucru (ALT + SHIFT + 1..6)
hl.bind("ALT + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind("ALT + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind("ALT + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind("ALT + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind("ALT + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind("ALT + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
hl.bind("ALT + 1", hl.dsp.focus({ workspace = "1" }))
hl.bind("ALT + 2", hl.dsp.focus({ workspace = "2" }))
hl.bind("ALT + 3", hl.dsp.focus({ workspace = "3" }))
hl.bind("ALT + 4", hl.dsp.focus({ workspace = "4" }))
hl.bind("ALT + 5", hl.dsp.focus({ workspace = "5" }))
hl.bind("ALT + 6", hl.dsp.focus({ workspace = "6" }))

-- Blocare ecran
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))

-- Alacritty în modul float pe ALT + Y
hl.bind("ALT + Y", hl.dsp.exec_cmd("alacritty --class alacritty-float"))

-- Wallpaper aleatoriu
hl.bind(
	"ALT + W",
	hl.dsp.exec_cmd("sh -c 'pkill swaybg; swaybg -i \"$(find ~/.config/screen -type f | shuf -n 1)\" -m fill'")
)
hl.bind(
	"SUPER + SHIFT + C",
	hl.dsp.exec_cmd("sh -c 'pkill swaybg; swaybg -i \"$(find ~/.config/screen -type f | shuf -n 1)\" -m fill'")
)

-- Power Menu Wofi pe CTRL + ALT + Q
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/wofi/powermenu.sh"))

-- Control dinamic Opacitate
local current_opacity = 0.90

local function change_opacity(delta)
	current_opacity = math.max(0.10, math.min(1.00, current_opacity + delta))
	hl.dispatch(hl.dsp.window.set_prop({
		prop = "opacity",
		value = string.format("%.2f", current_opacity),
	}))
	hl.dispatch(hl.dsp.window.set_prop({
		prop = "opacity_override",
		value = "1",
	}))
end

hl.bind("SUPER + ALT + bracketleft", function()
	change_opacity(-0.05)
end, { repeating = true })

hl.bind("SUPER + ALT + bracketright", function()
	change_opacity(0.05)
end, { repeating = true })

-- ==========================================
-- PERTAG (Gaps & Layout independente pe fiecare workspace 1..6)
-- ==========================================
local default_gaps = 10
local pertag_gaps = {} -- stochează { val = 25, enabled = true } pentru fiecare workspace

local function get_ws_state(ws_id)
	if not pertag_gaps[ws_id] then
		pertag_gaps[ws_id] = { val = default_gaps, enabled = true }
	end
	return pertag_gaps[ws_id]
end

local function apply_ws_gaps(ws_id)
	local state = get_ws_state(ws_id)
	local out_val = state.enabled and state.val or 0
	local in_val = state.enabled and math.floor(state.val / 2) or 0

	hl.workspace_rule({
		workspace = tostring(ws_id),
		gaps_out = out_val,
		gaps_in = in_val,
	})
end

-- Înlocuiește "workspace.changed" cu "workspace.active"
hl.on("workspace.active", function()
	local ws = hl.get_active_workspace()
	if ws and ws.id > 0 then
		apply_ws_gaps(ws.id)
	end
end)

-- ALT + minus: scade gaps doar pe workspace-ul curent
hl.bind(mainMod .. " + minus", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local state = get_ws_state(ws.id)
	state.enabled = true
	state.val = math.max(0, state.val - 5)
	apply_ws_gaps(ws.id)
end, { repeating = true })

-- ALT + equal: crește gaps doar pe workspace-ul curent
hl.bind(mainMod .. " + equal", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local state = get_ws_state(ws.id)
	state.enabled = true
	state.val = state.val + 5
	apply_ws_gaps(ws.id)
end, { repeating = true })

-- ALT + SHIFT + minus: resetează gaps la 25px doar pe workspace-ul curent
hl.bind(mainMod .. " + SHIFT + minus", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local state = get_ws_state(ws.id)
	state.enabled = true
	state.val = default_gaps
	apply_ws_gaps(ws.id)
end)

-- ALT + SHIFT + equal: toggle gaps (0 <-> valoarea salvată) doar pe workspace-ul curent
hl.bind(mainMod .. " + SHIFT + equal", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local state = get_ws_state(ws.id)
	state.enabled = not state.enabled
	apply_ws_gaps(ws.id)
end)

-- Bonus din dwm: ALT + M comută între Master (tile) și Monocle doar pe workspace-ul curent
hl.bind(mainMod .. " + M", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local next_layout = (ws.tiled_layout == "monocle") and "master" or "monocle"
	hl.workspace_rule({
		workspace = tostring(ws.id),
		layout = next_layout,
	})
end)

-- Trece ciclic prin toate spațiile de lucru ocupate
hl.bind("ALT + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- Taste multimedia & luminozitate Dell Latitude 3500
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"), { locked = true, repeating = true })

-- Mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Capturi de ecran (grim + slurp)
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy'"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c 'grim -g \"$(slurp)\" - | wl-copy'"))
hl.bind(
	"Print",
	hl.dsp.exec_cmd("sh -c 'mkdir -p ~/Pictures && grim ~/Pictures/screenshot_$(date +%Y%m%d_%H%M%S).png'")
)

-- File managers, Browser & Utilitare
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("alacritty -e ranger"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + CTRL + F", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + CTRL + Y", hl.dsp.exec_cmd("st -n yazi -e yazi"))
hl.bind("CTRL + ALT + P", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind("CTRL + ALT + M", hl.dsp.exec_cmd("sh -c 'mpv \"$(wl-paste)\"'"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("alacritty --class x_mem -e htop"))
hl.bind("CTRL + ALT + S", hl.dsp.exec_cmd("st"))
