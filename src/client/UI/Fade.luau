--!strict
-- The colours the store's raised buttons can wear (the owner, 2026-12-08:
-- "collect the other gradients we used before, there was like a pink/purple
-- one before"): the fades the left menu's buttons wore before they settled on
-- orange. The numbers are TilePaint's, its "sunset" four tuned by eye and its
-- "dusk" four mixed. The LocalPlayer attribute `StoreFade` names the one in
-- use (unset: the first); the store's COLOR button walks them while the owner
-- chooses.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Fade = {}

Fade.ATTRIBUTE = "StoreFade"

local function fade(id: string, top: string, foot: string, lip: string): { id: string, raised: Theme.Raised }
	local base = Theme.raised.primary
	return {
		id = id,
		raised = { top = Color3.fromHex(top), foot = Color3.fromHex(foot), turn = base.turn, lip = Color3.fromHex(lip), ink = base.ink },
	}
end

Fade.LIST = {
	{ id = "orange", raised = Theme.raised.primary }, -- every other menu's
	fade("pink", "#F8609A", "#A545D6", "#62208C"), -- TUNE's: the pink and purple one
	fade("gold", "#FFCF4D", "#FF8B2C", "#B04C0C"), -- STORE's
	fade("sunset", "#FF9A3D", "#EF4468", "#98203F"), -- CARS'
	fade("violet", "#A866F7", "#4B70F8", "#2437A4"), -- EXIT's
	fade("rose", "#EF6878", "#EC4FC0", "#8C2D76"),
	fade("plum", "#BB5AAB", "#7F3FB0", "#51256E"),
	fade("indigo", "#8468DC", "#4F7ED6", "#384782"),
	fade("amber", "#FFB751", "#FF3538", "#971F2D"),
}

function Fade.at(): number
	local id = Players.LocalPlayer:GetAttribute(Fade.ATTRIBUTE)
	for i, f in Fade.LIST do
		if f.id == id then
			return i
		end
	end
	return 1
end

function Fade.now(): Theme.Raised
	return Fade.LIST[Fade.at()].raised
end

-- One of the list by its id, whatever the attribute says (MY CARS'
-- DEALERSHIP is "gold", the owner's pick of 2026-12-11); the first if there
-- is none of that name.
function Fade.named(id: string): Theme.Raised
	for _, f in Fade.LIST do
		if f.id == id then
			return f.raised
		end
	end
	return Fade.LIST[1].raised
end

function Fade.next()
	Players.LocalPlayer:SetAttribute(Fade.ATTRIBUTE, Fade.LIST[Fade.at() % #Fade.LIST + 1].id)
end

-- The fade of that id, or nil if the list has none of that name (a button
-- with a colour of its own to fall back to: Settings' DRIVING).
function Fade.find(id: any): Theme.Raised?
	for _, f in Fade.LIST do
		if f.id == id then
			return f.raised
		end
	end
	return nil
end

-- The words' colour on a fade: the dark ink or white, whichever stands out
-- more against its middle (the contrast ratio of their luminances).
local function lum(c: Color3): number
	local function lin(v: number): number
		return if v <= 0.03928 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * lin(c.R) + 0.7152 * lin(c.G) + 0.0722 * lin(c.B)
end
function Fade.inkOn(t: Theme.Raised): Color3
	local mid = lum(t.top:Lerp(t.foot, 0.5))
	local white, ink = Color3.new(1, 1, 1), Theme.color.ink
	local onWhite = (1 + 0.05) / (mid + 0.05)
	local onInk = (mid + 0.05) / (lum(ink) + 0.05)
	return if onInk > onWhite then ink else white
end

function Fade.changed(f: () -> ()): RBXScriptConnection
	return Players.LocalPlayer:GetAttributeChangedSignal(Fade.ATTRIBUTE):Connect(f)
end

return Fade
