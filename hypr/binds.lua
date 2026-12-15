-- ~/.config/hypr/binds.lua
local mainMod = "ALT"

-- Aplicații și control sistem
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("alacritty"))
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
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.layout("swapwithmaster"))
hl.bind(mainMod .. " + I", hl.dsp.layout("addmaster"))
hl.bind(mainMod .. " + O", hl.dsp.layout("removemaster"))

-- Schimbare spațiu de lucru (ALT + 1..6)
hl.bind("ALT + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind("ALT + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind("ALT + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind("ALT + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind("ALT + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind("ALT + 6", hl.dsp.focus({ workspace = 6 }))

-- Mutare fereastră pe spațiul de lucru (ALT + SHIFT + 1..6)
hl.bind("ALT + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind("ALT + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind("ALT + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind("ALT + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind("ALT + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
hl.bind("ALT + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))

-- Blocare ecran
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))

-- Alacritty în modul float pe ALT + Y
hl.bind("ALT + Y", hl.dsp.exec_cmd("alacritty --class alacritty-float"))

hl.bind(
	"ALT + W",
	hl.dsp.exec_cmd("sh -c 'pkill swaybg; swaybg -i \"$(find ~/.config/screen -type f | shuf -n 1)\" -m fill'")
)

-- Power Menu Wofi pe CTRL + ALT + Q
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/wofi/powermenu.sh"))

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
-- (Opțional) Captură a întregului ecran pe tasta Print, salvată în ~/Pictures
hl.bind(
	"Print",
	hl.dsp.exec_cmd("sh -c 'mkdir -p ~/Pictures && grim ~/Pictures/screenshot_$(date +%Y%m%d_%H%M%S).png'")
)

-- Deschide Ranger în Alacritty
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("alacritty -e ranger"))

-- Deschide managerul de fișiere Thunar
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("thunar"))
