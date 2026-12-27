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
hl.bind("SHIFT + Alt + L", hl.dsp.layout("swapwithmaster"))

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
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/wofi/powermenu.sh"))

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
