local mainMod = "ALT"
local default_gaps = 6
local state_file = "/tmp/hypr_pertag_state.lua"

-- Încarcă starea salvată anterior (ca să nu se piardă la reload / salvare în nvim)
local pertag_gaps = {}
local pertag_layouts = {}
local f = loadfile(state_file)
if f then
	local ok, loaded = pcall(f)
	if ok and type(loaded) == "table" then
		pertag_gaps = loaded
	end
end

local function save_state()
	local file = io.open(state_file, "w")
	if not file then
		return
	end
	file:write("return {\n")
	for ws_id, st in pairs(pertag_gaps) do
		file:write(
			string.format(
				"\t[%d] = { val = %d, enabled = %s },\n",
				tonumber(ws_id) or 0,
				tonumber(st.val) or 0,
				tostring(st.enabled)
			)
		)
	end
	file:write("}\n")
	file:close()
end

local function get_ws_state(ws_id)
	if not pertag_gaps[ws_id] then
		pertag_gaps[ws_id] = { val = default_gaps, enabled = true }
	end
	return pertag_gaps[ws_id]
end

local function apply_ws_gaps(ws_id)
	local state = get_ws_state(ws_id)
	local val = state.enabled and state.val or 0

	hl.workspace_rule({
		workspace = tostring(ws_id),
		gaps_out = val,
		gaps_in = val,
	})
	save_state()
end

-- Re-aplică imediat gaps-urile salvate pentru toate workspace-urile după un reload
for ws_id, _ in pairs(pertag_gaps) do
	apply_ws_gaps(ws_id)
end

-- Resetează automat gaps-urile la default când un workspace modificat rămâne gol
hl.on("window.destroy", function()
	local all_windows = hl.get_windows()
	local occupied = {}
	for _, win in ipairs(all_windows) do
		if win.workspace and win.workspace.id then
			occupied[win.workspace.id] = true
		end
	end

	local changed = false
	for ws_id, _ in pairs(pertag_gaps) do
		if not occupied[ws_id] then
			pertag_gaps[ws_id] = nil
			hl.workspace_rule({
				workspace = tostring(ws_id),
				gaps_out = default_gaps,
				gaps_in = default_gaps,
			})
			changed = true
		end
	end

	local layout_reset = false
	for ws_id, _ in pairs(pertag_layouts) do
		if not occupied[ws_id] then
			pertag_layouts[ws_id] = nil
			hl.workspace_rule({
				workspace = tostring(ws_id),
				layout = "master",
			})
			layout_reset = true
		end
	end

	if changed then
		save_state()
	end
	if layout_reset then
		hl.dispatch(hl.dsp.exec_cmd("pkill -RTMIN+9 waybar"))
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

-- ALT + SHIFT + minus: resetează gaps la valoarea implicită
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

-- ALT + SHIFT + equal: toggle gaps (0 <-> valoarea salvată)
hl.bind(mainMod .. " + SHIFT + equal", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local state = get_ws_state(ws.id)
	state.enabled = not state.enabled
	apply_ws_gaps(ws.id)
end)

-- ALT + M: comută între Master -> Dwindle (Fibonacci) -> Monocle pe workspace-ul curent
hl.bind(mainMod .. " + M", function()
	local ws = hl.get_active_workspace()
	if not ws or ws.id <= 0 then
		return
	end
	local next_layout
	if ws.tiled_layout == "master" then
		next_layout = "dwindle"
	elseif ws.tiled_layout == "dwindle" then
		next_layout = "monocle"
	else
		next_layout = "master"
	end
	pertag_layouts[ws.id] = (next_layout ~= "master") and next_layout or nil
	hl.workspace_rule({
		workspace = tostring(ws.id),
		layout = next_layout,
	})
	hl.dispatch(hl.dsp.exec_cmd("pkill -RTMIN+9 waybar"))
end)
