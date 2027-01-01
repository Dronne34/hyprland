local mainMod = "ALT"

-- Aplicații și control sistem
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("alacritty --class Alacritty"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("alacritty -e nvim"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("killall waybar || waybar"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exit())
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + Space", hl.dsp.window.float({ action = "toggle" }))

-- Navigare și control Master-Stack (Stil DWM)
local function cycle_ws_window(step, do_swap)
	local ws = hl.get_active_workspace()
	local active = hl.get_active_window()
	if not ws then
		return
	end
	local list = {}
	for _, w in ipairs(hl.get_windows()) do
		if w.workspace and w.workspace.id == ws.id then
			table.insert(list, w)
		end
	end
	if #list < 2 then
		return
	end
	table.sort(list, function(a, b)
		local ax = (a.at and (a.at.x or a.at[1])) or 0
		local bx = (b.at and (b.at.x or b.at[1])) or 0
		if math.abs(ax - bx) > 10 then
			return ax < bx
		end
		local ay = (a.at and (a.at.y or a.at[2])) or 0
		local by = (b.at and (b.at.y or b.at[2])) or 0
		if math.abs(ay - by) > 10 then
			return ay < by
		end
		return tostring(a.address) < tostring(b.address)
	end)
	local idx = 1
	for i, w in ipairs(list) do
		if active and (w == active or (w.address and w.address == active.address)) then
			idx = i
			break
		end
	end
	local target = list[((idx - 1 + step) % #list) + 1]
	if target then
		if do_swap then
			hl.dispatch(hl.dsp.window.swap({ target = target }))
			hl.dispatch(hl.dsp.focus({ window = active }))
		else
			hl.dispatch(hl.dsp.focus({ window = target }))
		end
	end
end

hl.bind(mainMod .. " + J", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("cyclenext"))
	else
		cycle_ws_window(1)
	end
end)
hl.bind(mainMod .. " + K", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("cycleprev"))
	else
		cycle_ws_window(-1)
	end
end)
hl.bind(mainMod .. " + H", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact -0.05"))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
	end
end)
hl.bind(mainMod .. " + L", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("mfact +0.05"))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
	end
end)
hl.bind(mainMod .. " + Return", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("swapwithmaster"))
	elseif layout == "dwindle" then
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)
hl.bind(mainMod .. " + I", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("addmaster"))
	end
end)
hl.bind(mainMod .. " + O", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("removemaster"))
	end
end)
hl.bind("SHIFT + Alt + H", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("rollprev"))
	else
		cycle_ws_window(-1, true)
	end
end)
hl.bind("SHIFT + Alt + L", function()
	local ws = hl.get_active_workspace()
	local layout = ws and (ws.tiled_layout or ws.tiledLayout)
	if layout == "master" then
		hl.dispatch(hl.dsp.layout("rollnext"))
	else
		cycle_ws_window(1, true)
	end
end)

-- Schimbare spațiu de lucru (ALT + 1..6)
for i = 1, 6 do
	hl.bind("ALT + " .. i, hl.dsp.focus({ workspace = i }))
	hl.bind("ALT + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Trece ciclic prin toate spațiile de lucru ocupate
hl.bind("ALT + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- Blocare ecran & Power Menu
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd("~/.local/bin/hypr-power.sh"))

-- Alacritty float & Wallpaper aleatoriu
hl.bind("ALT + Y", hl.dsp.exec_cmd("alacritty --class alacritty-float"))
hl.bind("ALT + W", hl.dsp.exec_cmd("~/.local/bin/hypr-random.sh"))
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("~/.local/bin/hypr-random.sh"))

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

-- Taste multimedia & luminozitate Dell Latitude 3500
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.local/bin/hypr-volume.sh up"), { locked = true, repeating = true })
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("~/.local/bin/hypr-volume.sh down"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("~/.local/bin/hypr-volume.sh mute"), { locked = true })

--Brightness
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-light.sh up"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-light.sh down"),
	{ locked = true, repeating = true }
)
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
-- hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("alacritty -e ranger"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + CTRL + F", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + CTRL + Y", hl.dsp.exec_cmd("st -n yazi -e yazi"))
hl.bind("CTRL + ALT + P", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind("CTRL + ALT + M", hl.dsp.exec_cmd("sh -c 'mpv \"$(wl-paste)\"'"))
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("alacritty --class x_mem -e htop"))
hl.bind("CTRL + ALT + S", hl.dsp.exec_cmd("st"))

-- Muzică & Vizualizator pe Workspace 5
hl.bind("CTRL + ALT + N", hl.dsp.exec_cmd("st -n ncmpcpp -e ncmpcpp"))
hl.bind("CTRL + ALT + C", hl.dsp.exec_cmd("st -n cava -e cava"))
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd("sh -c 'st -n cava -e cava & sleep 0.2 && st -n ncmpcpp -e ncmpcpp &'"))

-- Control multimedia pentru ncmpcpp (MPD)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 toggle"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 toggle"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 prev"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 stop"), { locked = true })

-- Control ncmpcpp (MPD) pe tastele F4 / F5 / F6
hl.bind("F4", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 prev"), { locked = true })
hl.bind("F5", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 toggle"), { locked = true })
hl.bind("F6", hl.dsp.exec_cmd("mpc -h 127.0.0.1 -p 6500 next"), { locked = true })

-- Afișează toate bind-urile într-o fereastră flotantă
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("~/.local/bin/hypr-binds.sh"))
hl.bind("CTRL + ALT + E", hl.dsp.exec_cmd("~/.local/bin/hypr-emoji.sh"))
hl.bind("CTRL + ALT + U", hl.dsp.exec_cmd("~/.local/bin/hypr-palette.sh"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("systemctl suspend"))
