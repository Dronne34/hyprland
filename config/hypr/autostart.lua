hl.on("hyprland.start", function()
	hl.exec_cmd("xrdb -merge ~/.Xresources")
	hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
	--hl.exec_cmd("dunst")
	hl.exec_cmd("swaync")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("swaybg -i ~/.config/screen/Desktop-60.jpg -m fill")
	hl.exec_cmd("waybar")
	hl.exec_cmd(
		"bash -c 'while true; do mpc -h 127.0.0.1 -p 6500 idle player >/dev/null 2>&1 && "
			.. os.getenv("HOME")
			.. "/.local/bin/hypr-music.sh; sleep 1; done'"
	)
end, { once = true })
