--!strict
-- How the dealership's cars are found: a strip of the classes on the list's
-- edge, the style (ALL / STREET / DUNE / LUXURY) and the price's order. The owner's pick,
-- 2026-12-24, of thirteen menus on trial: "ok menu go with a more polished and
-- refined version of number 1" (RANKS; the other twelve are deleted, the last
-- commit with them dd788b9). Refined:
--   * the classes were six loose boxes; now one strip, part of the panel, with
--     one piece of the class's colour sliding between them (EdgeTabs)
--   * ALL stood twice side by side, on its tab and on the switch; the strip's
--     is only its mark now
--   * PRICE was a raised button beside a flat switch; now both are the same,
--     and three bars say which way it runs
--   * on a phone all three stand on one bar (the switch had no room and went,
--     PRICE stood off the tabs' line)
--   * a style the class has no car of is dim and does nothing, so the list is
--     never empty
-- Then, the same day: "for the tabs menu on the right - icons and everything
-- needs to look way better overall that menu needs to be way way cleaner":
--   * the marks are one drawn set, larger, each filling the same box
--     (ClassMark; they were TierMark's, 8 to 13 px across, and a letter)
--   * ALL's piece is the panel's own quiet colour: it filters nothing, and it
--     stood cream beside the switch's cream ALL
--   * the switch and PRICE have no box and no outline of their own: three
--     words and a word, on the panel
-- The styles were ALL / SEDAN / SUV until 2026-12-27, when the owner sorted the
-- cars by what each is for (GarageConfig.dealer.styles). Four words where three
-- were, so each is as wide as its own word, not a third of the row.
-- The garage's MY CARS has it too (2026-12-25: "add the same sorting as with the
-- rarity like in the dealership same"), for one's own cars (Host.mine).
-- It draws itself and hands the list its cars (Host.show); it never touches a
-- tile.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Shop = require(Shared:WaitForChild("Shop"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Sound = require(UI:WaitForChild("Sound"))
local EdgeTabs = require(script.Parent:WaitForChild("EdgeTabs"))
local Panel = require(script.Parent:WaitForChild("Panel"))
local ClassMark = require(script.Parent:WaitForChild("ClassMark"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local DealerMenu = {}

export type Car = { id: string, price: number, style: string, class: string, owned: boolean?, pack: string? }
export type Host = {
	touch: boolean,
	-- Real pixels to a reference one: words are measured in the real ones.
	scale: number,
	parent: GuiObject,
	-- A PC's row inside the panel; a phone's bar, its foot on the rail's head.
	-- Reference pixels in `parent`.
	x: number, y: number, w: number, h: number,
	-- A PC's: where the strip starts on the panel's left edge.
	edge: Vector2,
	cars: { Car },
	-- The list laid out again; the picked car stays, or the first is picked.
	-- `wide`: on a PC, a row its cars do not fill is filled with larger tiles.
	show: (cars: { Car }, wide: boolean) -> (),
	-- The garage's: one's own cars, the rarest first (Shop.rankCars), every
	-- class on the strip and the ones with no car of yours dim, left as it was
	-- apart from the dealership's; on a phone too the strip is on the edge.
	mine: boolean?,
}
-- What a PC's 1, 2, 3 ... do.
export type Menu = { keys: { () -> () } }

-- Reference pixels.
--   cellW, cellH  a class's cell on the strip, `mark` its mark, `inset` the
--                 strip's edge round the cells
--   word          a word's size
--   kind          a style's room round its word on the switch, at most, and
--                 its least width for a finger (a narrow row takes from the
--                 room round the words first)
--   order         the order's width
--   rule          a phone's gap between two of its three, a hairline in it
local PC = { cellW = 32, cellH = 32, mark = 18, inset = 3, word = 14, kind = { pad = 20, least = 0 }, order = 78 }
-- (A phone's in the garage: `reach` how far left of a cell a thumb finds it.)
local SIDE = { cellW = 32, cellH = 34, mark = 18, inset = 3, word = 13, reach = 12 }
-- MY CARS' order: its word, on a phone too (nothing there has a price).
local MINE = { order = 82, orderPhone = 70 }
-- (A phone's marks were 30 wide, its rules 9 and its order 46: the fourth
-- word's room, 7 px between two words on the owner's phone.)
local PHONE = { cellW = 27, mark = 16, inset = 3, word = 12, kind = { pad = 14, least = 26 }, order = 38, rule = 7 }
-- The order's three bars: the longest, each one's step down, thickness, gap.
local BARS = { long = 12, step = 4, thick = 2, gap = 2 }

local cream = Theme.color.text
local KINDS = { "ALL", "STREET", "DUNE", "LUXURY" }
local ROSE = ClassMark.colour("pack")

-- What it was left on, for the session.
type Kept = { rank: string, kind: string, order: string }
local KEPT: { dealer: Kept, mine: Kept } = {
	dealer = { rank = "ALL", kind = "ALL", order = "high" },
	mine = { rank = "ALL", kind = "ALL", order = "high" },
}

-- What a car is for in this game (the owner's list).
function DealerMenu.style(id: string): string
	return GarageConfig.dealer.styles[id] or "STREET"
end

local function rankOf(c: Car): string
	return if c.pack then "pack" else c.class
end

------------------------------------------------------------------
-- The marks (ClassMark).
------------------------------------------------------------------
local function classMark(id: string): EdgeTabs.Mark
	return function(box: Frame, n: number): (Color3?) -> ()
		local m, paint = ClassMark.new(box, id, n)
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Position = UDim2.fromScale(0.5, 0.5)
		return paint
	end
end

------------------------------------------------------------------
-- The pieces.
------------------------------------------------------------------
-- The panel's own material on its edge: cut there, so only the outer corners
-- are round.
local function ground(parent: GuiObject, edge: "left" | "top", x: number, y: number, w: number, h: number)
	local cut = Make.frame(parent, "Strip")
	cut.ClipsDescendants = true
	cut.Position = UDim2.fromOffset(x, y)
	cut.Size = UDim2.fromOffset(w, h)
	-- (A pixel in: its outline is drawn outside it.)
	local r = Theme.radius.md
	local face = Panel.new(cut, "Ground", { radius = r })
	face.Position = UDim2.fromOffset(1, 1)
	face.Size = if edge == "left" then UDim2.fromOffset(w + r, h - 2) else UDim2.fromOffset(w - 2, h + r)
end

-- An unseen button, `reach` more over its head for a thumb.
local function hit(parent: GuiObject, name: string, x: number, y: number, w: number, h: number, reach: number, press: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Position = UDim2.fromOffset(x, y - reach)
	b.Size = UDim2.fromOffset(w, h + reach)
	b.ZIndex = 5
	Make.solid(b)
	b.Parent = parent
	b.Activated:Connect(press)
	return b
end

-- A control's room. (It had a dark box with an outline on a PC: two more
-- frames on a row of three things.)
local function box(host: Host, name: string, x: number, y: number, w: number, h: number): Frame
	local f = Make.frame(host.parent, name)
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	return f
end

local function label(parent: GuiObject, name: string, text: string, size: number, x: number, w: number, h: number): TextLabel
	local t = Make.text(parent, name, text, Theme.type.label, cream)
	t.Position = UDim2.fromOffset(x, 0)
	t.Size = UDim2.fromOffset(w, h)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextTruncate = Enum.TextTruncate.None
	t.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size
	cap.MinTextSize = 7
	cap.Parent = t
	return t
end

local function kindWord(id: string): string
	return Loc.t("dealer." .. string.lower(id), nil, id)
end

-- Each style's width in at most `room`: its word and the same room round every
-- one, as much as there is.
local function kindWidths(host: Host, room: number): ({ number }, number)
	local k = if host.touch then PHONE.kind else PC.kind
	local probe = label(host.parent, "Probe", "", if host.touch then PHONE.word else PC.word, 0, 300, 40)
	probe.TextScaled = false
	probe.TextSize = if host.touch then PHONE.word else PC.word
	local words: { number } = {}
	for i, id in KINDS do
		probe.Text = kindWord(id)
		words[i] = math.ceil(probe.TextBounds.X / host.scale) + 1
	end
	probe:Destroy()
	local function at(pad: number): ({ number }, number)
		local out: { number }, sum = {}, 0
		for i, w in words do
			out[i] = math.max(w + pad, k.least)
			sum += out[i]
		end
		return out, sum
	end
	for pad = k.pad, 1, -1 do
		local out, sum = at(pad)
		if sum <= room then
			return out, sum
		end
	end
	-- No room even so: every one narrower alike (`label` shrinks its word).
	local out, sum = at(0)
	local total = 0
	for i, w in out do
		out[i] = math.floor(w * room / sum)
		total += out[i]
	end
	return out, total
end

-- ALL / STREET / DUNE / LUXURY in at most `room`, a light piece sliding to the
-- picked one. Answers with what repaints it (`has` the styles there are cars
-- of) and its width.
local function kindSwitch(host: Host, kept: Kept, x: number, y: number, room: number, h: number, reach: number, onPick: (id: string) -> ()): ((has: { [string]: boolean }) -> (), number)
	local widths, long = kindWidths(host, room)
	local base = box(host, "Kinds", x, y, long, h)
	local starts: { number } = {}
	local along = 0
	for i, w in widths do
		starts[i] = along
		along += w
	end
	local thumb = Make.frame(base, "Picked", Theme.raised.light.foot, 0)
	Make.corner(thumb, Theme.radius.sm)
	local labels: { [string]: TextLabel } = {}
	local open: { [string]: boolean } = {}
	local over: string? = nil
	local first = true
	local function paint()
		for i, id in KINDS do
			local t = labels[id]
			local on = id == kept.kind
			t.TextColor3 = if on then Theme.raised.light.ink elseif id == over and open[id] then Theme.color.gold else cream
			t.TextTransparency = if on or open[id] then 0 else 0.7
			if on then
				local at = { Position = UDim2.fromOffset(starts[i], 0), Size = UDim2.fromOffset(widths[i], h) }
				if first then
					thumb.Position = at.Position
					thumb.Size = at.Size
				else
					Motion.play(thumb, Theme.motion.panel, at)
				end
			end
		end
		first = false
	end
	for i, id in KINDS do
		labels[id] = label(base, "Word_" .. id, kindWord(id), if host.touch then PHONE.word else PC.word, starts[i], widths[i], h)
		local b = hit(host.parent, "Kind_" .. id, x + starts[i], y, widths[i], h, reach, function()
			if id ~= kept.kind and open[id] then
				onPick(id)
			end
		end)
		Hover.watch(b, function(on: boolean)
			over = if on then id elseif over == id then nil else over
			paint()
		end)
	end
	return function(has: { [string]: boolean })
		open = has
		paint()
	end, long
end

-- The price's order: PRICE (a phone's: the coin; MY CARS': RARITY) and three
-- bars, the longest first while the dearest is.
local function orderButton(host: Host, kept: Kept, x: number, y: number, w: number, h: number, reach: number, press: () -> ())
	local base = box(host, "Order", x, y, w, h)
	local barsX = w - BARS.long - (if host.touch then 3 else 2)
	local tint: { GuiObject } = {}
	if host.touch and not host.mine then
		local n = 16
		local coin = Make.image(base, "Coin", Make.art.coin)
		coin.AnchorPoint = Vector2.new(0, 0.5)
		coin.Position = UDim2.new(0, 3, 0.5, 0)
		coin.Size = UDim2.fromOffset(n, n)
	else
		-- Hard by its bars, at the row's right end.
		local word = label(base, "Word", if host.mine then Loc.t("garage.rarity", nil, "RARITY") else Loc.t("dealer.price", nil, "PRICE"), if host.touch then PHONE.word else PC.word, 0, barsX - 7, h)
		word.TextXAlignment = Enum.TextXAlignment.Right
		table.insert(tint, word)
	end
	local bars: { Frame } = {}
	local tall = 3 * BARS.thick + 2 * BARS.gap
	for i = 1, 3 do
		local b = Make.frame(base, `Bar{i}`, cream, 0)
		b.Position = UDim2.fromOffset(barsX, math.floor((h - tall) / 2) + (i - 1) * (BARS.thick + BARS.gap))
		bars[i] = b
		table.insert(tint, b)
	end
	local function paint(instant: boolean)
		for i, b in bars do
			local step = if kept.order == "high" then i - 1 else 3 - i
			local size = UDim2.fromOffset(BARS.long - step * BARS.step, BARS.thick)
			if instant then
				b.Size = size
			else
				Motion.play(b, Theme.motion.panel, { Size = size })
			end
		end
	end
	paint(true)
	local b = hit(host.parent, "OrderHit", x, y, w, h, reach, function()
		Sound.play("tab")
		kept.order = if kept.order == "low" then "high" else "low"
		paint(false)
		press()
	end)
	Hover.watch(b, function(on: boolean)
		for _, o in tint do
			local c = if on then Theme.color.gold else cream
			if o:IsA("TextLabel") then
				o.TextColor3 = c
			else
				o.BackgroundColor3 = c
			end
		end
	end)
end

------------------------------------------------------------------
function DealerMenu.build(host: Host): Menu
	local kept = if host.mine then KEPT.mine else KEPT.dealer
	-- The classes there are cars of, dearest first, the packs' over them, and
	-- the styles in each.
	local kinds: { [string]: { [string]: boolean } } = { ALL = { ALL = true } }
	for _, c in host.cars do
		local rank = rankOf(c)
		kinds[rank] = kinds[rank] or { ALL = true }
		kinds[rank][c.style] = true
		kinds.ALL[c.style] = true
	end
	local list: { EdgeTabs.Tab } = { { id = "ALL", word = Loc.t("dealer.all", nil, "ALL"), mark = classMark("ALL"), colour = Theme.color.line, ink = cream, shut = true } }
	for _, id in { "pack", "legendary", "epic", "rare", "common" } do
		if kinds[id] or host.mine then
			local look = Theme.carTile[id]
			table.insert(list, {
				id = id,
				word = if id == "pack" then Loc.t("dealer.exclusive", nil, "EXCLUSIVE") else Loc.t("tier." .. id, nil, string.upper(id)),
				mark = classMark(id),
				colour = if id == "pack" then ROSE else look.mark,
				ink = look.ink,
				run = if id == "pack" then look.metal else nil,
				off = kinds[id] == nil,
			})
		end
	end
	-- (A class or a style left picked may have sold its last.)
	if not kinds[kept.rank] then
		kept.rank = "ALL"
	end

	local paintKinds: ((has: { [string]: boolean }) -> ())? = nil
	local function fill()
		local has = kinds[kept.rank]
		if not has[kept.kind] then
			kept.kind = "ALL"
		end
		if paintKinds then
			paintKinds(has)
		end
		local cars: { Car } = {}
		local ordered: { Car } = if host.mine then Shop.rankCars(host.cars, kept.order) else Shop.sortCars(host.cars, kept.order)
		for _, c in ordered do
			if (kept.rank == "ALL" or rankOf(c) == kept.rank) and (kept.kind == "ALL" or c.style == kept.kind) then
				table.insert(cars, c)
			end
		end
		host.show(cars, kept.rank ~= "ALL")
	end
	local function onKind(id: string)
		Sound.play("tab")
		kept.kind = id
		fill()
	end
	local bar: EdgeTabs.Bar
	local function onRank(id: string)
		Sound.play("tab")
		kept.rank = id
		bar.pick(id)
		fill()
	end

	if host.touch and not host.mine then
		local k = PHONE
		local h = host.h - k.inset
		local y = host.y + k.inset
		local reach = math.max(Theme.minTarget - host.h, 0) + k.inset
		-- Under the marks, sized once their words are measured.
		local under = Make.frame(host.parent, "Under")
		under.Size = UDim2.fromScale(1, 1)
		bar = EdgeTabs.new(host.parent, {
			edge = "top", x = host.x + k.inset, y = y, w = k.cellW, h = h - k.inset, mark = k.mark,
			reach = reach, size = k.word, scale = host.scale, tabs = list, onPick = onRank,
		})
		local x = host.x + k.inset + bar.long
		local function rule()
			local f = Make.frame(host.parent, "Rule", Theme.color.line, 0.2)
			f.Position = UDim2.fromOffset(x + math.floor(k.rule / 2), y + 4)
			f.Size = UDim2.fromOffset(1, h - k.inset - 8)
			x += k.rule
		end
		local room = host.x + host.w - k.inset - x - k.order - 2 * k.rule
		rule()
		local repaint, long = kindSwitch(host, kept, x, y, room, h - k.inset, reach, onKind)
		paintKinds = repaint
		x += long
		rule()
		orderButton(host, kept, x, y, k.order, h - k.inset, reach, fill)
		ground(under, "top", host.x, host.y, x + k.order + k.inset - host.x, host.h)
	else
		local k = if host.touch then SIDE else PC
		local w = k.cellW + 2 * k.inset
		ground(host.parent, "left", host.edge.X - w, host.edge.Y, w, #list * k.cellH + 2 * k.inset)
		bar = EdgeTabs.new(host.parent, {
			edge = "left", x = host.edge.X - w + k.inset, y = host.edge.Y + k.inset, w = k.cellW, h = k.cellH, mark = k.mark,
			reach = if host.touch then SIDE.reach else 0, size = k.word, scale = host.scale, tabs = list, onPick = onRank,
		})
		local order = if not host.mine then PC.order elseif host.touch then MINE.orderPhone else MINE.order
		local reach = if host.touch then math.max(math.floor((Theme.minTarget - host.h) / 2), 0) else 0
		paintKinds = kindSwitch(host, kept, host.x, host.y, host.w - order, host.h, reach, onKind)
		orderButton(host, kept, host.x + host.w - order, host.y, order, host.h, reach, fill)
	end
	bar.pick(kept.rank, true)
	fill()

	local keys: { () -> () } = {}
	for i, t in list do
		keys[i] = function()
			if t.id ~= kept.rank and not t.off then
				onRank(t.id)
			end
		end
	end
	return { keys = keys }
end

return DealerMenu
