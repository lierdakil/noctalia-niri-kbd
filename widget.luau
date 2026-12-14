--!nonstrict
-- Niri keyboard layout indicator (display only).
--
-- noctalia.compositor.subscribe() connects straight to niri's IPC socket
-- ($NIRI_SOCKET) and requests the event stream — the `niri` CLI is not
-- needed. niri sends a snapshot of the current state on connect:
--
--   KeyboardLayoutsChanged  { keyboard_layouts = { names = {...}, current_idx = N } }
--   KeyboardLayoutSwitched  { idx = N }
--
-- …and one KeyboardLayoutSwitched per layout switch. If the connection
-- drops, the subscription reports "reset", reconnects on its own, and niri
-- re-sends the snapshot.

local names = nil      -- configured layout names, or nil until the first snapshot
local currentIdx = nil -- active layout index (0-based), or nil if unknown
local available = false

local function currentLayoutName()
	if names == nil or currentIdx == nil then
		return nil
	end
	if currentIdx < 0 or currentIdx >= #names then
		return nil
	end
	-- Names arrive as a JSON array; Luau tables are 1-based.
	return names[currentIdx + 1]
end

local function render()
	if not available then
		return
	end
	barWidget.setGlyph(noctalia.getConfig("glyph"))

	local name = currentLayoutName()
	if name == nil then
		-- No snapshot yet (or the stream reset): glyph only.
		barWidget.setText("")
		barWidget.setTooltip(noctalia.tr("tooltip.waiting"))
		return
	end

	-- Whole-string replacement; unmapped names are shown as-is.
	local map = noctalia.getConfig("names") or {}
	barWidget.setText(map[name] or name)
	barWidget.setTooltip(name)
end

local function onEvent(event, data)
	if event == "KeyboardLayoutsChanged" then
		local layouts = data and data.keyboard_layouts
		if layouts ~= nil and type(layouts.names) == "table" then
			names = layouts.names
			currentIdx = layouts.current_idx
			render()
		end
	elseif event == "KeyboardLayoutSwitched" then
		if data ~= nil and data.idx ~= nil then
			currentIdx = data.idx
			render()
		end
	elseif event == "reset" then
		-- Connection dropped. Discard state; a fresh snapshot arrives after
		-- the automatic reconnect.
		names = nil
		currentIdx = nil
		render()
	end
	-- "error": nothing useful to do, keep showing the last known state.
end

if noctalia.compositor.name() == "niri"
	and noctalia.compositor.subscribe(nil, onEvent) ~= nil then
	available = true
	render()
else
	barWidget.setText("")
	barWidget.setTooltip(noctalia.tr("tooltip.no_niri"))
end

function update()
	render()
end

function onConfigChanged()
	render()
end