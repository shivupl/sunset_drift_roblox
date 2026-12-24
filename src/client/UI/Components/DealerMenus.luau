--!strict
-- How the dealership's cars are found: the row over its list (a PC's at the
-- right, a phone's rail), in the versions the owner is choosing from
-- (2026-12-24, of the tabs and the order's button: "not bad but not great
-- either.... need you to go a different direction. with both the sorting
-- /filtering as well as the card effects"). In Studio and for a playtest
-- account a button on the page walks them; the attribute DealerMenu on the
-- LocalPlayer holds the pick, the first one where there is none.
--   Three with small tabs on the list's edge by its top corner (EdgeTabs; the
--   owner, the same day: "some variant where some filter/sorting can happen in
--   side tabs", then "make way smaller and sleaker and smarter design"), along
--   the rail's head on a phone:
--   ranks    a tab per class, its mark in its colour; type and price beside
--   types    ALL / SEDAN / SUV, each its picture; the price's order
--   lists    the collections (picks'); the picked one's name, and the order
--   shelves  every car at once, on a shelf per class, the dearest first; the
--            row's buttons go to a shelf, and light as it comes by
--   picks    collections (ShopConfig.carPicks), one at a time, its name large
--            between two arrows: FOR YOU, STREET LEGENDS, BIG 4X4 ...
--   price    a slider: the cars up to a price, the cash in hand marked on it
--   filter   a FILTER sheet (type, class, what is not yours yet) and an order
--   tabs     2026-12-24's first: ALL / SEDAN / SUV / ELITE and the order
--   Five more ("again more optinos", the same day), all in one slim row:
--   switch   one dark switch, ALL / SEDAN / SUV / EXCLUSIVE, and the price
--   modes    the classes as a camera's modes: the picked one in the middle,
--            the others dim to its sides; tapped or swiped
--   map      every car, dearest class first, and a thin bar down the list's
--            edge in the classes' colours that says where you are in it; a tap
--            on it goes there
--   line     plain words in their colours, the picked one underlined
--   chips    TYPE, CLASS and PRICE, three small chips that step on at a tap
-- Nothing here says what the cash in hand buys (the owner, the same day:
-- "remove : you can buy from all").
-- A menu draws its row and hands the list its cars in groups (Host.show); it
-- never touches a tile.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Shop = require(Shared:WaitForChild("Shop"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Sound = require(UI:WaitForChild("Sound"))
local TabBar = require(script.Parent:WaitForChild("TabBar"))
local EdgeTabs = require(script.Parent:WaitForChild("EdgeTabs"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local DealerMenus = {}

DealerMenus.MENU = "DealerMenu"
DealerMenus.LOOKS = { "ranks", "types", "lists", "shelves", "picks", "price", "filter", "tabs", "switch", "modes", "map", "line", "chips" }

export type Car = { id: string, price: number, body: string, class: string, owned: boolean?, pack: string? }
-- `title`: its heading's word (nil: no heading), `class` the colour of it;
-- `wide`: on a PC, a row its cars do not fill is filled with larger tiles.
export type Group = { title: string?, class: string?, wide: boolean?, cars: { Car } }
export type Host = {
	touch: boolean,
	-- Real pixels to a reference one: words are measured in the real ones.
	scale: number,
	-- The row's place, reference pixels in `parent`.
	parent: GuiObject,
	x: number, y: number, w: number, h: number,
	-- Where a sheet opens: its foot on the row's head (a phone, whose list is
	-- under the row) or its head under the row's foot.
	sheetUp: boolean,
	-- Where tabs stand on the list's edge, by its corner: a PC's down its left
	-- one, a phone's along its head (`w`: as far as they may run).
	edge: { parent: GuiObject, x: number, y: number, w: number },
	cars: { Car },
	cash: () -> number,
	-- The list laid out again; the picked car stays, or the first is picked.
	-- `quiet`: the pick is left as it is (a slider still moving).
	show: (groups: { Group }, quiet: boolean?) -> (),
	-- The list's head moved down by this much, for a sheet over it (a PC's).
	push: ((by: number) -> ())?,
	-- The list moved to its i-th group.
	jump: (i: number) -> (),
}
export type Menu = {
	-- What a PC's 1, 2, 3 ... do.
	keys: { () -> () },
	-- The group at the list's start, as it moves.
	seen: (i: number) -> (),
}

local cream = Theme.color.text
local GOLD = Theme.raised.gold

-- What each version was left on, for the session.
local kept = {
	pick = 1,
	limit = nil :: number?,
	kind = "ALL",
	filter = {} :: { [string]: boolean },
	order = "high",
	tab = "ALL",
	rank = "ALL",
	type = "ALL",
	switch = "ALL",
}

function DealerMenus.now(): string
	local id = Players.LocalPlayer:GetAttribute(DealerMenus.MENU)
	return if type(id) == "string" and table.find(DealerMenus.LOOKS, id) then id else DealerMenus.LOOKS[1]
end

local function word(key: string, fallback: string): string
	return Loc.t("dealer." .. key, nil, fallback)
end

-- A raised block to press, its word in the middle. `paint(face, lip, ink)`;
-- `heat` the primary action's colours.
type Block = { root: TextButton, label: TextLabel, paint: (Color3, Color3, Color3) -> (), heat: () -> () }
local function block(touch: boolean, parent: GuiObject, name: string, text: string, x: number, y: number, w: number, h: number, press: () -> ()): Block
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	Make.solid(b)
	b.Parent = parent
	local face, lip = Make.raiseBox(b, Theme.color.block, Theme.color.lip, Theme.radius.sm)
	local t = Make.text(b, "Word", text, Theme.type.label, cream)
	t.Position = UDim2.fromOffset(5, 0)
	t.Size = UDim2.new(1, -10, 1, 0)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextTruncate = Enum.TextTruncate.None
	t.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = if touch then 12 else Theme.type.label.size
	cap.MinTextSize = 7
	cap.Parent = t
	local colour = Theme.color.block
	local p = Theme.raised.primary
	local fade = Instance.new("UIGradient")
	fade.Color = ColorSequence.new(p.top, p.foot)
	fade.Rotation = p.turn
	fade.Enabled = false
	fade.Parent = face
	Hover.watch(b, function(over: boolean)
		face.BackgroundColor3 = if over then colour:Lerp(cream, 0.12) else colour
	end)
	b.Activated:Connect(press)
	if touch and h < Theme.minTarget then
		-- A thumb's height, up from its foot: the rail is under it.
		local reach = Instance.new("TextButton")
		reach.Name = "Thumb"
		reach.Text = ""
		reach.AutoButtonColor = false
		reach.BackgroundTransparency = 1
		reach.AnchorPoint = Vector2.new(0, 1)
		reach.Position = UDim2.fromScale(0, 1)
		reach.Size = UDim2.new(1, 0, 0, Theme.minTarget)
		reach.ZIndex = 5
		Make.solid(reach)
		reach.Parent = b
		reach.Activated:Connect(press)
	end
	return {
		root = b,
		label = t,
		heat = function()
			colour = Color3.new(1, 1, 1)
			fade.Enabled = true
			face.BackgroundColor3 = colour
			lip.BackgroundColor3 = p.lip
			t.TextColor3 = p.ink
		end,
		paint = function(f: Color3, l: Color3, ink: Color3)
			colour = f
			fade.Enabled = false
			face.BackgroundColor3 = f
			lip.BackgroundColor3 = l
			t.TextColor3 = ink
		end,
	}
end

local function classColour(id: string): Color3
	if id == "owned" then
		return Theme.color.owned
	end
	return (Theme.carTile[id] or Theme.carTile.common).mark
end
local function darker(c: Color3): Color3
	return c:Lerp(Color3.new(0, 0, 0), 0.5)
end
local SHELF = { pack = "EXCLUSIVE", owned = "YOURS" } :: { [string]: string }
local function shelfWord(id: string): string
	if id == "pack" then
		return word("exclusive", SHELF.pack)
	elseif id == "owned" then
		return word("yours", SHELF.owned)
	end
	return Loc.t("tier." .. id, nil, string.upper(id))
end
local KINDS = { "ALL", "SEDAN", "SUV" }
local function kindWord(id: string): string
	return if id == "ALL" then word("alltypes", "ALL TYPES") else word(string.lower(id), id)
end
-- The packs' cars' colour among the classes': their rose, not their gold,
-- which is the legendary's beside it.
local ROSE = Theme.carTile.pack.metal.Keypoints[4].Value
local function rankColour(id: string): Color3
	return if id == "pack" then ROSE elseif id == "common" or id == "ALL" then cream else classColour(id)
end
-- The classes there are cars of, dearest first, the packs' over them.
local function ranksOf(cars: { Car }): { string }
	local has: { [string]: boolean } = {}
	for _, c in cars do
		has[if c.pack then "pack" else c.class] = true
	end
	local out: { string } = {}
	for _, id in { "pack", "legendary", "epic", "rare", "common" } do
		if has[id] then
			table.insert(out, id)
		end
	end
	return out
end
-- The cars of the class and the type left picked, in the order left on.
local function pickedCars(host: Host, rank: string, kind: string): { Car }
	local cars: { Car } = {}
	for _, c in Shop.sortCars(host.cars, kept.order, host.cash()) do
		if (rank == "ALL" or (if c.pack then "pack" else c.class) == rank) and (kind == "ALL" or c.body == kind) then
			table.insert(cars, c)
		end
	end
	return cars
end

-- The order's small button: PRICE and which way it runs.
local ORDER_W = { phone = 64, pc = 84 }
local function orderW(host: Host): number
	return if host.touch then ORDER_W.phone else ORDER_W.pc
end
local function orderWord(): string
	return `{word("price", "PRICE")} {if kept.order == "low" then "↑" else "↓"}`
end
local function orderBlock(host: Host, x: number, y: number, fill: () -> ()): (Block, () -> ())
	local b: Block
	local function go()
		Sound.play("tab")
		kept.order = if kept.order == "low" then "high" else "low"
		b.label.Text = orderWord()
		fill()
	end
	b = block(host.touch, host.parent, "Order", orderWord(), x, y, orderW(host), host.h, go)
	return b, go
end

-- An unseen button, a thumb's height on a phone (up from its foot: the rail
-- is under it).
local function touchable(host: Host, parent: GuiObject, name: string, x: number, y: number, w: number, h: number, press: () -> ()): TextButton
	local tall = if host.touch then math.max(h, Theme.minTarget) else h
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Position = UDim2.fromOffset(x, y + h - tall)
	b.Size = UDim2.fromOffset(w, tall)
	Make.solid(b)
	b.Parent = parent
	b.Activated:Connect(press)
	return b
end

-- One slim dark switch of a few words, the light piece sliding to the picked.
type Word = { id: string, word: string }
local function capsule(host: Host, x: number, w: number, words: { Word }, now: string, onPick: (id: string) -> ()): (id: string) -> ()
	local base = Make.frame(host.parent, "Switch", Theme.color.block, 0)
	base.Position = UDim2.fromOffset(x, host.y)
	base.Size = UDim2.fromOffset(w, host.h)
	Make.corner(base, Theme.radius.sm)
	Make.stroke(base, Theme.color.line, Theme.stroke.hair, 0.3)
	local each = w / #words
	local thumb = Make.frame(base, "Picked", Theme.raised.light.foot, 0)
	thumb.Size = UDim2.fromOffset(math.floor(each) - 4, host.h - 4)
	Make.corner(thumb, Theme.radius.sm - 2)
	local labels: { [string]: TextLabel } = {}
	local at = now
	local function show(id: string, instant: boolean?)
		at = id
		for i, o in words do
			labels[o.id].TextColor3 = if o.id == id then Theme.raised.light.ink else cream
			if o.id == id then
				local goal = { Position = UDim2.fromOffset(math.floor((i - 1) * each) + 2, 2) }
				if instant then
					thumb.Position = goal.Position
				else
					Motion.play(thumb, Theme.motion.panel, goal)
				end
			end
		end
	end
	for i, o in words do
		local cx = math.floor((i - 1) * each)
		local t = Make.text(base, "Word_" .. o.id, o.word, Theme.type.label, cream)
		t.Position = UDim2.fromOffset(cx + 4, 0)
		t.Size = UDim2.fromOffset(math.floor(each) - 8, host.h)
		t.TextXAlignment = Enum.TextXAlignment.Center
		t.TextTruncate = Enum.TextTruncate.None
		t.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = if host.touch then 11 else 13
		cap.MinTextSize = 7
		cap.Parent = t
		labels[o.id] = t
		local b = touchable(host, host.parent, "Pick_" .. o.id, x + cx, host.y, math.floor(each), host.h, function()
			if at ~= o.id then
				Sound.play("tab")
				show(o.id)
				onPick(o.id)
			end
		end)
		Hover.watch(b, function(over: boolean)
			if at ~= o.id then
				t.TextColor3 = if over then Theme.color.gold else cream
			end
		end)
	end
	show(now, true)
	return function(id: string)
		if at ~= id then
			Sound.play("tab")
			show(id)
			onPick(id)
		end
	end
end
-- ALL / SEDAN / SUV as that switch.
local KIND_W = { phone = 46, pc = 66 }
local function kindSwitch(host: Host, x: number, fill: () -> ()): number
	local w = 3 * (if host.touch then KIND_W.phone else KIND_W.pc)
	local words: { Word } = {}
	for i, id in KINDS do
		words[i] = { id = id, word = if id == "ALL" then word("all", "ALL") else kindWord(id) }
	end
	capsule(host, x, w, words, kept.kind, function(id: string)
		kept.kind = id
		fill()
	end)
	return w
end

-- A plain word at its own width; answers with that width, reference pixels.
local function plain(host: Host, parent: GuiObject, name: string, text: string, size: number, ink: Color3): (TextLabel, number)
	local t = Make.text(parent, name, text, Theme.type.label, ink)
	t.TextSize = size
	t.TextTruncate = Enum.TextTruncate.None
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Size = UDim2.fromOffset(300, host.h)
	local w = math.ceil(t.TextBounds.X / host.scale) + 2
	t.Size = UDim2.fromOffset(w, host.h)
	return t, w
end

------------------------------------------------------------------
local function shelves(host: Host): Menu
	local list = Shop.shelves(host.cars)
	local gap = if host.touch then 4 else 6
	local w = math.floor((host.w - (#list - 1) * gap) / math.max(#list, 1))
	local buttons: { Block } = {}
	local groups: { Group } = {}
	local at = 0
	local function light(i: number)
		if i == at then
			return
		end
		at = i
		for k, b in buttons do
			local id = list[k].id
			local c = classColour(id)
			if k == i then
				b.paint(c, darker(c), if id == "rare" or id == "epic" or id == "common" then Color3.new(1, 1, 1) else GOLD.ink)
			else
				b.paint(Theme.color.block, Theme.color.lip, if id == "common" then cream else c)
			end
		end
	end
	local keys: { () -> () } = {}
	for i, s in list do
		local function go()
			Sound.play("tab")
			host.jump(i)
			light(i)
		end
		keys[i] = go
		buttons[i] = block(host.touch, host.parent, "Shelf_" .. s.id, shelfWord(s.id), host.x + (i - 1) * (w + gap), host.y, w, host.h, go)
		groups[i] = { title = shelfWord(s.id), class = s.id, wide = s.id == "pack" or s.id == "legendary", cars = s.cars }
		-- One size for all of them: the longest word's.
		local cap = buttons[i].label:FindFirstChildOfClass("UITextSizeConstraint")
		if cap then
			cap.MaxTextSize = if host.touch then 12 else 13
		end
	end
	light(1)
	host.show(groups)
	return { keys = keys, seen = light }
end

------------------------------------------------------------------
-- A collection's cars; `how` their order, else the collection's own.
local function collection(host: Host, pick: { id: string, name: string, cars: { string } }, how: string?): { Group }
	local groups: { Group } = {}
	if pick.id == "foryou" then
		-- One run of cars, no headings (the owner: "remove : you can buy").
		local cars: { Car } = {}
		for _, g in Shop.forYou(host.cars, host.cash()) do
			for _, c in g.cars do
				table.insert(cars, c)
			end
		end
		if #cars > 0 then
			groups = { { cars = cars } }
		end
	elseif pick.id == "all" then
		groups = { { cars = Shop.sortCars(host.cars, how or "high", host.cash()) } }
	else
		local cars: { Car } = {}
		for _, id in pick.cars do
			for _, c in host.cars do
				if c.id == id then
					table.insert(cars, c)
				end
			end
		end
		groups = { { cars = if how then Shop.sortCars(cars, how, host.cash()) else cars } }
	end
	if #groups == 0 then
		-- Everything is owned already.
		groups = { { cars = host.cars } }
	end
	return groups
end

local function picks(host: Host): Menu
	local all = ShopConfig.carPicks
	local arrow = math.max(host.h + 6, 36)
	local mid = host.w - 2 * (arrow + 6)
	local go: (step: number) -> ()
	local title = block(host.touch, host.parent, "Pick", "", host.x + arrow + 6, host.y, mid, host.h, function()
		go(1)
	end)
	title.label.FontFace = Theme.type.hero.font
	local cap = title.label:FindFirstChildOfClass("UITextSizeConstraint")
	if cap then
		cap.MaxTextSize = math.floor(host.h * 0.68)
	end
	title.label.Position = UDim2.fromOffset(5, -3)
	-- Which of them it is: a dash each along the block's foot.
	local dashes: { Frame } = {}
	local dw = 14
	for i = 1, #all do
		local d = Make.frame(title.root, `Dash{i}`, Color3.new(1, 1, 1), 0)
		d.AnchorPoint = Vector2.new(0.5, 1)
		d.Position = UDim2.new(0.5, math.floor((i - (#all + 1) / 2) * (dw + 4)), 1, -3)
		d.Size = UDim2.fromOffset(dw, 2)
		dashes[i] = d
	end
	title.heat()
	local function fill()
		local pick = all[kept.pick]
		local groups = collection(host, pick, nil)
		title.label.Text = word("pick." .. pick.id, pick.name)
		for i, d in dashes do
			d.BackgroundTransparency = if i == kept.pick then 0 else 0.6
		end
		host.show(groups)
	end
	function go(step: number)
		Sound.play("tab")
		kept.pick = (kept.pick - 1 + step) % #all + 1
		fill()
	end
	for i, sign in { "‹", "›" } do
		local step = if i == 1 then -1 else 1
		local b = block(host.touch, host.parent, if i == 1 then "Back" else "On", sign, if i == 1 then host.x else host.x + host.w - arrow, host.y, arrow, host.h, function()
			go(step)
		end)
		b.label.Position = UDim2.fromOffset(0, -2)
		b.label.Size = UDim2.fromScale(1, 1)
		local c = b.label:FindFirstChildOfClass("UITextSizeConstraint")
		if c then
			c.MaxTextSize = math.floor(host.h * 0.95)
		end
	end
	fill()
	local keys: { () -> () } = {}
	for i = 1, #all do
		keys[i] = function()
			go(i - kept.pick)
		end
	end
	return { keys = keys, seen = function() end }
end

------------------------------------------------------------------
local function price(host: Host): Menu
	-- One stop per car with a price, dearest at the far end.
	local priced: { Car } = {}
	local rest: { Car } = {}
	for _, c in Shop.sortCars(host.cars, "low", 0) do
		table.insert(if c.pack or c.owned then rest else priced, c)
	end
	local top = #priced
	local labelW = if host.touch then 104 else 132
	local kindW = if host.touch then 74 else 92
	local label = Make.text(host.parent, "UpTo", "", Theme.type.number, Theme.color.gold)
	label.Position = UDim2.fromOffset(host.x, host.y)
	label.Size = UDim2.fromOffset(labelW, host.h)
	label.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = if host.touch then 16 else 20
	cap.Parent = label

	local tx = host.x + labelW + 12
	local tw = host.w - labelW - kindW - 24
	local hit = Instance.new("TextButton")
	hit.Name = "Track"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundTransparency = 1
	local reach = math.max(host.h, if host.touch then Theme.minTarget else host.h)
	hit.Position = UDim2.fromOffset(tx, host.y + host.h - reach)
	hit.Size = UDim2.fromOffset(tw, reach)
	Make.solid(hit)
	hit.Parent = host.parent
	local mid = reach - math.floor(host.h / 2)
	local thick = 8
	local rail = Make.frame(hit, "Rail", Theme.color.block, 0)
	rail.AnchorPoint = Vector2.new(0, 0.5)
	rail.Position = UDim2.fromOffset(0, mid)
	rail.Size = UDim2.fromOffset(tw, thick)
	Make.corner(rail, Theme.radius.pill)
	local got = Make.frame(rail, "Got", Theme.color.gold, 0)
	Make.corner(got, Theme.radius.pill)
	local function xOf(i: number): number
		return if top <= 1 then tw else math.floor(tw * (i - 1) / (top - 1))
	end
	-- A notch per car, in its class's colour once the slider has it.
	local notches: { Frame } = {}
	for i, c in priced do
		local n = Make.frame(hit, `Notch{i}`, classColour(c.class), 0)
		n.AnchorPoint = Vector2.new(0.5, 0.5)
		n.Position = UDim2.fromOffset(xOf(i), mid)
		n.Size = UDim2.fromOffset(3, thick + 8)
		Make.corner(n, 2)
		notches[i] = n
	end
	-- The coin stands at the last car the cash buys.
	local held = 0
	for i, c in priced do
		if c.price <= host.cash() then
			held = i
		end
	end
	if held > 0 then
		local coin = Make.image(hit, "Coin", Make.art.coin)
		coin.AnchorPoint = Vector2.new(0.5, 1)
		coin.Position = UDim2.fromOffset(xOf(held), mid - thick / 2 - 1)
		coin.Size = UDim2.fromOffset(12, 12)
		coin.ZIndex = 3
	end
	local knobN = math.floor(math.min(host.h * 0.78, 26))
	local knob = Make.frame(hit, "Knob", cream, 0)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(knobN, knobN)
	knob.ZIndex = 4
	Make.corner(knob, Theme.radius.pill)
	Make.stroke(knob, Theme.raised.primary.foot, 3, 0)

	local at = 0
	local function paint()
		label.Text = if at >= top then word("anyprice", "ANY PRICE") else `{word("upto", "UP TO")} {Make.money(priced[at].price)}`
		knob.Position = UDim2.fromOffset(xOf(at), mid)
		got.Size = UDim2.new(0, xOf(at), 1, 0)
		for i, n in notches do
			n.BackgroundTransparency = if i <= at then 0 else 0.65
		end
	end
	local function fill(quiet: boolean)
		local cars: { Car } = {}
		-- The dearest under the line first: what the slider is pointing at.
		for i = at, 1, -1 do
			if kept.kind == "ALL" or priced[i].body == kept.kind then
				table.insert(cars, priced[i])
			end
		end
		for _, c in rest do
			if (c.pack == nil or at >= top) and (kept.kind == "ALL" or c.body == kept.kind) then
				table.insert(cars, if c.pack and not c.owned then 1 else #cars + 1, c)
			end
		end
		host.show({ { cars = cars } }, quiet)
	end
	local function set(i: number, quiet: boolean)
		i = math.clamp(i, 1, math.max(top, 1))
		if i ~= at then
			if at ~= 0 then
				Sound.play("tick")
			end
			at = i
			kept.limit = if i >= top then nil else priced[i].price
			if top > 0 then
				paint()
			end
			fill(quiet)
		end
	end
	local drag: InputObject? = nil
	local function follow(px: number)
		local share = (px - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1)
		set(math.floor(math.clamp(share, 0, 1) * (top - 1) + 1.5), true)
	end
	hit.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			drag = input
			follow(input.Position.X)
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input: InputObject)
		local d = drag
		if d and (input == d or (d.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			follow(input.Position.X)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		local d = drag
		if d and (input == d or (d.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			drag = nil
			fill(false)
		end
	end)
	hit.Destroying:Once(function()
		moved:Disconnect()
		ended:Disconnect()
	end)

	local kind: Block
	local function nextKind()
		Sound.play("tab")
		kept.kind = KINDS[(table.find(KINDS, kept.kind) or 1) % #KINDS + 1]
		kind.label.Text = kindWord(kept.kind)
		fill(false)
	end
	kind = block(host.touch, host.parent, "Kind", kindWord(kept.kind), host.x + host.w - kindW, host.y, kindW, host.h, nextKind)

	local start = top
	local limit = kept.limit
	if limit then
		for i, c in priced do
			if c.price <= limit then
				start = i
			end
		end
	end
	if top > 0 then
		set(start, false)
	else
		fill(false)
	end
	return {
		keys = {
			function()
				set(at - 1, false)
			end,
			function()
				set(at + 1, false)
			end,
			nextKind,
		},
		seen = function() end,
	}
end

------------------------------------------------------------------
-- The three with tabs on the list's edge.
------------------------------------------------------------------
-- A closed tab: its width by the panel, its height, its mark's; a phone's.
local EDGE = {
	w = 26, h = 26, gap = 3, mark = 14, size = 13,
	picture = 38, -- the width of one with a car on it
	phone = { w = 32, h = 22, gap = 3, mark = 12, size = 11, picture = 38 },
	-- The type tabs' cars.
	pictures = { SEDAN = "kamri07", SUV = "kruzer300" } :: { [string]: string },
}
local function edgeTabs(host: Host, list: { EdgeTabs.Tab }, pictures: boolean, onPick: (id: string) -> ()): EdgeTabs.Bar
	local e = host.edge
	local k = if host.touch then EDGE.phone else EDGE
	return EdgeTabs.new(e.parent, {
		edge = if host.touch then "top" else "left",
		x = e.x, y = e.y,
		w = if pictures then k.picture else k.w, h = k.h, gap = k.gap, mark = k.mark,
		size = k.size, scale = host.scale, touch = host.touch,
		tabs = list, onPick = onPick,
	})
end
-- What a tab shows when closed: four little squares for all, a class's own
-- mark, a letter or sign, a car.
local function allMark(box: Frame, n: number): (Color3?) -> ()
	local dots: { Frame } = {}
	local d = math.floor(n * 0.38)
	for i = 0, 3 do
		local f = Make.frame(box, `Dot{i}`, cream, 0)
		f.AnchorPoint = Vector2.new(if i % 2 == 0 then 1 else 0, if i < 2 then 1 else 0)
		f.Position = UDim2.new(0.5, if i % 2 == 0 then -1 else 1, 0.5, if i < 2 then -1 else 1)
		f.Size = UDim2.fromOffset(d, d)
		Make.corner(f, 1)
		dots[i + 1] = f
	end
	return function(ink: Color3?)
		for _, f in dots do
			f.BackgroundColor3 = ink or cream
		end
	end
end
local function signMark(sign: string, colour: Color3): EdgeTabs.Mark
	return function(box: Frame, n: number): (Color3?) -> ()
		local t = Make.text(box, "Sign", sign, Theme.type.title, colour)
		t.TextSize = n + 2
		t.TextTruncate = Enum.TextTruncate.None
		t.TextXAlignment = Enum.TextXAlignment.Center
		t.Size = UDim2.fromScale(1, 1)
		return function(ink: Color3?)
			t.TextColor3 = ink or colour
		end
	end
end
local function classMark(id: string): EdgeTabs.Mark
	if id == "pack" then
		return signMark("★", ROSE)
	end
	return function(box: Frame, n: number): (Color3?) -> ()
		local m = TierMark.new(box, id, n)
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Position = UDim2.fromScale(0.5, 0.5)
		local own = TierMark.color(id)
		return function(ink: Color3?)
			for _, d in m:GetDescendants() do
				if d:IsA("UIStroke") then
					d.Color = ink or own
				elseif d:IsA("Frame") then
					d.BackgroundColor3 = ink or own
				end
			end
		end
	end
end
local function carMark(id: string): EdgeTabs.Mark
	return function(box: Frame): (Color3?) -> ()
		local art = Make.painted[id]
		if art then
			local pic = Make.image(box, "Picture", art.image)
			pic.ScaleType = Enum.ScaleType.Fit
			pic.Position = UDim2.fromOffset(3, 2)
			pic.Size = UDim2.new(1, -6, 1, -4)
		end
		return function() end
	end
end
local function keysOf(ids: { EdgeTabs.Tab }, pick: (id: string) -> ()): { () -> () }
	local keys: { () -> () } = {}
	for i, t in ids do
		keys[i] = function()
			pick(t.id)
		end
	end
	return keys
end

local function ranks(host: Host): Menu
	local list: { EdgeTabs.Tab } = { { id = "ALL", word = word("all", "ALL"), mark = allMark } }
	local there = ranksOf(host.cars)
	for _, id in there do
		local look = Theme.carTile[id]
		table.insert(list, { id = id, word = shelfWord(id), mark = classMark(id), colour = if id == "pack" then ROSE else look.mark, ink = look.ink, run = if id == "pack" then look.metal else nil })
	end
	if not table.find(there, kept.rank) then
		kept.rank = "ALL"
	end
	local function fill()
		host.show({ { cars = pickedCars(host, kept.rank, kept.kind), wide = kept.rank ~= "ALL" } })
	end
	local bar: EdgeTabs.Bar
	local function pick(id: string)
		Sound.play("tab")
		kept.rank = id
		bar.pick(id)
		fill()
	end
	bar = edgeTabs(host, list, false, pick)
	bar.pick(kept.rank, true)
	if host.touch then
		-- After the tabs, as many of the two as there is room for.
		local gap = 6
		local far = host.x + host.w
		orderBlock(host, far - orderW(host), host.y, fill)
		if host.w - bar.long - orderW(host) - 3 * KIND_W.phone >= 3 * gap then
			kindSwitch(host, far - orderW(host) - gap - 3 * KIND_W.phone, fill)
		else
			kept.kind = "ALL"
		end
	else
		kindSwitch(host, host.x, fill)
		orderBlock(host, host.x + host.w - orderW(host), host.y, fill)
	end
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

local function types(host: Host): Menu
	local list: { EdgeTabs.Tab } = {
		{ id = "ALL", word = word("all", "ALL"), mark = allMark },
		{ id = "SEDAN", word = word("sedan", "SEDAN"), mark = carMark(EDGE.pictures.SEDAN) },
		{ id = "SUV", word = word("suv", "SUV"), mark = carMark(EDGE.pictures.SUV) },
	}
	local function fill()
		host.show({ { cars = pickedCars(host, "ALL", kept.type) } })
	end
	if host.touch then
		orderBlock(host, host.x + host.w - orderW(host), host.y, fill)
	else
		capsule(host, host.x, 220, { { id = "high", word = word("order.high", "HIGH PRICE") }, { id = "low", word = word("order.low", "LOW PRICE") } }, kept.order, function(id: string)
			kept.order = id
			fill()
		end)
	end
	local bar: EdgeTabs.Bar
	local function pick(id: string)
		Sound.play("tab")
		kept.type = id
		bar.pick(id)
		fill()
	end
	bar = edgeTabs(host, list, true, pick)
	bar.pick(kept.type, true)
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

-- A collection's name, short enough for its tab, and its mark.
local SPINE = { foryou = "FOR YOU", legends = "LEGENDS", big = "4X4", luxury = "LUXURY", all = "ALL" } :: { [string]: string }
local SPINE_MARK = {
	foryou = signMark("♥", Theme.raised.primary.foot), legends = signMark("★", Theme.color.gold),
	big = carMark("kruzer300"), luxury = signMark("◆", Theme.carTile.rare.mark), all = allMark,
} :: { [string]: EdgeTabs.Mark }
local function lists(host: Host): Menu
	local all = ShopConfig.carPicks
	local list: { EdgeTabs.Tab } = {}
	for i, p in all do
		list[i] = { id = p.id, word = word("spine." .. p.id, SPINE[p.id] or p.name), mark = SPINE_MARK[p.id] or allMark }
	end
	-- The picked one's name at the head of a PC's list; a phone's tab says it.
	local oW = orderW(host)
	local title = Make.text(host.parent, "Title", "", Theme.type.hero, cream)
	title.Position = UDim2.fromOffset(host.x + 2, host.y)
	title.Size = UDim2.fromOffset(host.w - oW - 14, host.h)
	title.Visible = not host.touch
	title.TextSize = 21
	local order: Block
	local function fill()
		local pick = all[kept.pick]
		title.Text = word("pick." .. pick.id, pick.name)
		-- FOR YOU has an order of its own.
		order.root.Visible = pick.id ~= "foryou"
		host.show(collection(host, pick, kept.order))
	end
	order = orderBlock(host, host.x + host.w - oW, host.y, fill)
	local bar: EdgeTabs.Bar
	local function pick(id: string)
		Sound.play("tab")
		for i, p in all do
			if p.id == id then
				kept.pick = i
			end
		end
		bar.pick(id)
		fill()
	end
	bar = edgeTabs(host, list, true, pick)
	bar.pick(all[kept.pick].id, true)
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

------------------------------------------------------------------
local ROWS = {
	{ name = "type", of = { { id = "SEDAN", word = "SEDAN" }, { id = "SUV", word = "SUV" } } },
	{ name = "class", of = { { id = "common", word = "COMMON" }, { id = "rare", word = "RARE" }, { id = "epic", word = "EPIC" }, { id = "legendary", word = "LEGENDARY" }, { id = "pack", word = "EXCLUSIVE" } } },
	{ name = "have", of = { { id = "new", word = "NOT OWNED" } } },
}
local function filter(host: Host): Menu
	local gap = 6
	local on = kept.filter
	local countW = if host.touch then 82 else 100
	local w = if host.touch then 84 else 110
	local open: Block
	local count = Make.text(host.parent, "Count", "", Theme.type.title, cream)
	count.Position = UDim2.fromOffset(host.x + host.w - countW, host.y)
	count.Size = UDim2.fromOffset(countW, host.h)
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.TextSize = if host.touch then 14 else 18

	local function passes(c: Car): boolean
		for _, row in ROWS do
			local any = false
			local hit = false
			for _, o in row.of do
				if on[o.id] then
					any = true
					local yes = false
					if row.name == "type" then
						yes = c.body == o.id
					elseif row.name == "class" then
						yes = if o.id == "pack" then c.pack ~= nil else c.pack == nil and c.class == o.id
					else
						yes = not c.owned
					end
					hit = hit or yes
				end
			end
			if any and not hit then
				return false
			end
		end
		return true
	end
	local function fill()
		local cars: { Car } = {}
		for _, c in Shop.sortCars(host.cars, kept.order, host.cash()) do
			if passes(c) then
				table.insert(cars, c)
			end
		end
		local n = 0
		for _ in on do
			n += 1
		end
		open.label.Text = if n > 0 then `{word("filter", "FILTER")}  {n}` else word("filter", "FILTER")
		if n > 0 then
			open.heat()
		else
			open.paint(Theme.color.block, Theme.color.lip, cream)
		end
		count.Text = `{#cars} {if #cars == 1 then word("car", "CAR") else word("cars", "CARS")}`
		host.show({ { cars = cars } })
	end

	-- The sheet: a row of chips for each question, answered at once.
	local rowH = if host.touch then Theme.minTarget - 6 else 38
	local step = rowH + (if host.touch then 6 else 8)
	local pad = 10
	local sheetW = host.w
	local sheetH = 2 * pad + (#ROWS + 1) * step - (step - rowH) + Theme.raisedLift
	local sheet = Make.frame(host.parent, "FilterSheet", Theme.color.panel, 0)
	sheet.Active = true
	sheet.Visible = false
	sheet.ZIndex = 40
	sheet.Position = UDim2.fromOffset(host.x, if host.sheetUp then host.y - 8 - sheetH else host.y + host.h + 8)
	sheet.Size = UDim2.fromOffset(sheetW, sheetH)
	Make.corner(sheet, Theme.radius.md)
	Make.stroke(sheet, Theme.color.line, Theme.stroke.hair, 0)
	local repaint: { () -> () } = {}
	local innerW = sheetW - 2 * pad
	for r, row in ROWS do
		local n = #row.of
		local cw = math.floor((innerW - (n - 1) * gap) / n)
		for i, o in row.of do
			local text = if row.name == "class" then shelfWord(o.id) else word("f." .. string.lower(o.id), o.word)
			local b: Block
			b = block(false, sheet, "Chip_" .. o.id, text, pad + (i - 1) * (cw + gap), pad + (r - 1) * step, cw, rowH, function()
				Sound.play("tab")
				on[o.id] = (if on[o.id] then nil else true) :: any
				for _, f in repaint do
					f()
				end
				fill()
			end)
			local function paint()
				local c = if row.name == "class" then classColour(o.id) else Theme.raised.light.foot
				if on[o.id] then
					b.paint(c, darker(c), if row.name == "class" and (o.id == "rare" or o.id == "epic" or o.id == "common") then Color3.new(1, 1, 1) else GOLD.ink)
				else
					b.paint(Theme.color.block, Theme.color.lip, if row.name == "class" and o.id ~= "common" then c else cream)
				end
			end
			table.insert(repaint, paint)
			paint()
		end
	end
	local function toggle()
		Sound.play("tab")
		sheet.Visible = not sheet.Visible
		if host.push then
			host.push(if sheet.Visible then sheetH + 8 else 0)
		end
		if sheet.Visible and not Motion.calm() then
			Motion.arrive(sheet, Vector2.new(0, if host.sheetUp then 16 else -16))
		end
	end
	local half = math.floor((innerW - gap) / 2)
	local footY = pad + #ROWS * step
	block(false, sheet, "Clear", word("clear", "CLEAR"), pad, footY, half, rowH, function()
		Sound.play("tab")
		table.clear(on)
		for _, f in repaint do
			f()
		end
		fill()
	end)
	local done = block(false, sheet, "Done", word("done", "DONE"), pad + half + gap, footY, innerW - half - gap, rowH, toggle)
	done.heat()

	open = block(host.touch, host.parent, "Filter", "", host.x, host.y, w, host.h, toggle)
	local _, nextOrder = orderBlock(host, host.x + w + gap, host.y, fill)
	fill()
	return { keys = { toggle, nextOrder }, seen = function() end }
end

------------------------------------------------------------------
-- The first version: ALL / SEDAN / SUV / ELITE and the order's button.
local FILTERS = { "ALL", "SEDAN", "SUV", "ELITE" }
local ELITE = { epic = true, legendary = true } :: { [string]: boolean }
local function tabs(host: Host): Menu
	local gap = if host.touch then 4 else 6
	local sortW = orderW(host)
	local tabW = math.min(math.floor((host.w - sortW - #FILTERS * gap) / #FILTERS), if host.touch then 62 else 84)
	local bar: TabBar.Bar
	local function fill()
		local cars: { Car } = {}
		for _, c in Shop.sortCars(host.cars, kept.order, host.cash()) do
			local t = kept.tab
			if t == "ALL" or (t == "ELITE" and (c.pack ~= nil or ELITE[c.class] == true)) or c.body == t then
				table.insert(cars, c)
			end
		end
		host.show({ { cars = cars } })
	end
	local function pick(id: string)
		kept.tab = id
		bar.pick(id)
		fill()
	end
	bar = TabBar.new(host.parent, {
		vertical = false, width = tabW, height = host.h, gap = gap,
		raised = true, round = true, pick = Theme.raised.primary, onPick = pick,
	})
	bar.root.Position = UDim2.fromOffset(host.x, host.y)
	local words: { TabBar.Tab } = {}
	for i, id in FILTERS do
		words[i] = { id = id, label = word(string.lower(id), id) }
	end
	bar.set(words)
	bar.pick(kept.tab, true)
	local _, next_ = orderBlock(host, host.x + host.w - sortW, host.y, fill)
	fill()
	local keys: { () -> () } = {}
	for i, id in FILTERS do
		keys[i] = function()
			Sound.play("tab")
			pick(id)
		end
	end
	keys[#FILTERS + 1] = next_
	return { keys = keys, seen = function() end }
end

------------------------------------------------------------------
-- The five of "again more optinos": each one slim row.
------------------------------------------------------------------
local function switch(host: Host): Menu
	local words: { Word } = {
		{ id = "ALL", word = word("all", "ALL") }, { id = "SEDAN", word = word("sedan", "SEDAN") },
		{ id = "SUV", word = word("suv", "SUV") }, { id = "PACK", word = shelfWord("pack") },
	}
	local function fill()
		local t = kept.switch
		host.show({ { cars = pickedCars(host, if t == "PACK" then "pack" else "ALL", if t == "PACK" then "ALL" else t), wide = t == "PACK" } })
	end
	local w = math.min(host.w - orderW(host) - 8, #words * (if host.touch then 62 else 88))
	local set = capsule(host, host.x, w, words, kept.switch, function(id: string)
		kept.switch = id
		fill()
	end)
	local _, order = orderBlock(host, host.x + host.w - orderW(host), host.y, fill)
	fill()
	local keys: { () -> () } = {}
	for i, o in words do
		keys[i] = function()
			set(o.id)
		end
	end
	keys[#words + 1] = order
	return { keys = keys, seen = function() end }
end

-- `gap` between words, `far` how dim each step from the middle is, `slop` a
-- finger's travel that is a swipe (real pixels), `rule` the mark's length.
local MODES = { gap = 22, phoneGap = 16, dim = { 0.35, 0.6, 0.75 }, slop = 18, rule = 16 }
local function modes(host: Host): Menu
	local ids = ranksOf(host.cars)
	table.insert(ids, math.floor(#ids / 2) + 1, "ALL")
	if not table.find(ids, kept.rank) then
		kept.rank = "ALL"
	end
	local gap = if host.touch then MODES.phoneGap else MODES.gap
	local w = host.w - orderW(host) - 10
	local clip = Make.frame(host.parent, "Modes")
	clip.Position = UDim2.fromOffset(host.x, host.y)
	clip.Size = UDim2.fromOffset(w, host.h)
	clip.ClipsDescendants = true
	local strip = Make.frame(clip, "Strip")
	strip.Size = UDim2.fromScale(1, 1)
	local labels: { TextLabel } = {}
	local mids: { number } = {}
	local halves: { number } = {}
	local along = 0
	for i, id in ids do
		local t, tw = plain(host, strip, "Mode_" .. id, if id == "ALL" then word("all", "ALL") else shelfWord(id), if host.touch then 13 else 16, rankColour(id))
		t.Position = UDim2.fromOffset(along, -2)
		labels[i] = t
		mids[i] = along + tw / 2
		halves[i] = tw / 2 + gap / 2
		along += tw + gap
	end
	local rule = Make.frame(clip, "Rule", cream, 0)
	rule.AnchorPoint = Vector2.new(0.5, 1)
	rule.Position = UDim2.fromScale(0.5, 1)
	rule.Size = UDim2.fromOffset(MODES.rule, 3)
	Make.corner(rule, Theme.radius.pill)
	local at = table.find(ids, kept.rank) or 1
	local function show(instant: boolean?)
		local goal = { Position = UDim2.fromOffset(math.floor(w / 2 - mids[at]), 0) }
		if instant then
			strip.Position = goal.Position
		else
			Motion.play(strip, Theme.motion.panel, goal)
		end
		for i, t in labels do
			local far = math.abs(i - at)
			t.TextTransparency = if far == 0 then 0 else MODES.dim[math.min(far, #MODES.dim)]
		end
		rule.BackgroundColor3 = rankColour(ids[at])
	end
	local function fill()
		host.show({ { cars = pickedCars(host, kept.rank, "ALL"), wide = kept.rank ~= "ALL" } })
	end
	local function go(i: number)
		i = math.clamp(i, 1, #ids)
		if i == at then
			return
		end
		Sound.play("tab")
		at = i
		kept.rank = ids[i]
		show()
		fill()
	end
	-- One button over all of it: a tap goes to the word under it, a swipe one on.
	local hit = touchable(host, host.parent, "ModesHit", host.x, host.y, w, host.h, function() end)
	local held: InputObject? = nil
	local from = 0
	hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			held = input
			from = input.Position.X
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		local h = held
		if not h or not (input == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			return
		end
		held = nil
		local dx = input.Position.X - from
		if math.abs(dx) > MODES.slop then
			go(at + (if dx < 0 then 1 else -1))
			return
		end
		local x = (input.Position.X - clip.AbsolutePosition.X) / host.scale - (w / 2 - mids[at])
		for i, m in mids do
			if math.abs(x - m) <= halves[i] then
				go(i)
				return
			end
		end
	end)
	hit.Destroying:Once(function()
		ended:Disconnect()
	end)
	local _, order = orderBlock(host, host.x + host.w - orderW(host), host.y, fill)
	show(true)
	fill()
	return {
		keys = {
			function()
				go(at - 1)
			end,
			function()
				go(at + 1)
			end,
			order,
		},
		seen = function() end,
	}
end

-- The bar's thickness and its gap from the list, a piece's gap, the flag's
-- height and its word's size.
local MAP = { thick = 5, off = 5, gap = 3, flag = 20, size = 12, tall = 0.62 }
local function map(host: Host): Menu
	local e = host.edge
	local root = Make.frame(e.parent, "Map")
	root.Size = UDim2.fromScale(1, 1)
	local pieces: { { bar: Frame, mid: number } } = {}
	local shown: { { id: string, cars: { Car } } } = {}
	local at = 0
	-- How far the bar runs: a share of a PC's list, or a phone's rail as far
	-- as the switch at its end.
	local long = if host.touch then host.w - 3 * KIND_W.phone - 14 else math.floor((e.parent.Size.Y.Offset - e.y) * MAP.tall)
	local flag = Make.frame(root, "Flag", cream, 0)
	flag.ZIndex = 3
	flag.AnchorPoint = if host.touch then Vector2.new(0.5, 1) else Vector2.new(1, 0.5)
	Make.corner(flag, Theme.radius.sm)
	local label = Make.text(flag, "Word", "", Theme.type.label, cream)
	label.TextSize = MAP.size
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.None
	local function light(i: number)
		local g = shown[i]
		if i == at or not g then
			return
		end
		local first = at == 0
		at = i
		for k, p in pieces do
			p.bar.BackgroundTransparency = if k == i then 0 else 0.45
		end
		flag.BackgroundColor3 = if g.id == "common" then Theme.carTile.common.mark elseif g.id == "pack" then ROSE else classColour(g.id)
		label.TextColor3 = if g.id == "rare" or g.id == "epic" or g.id == "common" then Color3.new(1, 1, 1) else GOLD.ink
		label.Text = `{shelfWord(g.id)} {#g.cars}`
		label.Size = UDim2.fromOffset(200, MAP.flag)
		local w = math.ceil(label.TextBounds.X / host.scale) + 14
		label.Size = UDim2.fromScale(1, 1)
		flag.Size = UDim2.fromOffset(w, MAP.flag)
		local mid = pieces[i].mid
		local goal = {
			Position = if host.touch
				then UDim2.fromOffset(e.x + math.floor(math.clamp(mid, w / 2, math.max(long - w / 2, w / 2))), e.y - MAP.off - MAP.thick - 3)
				else UDim2.fromOffset(e.x - MAP.off - MAP.thick - 4, e.y + mid),
		}
		if first then
			flag.Position = goal.Position
		else
			Motion.play(flag, Theme.motion.panel, goal)
		end
	end
	local function fill()
		for _, p in pieces do
			p.bar:Destroy()
		end
		table.clear(pieces)
		local cars: { Car } = {}
		for _, c in host.cars do
			if kept.kind == "ALL" or c.body == kept.kind then
				table.insert(cars, c)
			end
		end
		shown = Shop.shelves(cars)
		local groups: { Group } = {}
		local n = 0
		for i, g in shown do
			groups[i] = { title = shelfWord(g.id), class = g.id, wide = g.id == "pack" or g.id == "legendary", cars = g.cars }
			n += #g.cars
		end
		-- A piece as long as the class has cars, none too short to see.
		local least = 12
		local free = long - (#shown - 1) * MAP.gap - #shown * least
		local along = 0
		for i, g in shown do
			local size = least + math.floor(free * #g.cars / math.max(n, 1))
			local bar = Make.frame(root, "Piece_" .. g.id, if g.id == "common" then Theme.carTile.common.mark else rankColour(g.id), 0)
			bar.Position = if host.touch then UDim2.fromOffset(e.x + along, e.y - MAP.off - MAP.thick) else UDim2.fromOffset(e.x - MAP.off - MAP.thick, e.y + along)
			bar.Size = if host.touch then UDim2.fromOffset(size, MAP.thick) else UDim2.fromOffset(MAP.thick, size)
			Make.corner(bar, Theme.radius.pill)
			pieces[i] = { bar = bar, mid = along + size / 2 }
			along += size + MAP.gap
		end
		at = 0
		host.show(groups)
		light(1)
	end
	-- A finger or the mouse on the bar takes the list there, and along it.
	local reach = if host.touch then Theme.minTarget else 28
	local hit = Instance.new("TextButton")
	hit.Name = "MapHit"
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.BackgroundTransparency = 1
	hit.AnchorPoint = if host.touch then Vector2.new(0, 1) else Vector2.new(1, 0)
	hit.Position = UDim2.fromOffset(e.x, e.y)
	hit.Size = if host.touch then UDim2.fromOffset(long, reach) else UDim2.fromOffset(reach, long)
	Make.solid(hit)
	hit.Parent = root
	local held: InputObject? = nil
	local function to(input: InputObject)
		local v = if host.touch then (input.Position.X - hit.AbsolutePosition.X) / host.scale else (input.Position.Y - hit.AbsolutePosition.Y) / host.scale
		local best, least = 1, math.huge
		for i, p in pieces do
			local half = (if host.touch then p.bar.Size.X.Offset else p.bar.Size.Y.Offset) / 2
			local d = math.abs(v - p.mid) - half
			if d < least then
				best, least = i, d
			end
		end
		if best ~= at then
			Sound.play("tick")
			host.jump(best)
			light(best)
		end
	end
	hit.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			held = input
			to(input)
		end
	end)
	local moved = UserInputService.InputChanged:Connect(function(input: InputObject)
		local h = held
		if h and (input == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			to(input)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		local h = held
		if h and (input == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			held = nil
		end
	end)
	hit.Destroying:Once(function()
		moved:Disconnect()
		ended:Disconnect()
	end)
	kindSwitch(host, if host.touch then host.x + host.w - 3 * KIND_W.phone else host.x, fill)
	fill()
	local keys: { () -> () } = {}
	for i = 1, 6 do
		keys[i] = function()
			if shown[i] then
				Sound.play("tab")
				host.jump(i)
				light(i)
			end
		end
	end
	return { keys = keys, seen = light }
end

local function line(host: Host): Menu
	local ids = ranksOf(host.cars)
	table.insert(ids, 1, "ALL")
	if not table.find(ids, kept.rank) then
		kept.rank = "ALL"
	end
	local size = if host.touch then 12 else 15
	local free = host.w - orderW(host) - 10
	local rule = Make.frame(host.parent, "Rule", cream, 0)
	rule.AnchorPoint = Vector2.new(0, 1)
	Make.corner(rule, Theme.radius.pill)
	local labels: { TextLabel } = {}
	local wides: { number } = {}
	local all = 0
	for i, id in ids do
		labels[i], wides[i] = plain(host, host.parent, "Line_" .. id, if id == "ALL" then word("all", "ALL") else shelfWord(id), size, rankColour(id))
		all += wides[i]
	end
	-- Spread as far as they like, closer where the row is short.
	local gap = math.clamp((free - all) / #ids, 4, if host.touch then 14 else 20)
	local at = table.find(ids, kept.rank) or 1
	local xs: { number } = {}
	local function show(instant: boolean?)
		for i, t in labels do
			t.TextTransparency = if i == at then 0 else 0.4
		end
		rule.BackgroundColor3 = rankColour(ids[at])
		local goal = { Position = UDim2.fromOffset(xs[at], host.y + host.h), Size = UDim2.fromOffset(wides[at], 2) }
		if instant then
			rule.Position = goal.Position
			rule.Size = goal.Size
		else
			Motion.play(rule, Theme.motion.panel, goal)
		end
	end
	local function fill()
		host.show({ { cars = pickedCars(host, kept.rank, "ALL"), wide = kept.rank ~= "ALL" } })
	end
	local keys: { () -> () } = {}
	local along = host.x
	for i, id in ids do
		xs[i] = math.floor(along)
		labels[i].Position = UDim2.fromOffset(xs[i], host.y - 1)
		local function go()
			if at ~= i then
				Sound.play("tab")
				at = i
				kept.rank = id
				show()
				fill()
			end
		end
		keys[i] = go
		local b = touchable(host, host.parent, "Pick_" .. id, xs[i] - math.floor(gap / 2), host.y, math.floor(wides[i] + gap), host.h, go)
		Hover.watch(b, function(over: boolean)
			labels[i].TextTransparency = if i == at or over then 0 else 0.4
		end)
		along += wides[i] + gap
	end
	orderBlock(host, host.x + host.w - orderW(host), host.y, fill)
	show(true)
	fill()
	return { keys = keys, seen = function() end }
end

local function chips(host: Host): Menu
	local gap = 6
	local order = ranksOf(host.cars)
	table.insert(order, 1, "ALL")
	if not table.find(order, kept.rank) then
		kept.rank = "ALL"
	end
	local kindW = if host.touch then 76 else 96
	local rankW = if host.touch then 84 else 108
	local kind: Block
	local rank: Block
	local function fill()
		kind.label.Text = kindWord(kept.kind)
		if kept.kind == "ALL" then
			kind.paint(Theme.color.block, Theme.color.lip, cream)
		else
			local light = Theme.raised.light
			kind.paint(light.foot, light.lip, light.ink)
		end
		if kept.rank == "ALL" then
			rank.label.Text = word("allclasses", "ALL CLASSES")
			rank.paint(Theme.color.block, Theme.color.lip, cream)
		else
			local c = if kept.rank == "pack" then ROSE else classColour(kept.rank)
			rank.label.Text = shelfWord(kept.rank)
			rank.paint(c, darker(c), Theme.carTile[kept.rank].ink)
		end
		host.show({ { cars = pickedCars(host, kept.rank, kept.kind), wide = kept.rank ~= "ALL" } })
	end
	local function nextKind()
		Sound.play("tab")
		kept.kind = KINDS[(table.find(KINDS, kept.kind) or 1) % #KINDS + 1]
		fill()
	end
	local function nextRank()
		Sound.play("tab")
		kept.rank = order[(table.find(order, kept.rank) or 1) % #order + 1]
		fill()
	end
	kind = block(host.touch, host.parent, "Kind", "", host.x, host.y, kindW, host.h, nextKind)
	rank = block(host.touch, host.parent, "Rank", "", host.x + kindW + gap, host.y, rankW, host.h, nextRank)
	local _, nextOrder = orderBlock(host, host.x + kindW + rankW + 2 * gap, host.y, fill)
	fill()
	return { keys = { nextKind, nextRank, nextOrder }, seen = function() end }
end

local MENUS = {
	ranks = ranks, types = types, lists = lists, shelves = shelves, picks = picks, price = price, filter = filter, tabs = tabs,
	switch = switch, modes = modes, map = map, line = line, chips = chips,
} :: { [string]: (Host) -> Menu }

function DealerMenus.build(look: string, host: Host): Menu
	return (MENUS[look] or ranks)(host)
end

return DealerMenus
