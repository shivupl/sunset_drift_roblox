--!strict
-- The left menu's colours (the owner, 2026-12-08: "add the ability for me to
-- chose colors for even the new variants"): one main colour for each button,
-- from a palette (the attribute `TilePalette`) or its own (`TileColor_store`
-- and so on, a Color3), and what each look makes of it. The palettes and the
-- mixing are the concept page's.
local Players = game:GetService("Players")

local TilePaint = {}

local player = Players.LocalPlayer

TilePaint.IDS = { "store", "garage", "customize", "exit" }
TilePaint.PALETTE, TilePaint.INK = "TilePalette", "TileInk"
TilePaint.INKS = { "auto", "white", "dark", "gold" }
local OWN = "TileColor_"

local function hexes(...: string): { Color3 }
	local list: { Color3 } = {}
	for _, hex in { ... } do
		table.insert(list, Color3.fromHex(hex))
	end
	return list
end

-- In the order of IDS; one colour: all four.
TilePaint.PALETTES = {
	{ id = "sunset", colors = hexes("#ffb02e", "#ff6f3c", "#ee4f8d", "#8f68f8") },
	{ id = "dusk", colors = hexes("#ff8a35", "#ec4f7c", "#b03fb0", "#5a4fd6") },
	{ id = "desert", colors = hexes("#e6a544", "#cf7440", "#a9533a", "#75503f") },
	{ id = "night", colors = hexes("#3e8df5", "#4c62e8", "#6a48d8", "#8a3fc4") },
	{ id = "teal", colors = hexes("#12b5a6", "#1b93b8", "#2f70c4", "#5553c0") },
	{ id = "candy", colors = hexes("#ffc21f", "#22b8f0", "#39c463", "#f2463f") },
	{ id = "orange", colors = hexes("#ff7a3d") },
	{ id = "gold", colors = hexes("#d99a34") },
	{ id = "sand", colors = hexes("#ecd3a4") },
	{ id = "blue", colors = hexes("#2560d8") },
	{ id = "green", colors = hexes("#17935a") },
	{ id = "dark", colors = hexes("#453b50") },
	{ id = "white", colors = hexes("#f4ece2") },
}

-- The picker's: eight hues light, full and deep, then the quiet ones.
TilePaint.SWATCHES = hexes(
	"#ff8f85", "#ffb27a", "#ffd873", "#8fdc8a", "#7fdcd2", "#8cbcff", "#bda6ff", "#ff9fcb",
	"#ee4437", "#ff7a3d", "#ffb02e", "#39b85a", "#12b5a6", "#2f7df0", "#8f68f8", "#ee4f8d",
	"#a32430", "#b84a1c", "#b8791a", "#17734a", "#0f6f78", "#2148a8", "#5a34b0", "#98285f",
	"#ffffff", "#f4ece2", "#ecd3a4", "#a9764a", "#75503f", "#8a8494", "#453b50", "#211a2b"
)

-- Sunset's own, tuned by eye: the top, the main and the lip of "raised"; the
-- two colours and the lip of "fade".
local TUNED: { [string]: { raised: { Color3 }, fade: { Color3 } } } = {
	store = { raised = hexes("#ffe08a", "#ffb02e", "#b8650a"), fade = hexes("#ffcf4d", "#ff8b2c", "#b04c0c") },
	garage = { raised = hexes("#ffb48a", "#ff6f3c", "#a82f16"), fade = hexes("#ff9a3d", "#ef4468", "#98203f") },
	customize = { raised = hexes("#ffa3c8", "#ee4f8d", "#8d1e57"), fade = hexes("#f8609a", "#a545d6", "#62208c") },
	exit = { raised = hexes("#cdb8ff", "#8f68f8", "#46299e"), fade = hexes("#a866f7", "#4b70f8", "#2437a4") },
}
local RED = Color3.fromHex("#ee4437")
local WHITE, DARK = Color3.new(1, 1, 1), Color3.fromHex("#2a1832")
local DEEP = Color3.fromHex("#1c0620")

-- `c` with its hue turned by `degrees`, as light as it was (HSL).
local function turn(c: Color3, degrees: number): Color3
	local h, s, v = c:ToHSV()
	local l = v * (1 - s / 2)
	local sl = if l <= 0 or l >= 1 then 0 else (v - l) / math.min(l, 1 - l)
	local v2 = l + sl * math.min(l, 1 - l)
	return Color3.fromHSV((h + degrees / 360) % 1, if v2 <= 0 then 0 else 2 * (1 - l / v2), v2)
end

local function light(c: Color3): number
	local function linear(v: number): number
		return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * linear(c.R) + 0.7152 * linear(c.G) + 0.0722 * linear(c.B)
end

function TilePaint.palette(): number
	local id = player:GetAttribute(TilePaint.PALETTE)
	for i, p in TilePaint.PALETTES do
		if p.id == id then
			return i
		end
	end
	return 1
end

-- A button's own colour, or nil while it has its palette's.
function TilePaint.own(id: string): Color3?
	local c = player:GetAttribute(OWN .. id)
	return if typeof(c) == "Color3" then c else nil
end

function TilePaint.setOwn(id: string, c: Color3?)
	player:SetAttribute(OWN .. id, c)
end

function TilePaint.main(id: string): Color3
	local colors = TilePaint.PALETTES[TilePaint.palette()].colors
	return TilePaint.own(id) or colors[table.find(TilePaint.IDS, id) or 1] or colors[1]
end

-- Whether any colour is not the menu's first (the flat looks keep their own
-- tuned ones till then).
function TilePaint.changed(): boolean
	for _, id in TilePaint.IDS do
		if TilePaint.own(id) then
			return true
		end
	end
	return TilePaint.palette() ~= 1
end

-- A raised button's: from, to, lip, and the main colour they come from.
-- `look`: "raised" or "fade".
function TilePaint.raised(id: string, look: string, red: boolean): (Color3, Color3, Color3, Color3)
	local c = if red then RED else TilePaint.main(id)
	local tuned = TUNED[id]
	if tuned and c == tuned.raised[2] then
		local t = if look == "fade" then tuned.fade else tuned.raised
		return t[1], t[2], t[3], c
	end
	if look == "fade" then
		local to = turn(c, -26)
		return turn(c, 10):Lerp(WHITE, 0.14), to, to:Lerp(DEEP, 0.46), c
	end
	return c:Lerp(WHITE, 0.5), c, c:Lerp(DEEP, 0.46), c
end

-- The icon and the word: nil with "auto" for a flat look, which has its own.
function TilePaint.ink(on: Color3?): Color3?
	local id = player:GetAttribute(TilePaint.INK)
	if id == "white" then
		return WHITE
	elseif id == "dark" then
		return DARK
	elseif id == "gold" then
		return Color3.fromHex("#ffe0a0")
	end
	return if on then (if light(on) > 0.6 then DARK else WHITE) else nil
end

-- Every attribute that changes a colour.
function TilePaint.attributes(): { string }
	local list = { TilePaint.PALETTE, TilePaint.INK }
	for _, id in TilePaint.IDS do
		table.insert(list, OWN .. id)
	end
	return list
end

return TilePaint
