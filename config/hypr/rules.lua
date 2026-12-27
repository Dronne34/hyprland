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
	match = { class = "^(sublime_text|Sublime_text|meld|Meld|org\\.gnome\\.Meld|yazi)$" },
	workspace = "2",
})

-- Tag 3: Browsere
hl.window_rule({
	name = "browsers-ws3",
	match = { class = "^(brave-browser|Brave-browser|firefox|chromium|vivaldi-stable)$" },
	workspace = "3",
})

-- Tag 4: Terminale & Media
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
	match = { class = "^(mpv)$" },
	workspace = "4",
})

-- Suprascrie St-ws4 doar când st este pornit cu -n yazi -> Workspace 2
hl.window_rule({
	name = "yazi-st-ws2",
	match = { initial_title = "^(yazi)$" },
	workspace = "2",
})

-- Tag 5: Muzică & Vizualizatoare (suprascrie terminalele de pe WS 4)
hl.window_rule({
	name = "audio-class-ws5",
	match = { class = "^(ncmpcpp|cava|ffplay)$" },
	workspace = "5",
})
hl.window_rule({
	name = "audio-st-ws5",
	match = { initial_title = "^(ncmpcpp|cava|ffplay)$" },
	workspace = "5",
})

-- Mută automat focusul pe următorul spațiu ocupat când spațiul curent rămâne gol
hl.on("window.destroy", function()
	local ws = hl.get_active_workspace()
	if not ws then
		return
	end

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
