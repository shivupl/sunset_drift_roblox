--!strict
-- How big the menu's CARS and PLATES are on a PC (SHOWROOM's frame), picked
-- in Settings' MENU SIZE row. The owner, 2026-11-09, of SHOWROOM on a PC:
-- "while i do like this layout, its taking up too much space, make it a
-- bit smaller or make some other variations (side etc)". The same two
-- panels in each; a phone has its own frame and ignores this.
--
--   COMPACT  the panels as they were, drawn at `shrink` of the size and
--            no taller than `maxH` drawing pixels, centred: the world
--            shows round them (about 79% of the width and 76% of the
--            height of the screen, from 96% and 92%).
--   SIDE     narrower panels docked at the screen's left edge, full
--            height: cards two across, the plates three; the world to the
--            right shows with less blur and dim (`backdrop`).
--   FULL     the frame before (ui-polish's first PC pass): 1232 wide, the
--            whole height.
--
-- The choice is the LocalPlayer attribute MenuLook (it lasts the session).
--
-- A tester's size (the owner, the same day: "can you make like a +/- thing
-- to change the menu size so i can tell you what works best"): the SIZE
-- - and + under a PC's menu set the attribute MenuSize, a fraction of
-- FULL's drawing size that overrides the look's `shrink`, and cap the
-- panels at FULL's height (`FULL_H`) times it, so the whole frame scales
-- in either look. Temporary: it goes once the owner names a size.
local Players = game:GetService("Players")

export type Look = {
	id: string,
	name: string,
	-- Drawing pixels at the 1280x664 reference (Parts.REF_PC), before
	-- `shrink`: the two panels' width together, the subject panel's.
	width: number,
	left: number,
	-- The panels' height at most (nil: down to the key legend's strip).
	maxH: number?,
	-- How much smaller everything is drawn (1: as the layouts are).
	shrink: number,
	-- "center" in the room, or docked at the "left" edge.
	align: string,
	-- Cards and plate blocks across, a card's height, the search's width.
	cards: number,
	cardH: number,
	blocks: number,
	searchW: number,
	-- The world behind's blur and dim, a fraction of the page's.
	backdrop: number,
}

local MenuLooks = {}

MenuLooks.ATTRIBUTE = "MenuLook"

local list: { Look } = {
	-- 0.82 and 612: FULL's panels (612 tall at 1280x664) drawn 18% smaller.
	{ id = "compact", name = "COMPACT", width = 1232, left = 380, maxH = 612, shrink = 0.82, align = "center", cards = 3, cardH = 138, blocks = 5, searchW = 180, backdrop = 1 },
	-- 810 wide (63% of the reference): a 320 subject panel (its weight and
	-- length need about 134 px a cell) and a 480 list (448 inside: the
	-- drive filters and a 130 search side by side; 160 ran past the
	-- panel's edge in Play).
	{ id = "side", name = "SIDE", width = 810, left = 320, maxH = nil, shrink = 1, align = "left", cards = 2, cardH = 132, blocks = 3, searchW = 130, backdrop = 0.35 },
	{ id = "full", name = "FULL", width = 1232, left = 380, maxH = nil, shrink = 1, align = "center", cards = 3, cardH = 138, blocks = 5, searchW = 180, backdrop = 1 },
}
MenuLooks.list = list

MenuLooks.SIZE_ATTRIBUTE = "MenuSize"
-- The tester's steps: 5% a press, from 55% to 100% of FULL.
MenuLooks.SIZE = { min = 0.55, max = 1, step = 0.05 }
-- FULL's panels' height at the 1280x664 reference, drawing px: what a
-- tester's size caps the height at, times the size.
MenuLooks.FULL_H = 612

-- The tester's size, if one is set.
function MenuLooks.size(): number?
	local v = Players.LocalPlayer:GetAttribute(MenuLooks.SIZE_ATTRIBUTE)
	if type(v) ~= "number" then
		return nil
	end
	return math.clamp(v, MenuLooks.SIZE.min, MenuLooks.SIZE.max)
end

-- How a look is drawn: its shrink and its height cap in drawing px (nil:
-- the room's), the tester's size over the look's own.
function MenuLooks.frame(look: Look): (number, number?)
	local s = MenuLooks.size()
	if s then
		return s, look.maxH or MenuLooks.FULL_H
	end
	return look.shrink, look.maxH
end

-- One step bigger (+1) or smaller (-1), from what is drawn now.
function MenuLooks.nudge(dir: number)
	local now = MenuLooks.frame(MenuLooks.current())
	local st = MenuLooks.SIZE.step
	-- Snapped to the steps, so 0.82 goes to 0.85 or 0.80.
	local snapped = if dir > 0 then math.floor(now / st + 1e-6) * st + st else math.ceil(now / st - 1e-6) * st - st
	Players.LocalPlayer:SetAttribute(MenuLooks.SIZE_ATTRIBUTE, math.clamp(snapped, MenuLooks.SIZE.min, MenuLooks.SIZE.max))
end

function MenuLooks.current(): Look
	local id = Players.LocalPlayer:GetAttribute(MenuLooks.ATTRIBUTE)
	for _, l in list do
		if l.id == id then
			return l
		end
	end
	return list[1]
end

function MenuLooks.set(id: string)
	Players.LocalPlayer:SetAttribute(MenuLooks.ATTRIBUTE, id)
end

return MenuLooks
