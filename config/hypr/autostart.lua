hl.on("hyprland.start", function()
	hl.exec_cmd("xrdb -merge ~/.Xresources")
	hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
	--hl.exec_cmd("dunst")
	hl.exec_cmd("swaync")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("swaybg -i ~/.config/screen/Desktop-60.jpg -m fill")
	hl.exec_cmd("waybar")
	hl.exec_cmd(
		"bash -c 'while mpc --host=localhost --port=6500 idleloop player; do "
			.. os.getenv("HOME")
			.. "/.local/bin/hypr-music.sh; done'"
	)
end, { once = true })
