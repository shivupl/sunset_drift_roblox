--!strict
-- How the dealership's cars are found: the row over its list (a PC's at the
-- right, a phone's rail), in the versions the owner is choosing from
-- (2026-12-24, of the tabs and the order's button: "not bad but not great
-- either.... need you to go a different direction. with both the sorting
-- /filtering as well as the card effects"). In Studio and for a playtest
-- account a button on the page walks them; the attribute DealerMenu on the
-- LocalPlayer holds the pick, the first one where there is none.
--   Three with tabs out of the list's edge by its top corner (EdgeTabs; the
--   owner, the same day: "some variant where some filter/sorting can happen in
--   side tabs"), along the rail's head on a phone:
--   ranks    a tab per class in its colour; type and order in the row
--   types    ALL / SEDAN / SUV / CAN BUY, each with its picture; HIGH PRICE
--            and LOW PRICE in the row
--   lists    the collections (picks') as narrow spines; the picked one's name
--            and the order in the row
--   shelves  every car at once, on a shelf per class, the dearest first; the
--            row's buttons go to a shelf, and light as it comes by
--   picks    collections (ShopConfig.carPicks), one at a time, its name large
--            between two arrows: FOR YOU, STREET LEGENDS, BIG 4X4 ...
--   price    a slider: the cars up to a price, the cash in hand marked on it
--   filter   a FILTER sheet (type, class, what is yours to have) and an order
--   tabs     2026-12-24's first: ALL / SEDAN / SUV / ELITE and the order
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
local Hover = require(UI.Parent:WaitForChild("Hover"))

local DealerMenus = {}

DealerMenus.MENU = "DealerMenu"
DealerMenus.LOOKS = { "ranks", "types", "lists", "shelves", "picks", "price", "filter", "tabs" }

export type Car = { id: string, price: number, body: string, class: string, owned: boolean?, pack: string? }
-- `title`: its heading's word (nil: no heading), `class` the colour of it;
-- `wide`: on a PC, a row its cars do not fill is filled with larger tiles.
export type Group = { title: string?, class: string?, wide: boolean?, cars: { Car } }
export type Host = {
	touch: boolean,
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
	-- The order the `tabs` version keeps for the session.
	sorted: () -> string,
	sort: () -> string,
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
	cap.MaxTextSize = if touch then Theme.type.label.size else Theme.type.label.size + 2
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
		local heads = { can = word("canbuy", "YOU CAN BUY"), near = word("nextup", "NEXT UP"), pack = shelfWord("pack") } :: { [string]: string }
		local tone = { can = "owned", near = "legendary", pack = "pack" } :: { [string]: string }
		for _, g in Shop.forYou(host.cars, host.cash()) do
			table.insert(groups, { title = heads[g.id], class = tone[g.id], cars = g.cars })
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
		cap.MaxTextSize = math.floor(host.h * 0.6)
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
local KINDS = { "ALL", "SEDAN", "SUV" }
local function kindWord(id: string): string
	return if id == "ALL" then word("alltypes", "ALL TYPES") else word(string.lower(id), id)
end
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
-- A PC's tabs: a class's, a type's with its picture, a collection's spine;
-- a phone's height on the rail's head. `size` the word's.
local EDGE = {
	rank = { w = 96, h = 40, size = 15 },
	type = { w = 84, h = 66, size = 14 },
	spine = { w = 34, h = 92, size = 17 },
	gap = 5,
	-- `order`: the order's button, at the end of a phone's tabs.
	phone = { h = 30, tall = 44, gap = 4, size = 12, order = 92 },
	-- The type tabs' cars.
	pictures = { SEDAN = "kamri07", SUV = "kruzer300" } :: { [string]: string },
}
-- `room`: how far a phone's tabs run.
local function edgeTabs(host: Host, list: { EdgeTabs.Tab }, kind: { w: number, h: number, size: number }, tall: boolean, spine: boolean, room: number, onPick: (id: string) -> ()): EdgeTabs.Bar
	local e = host.edge
	local ph = EDGE.phone
	return EdgeTabs.new(e.parent, {
		edge = if host.touch then "top" else "left",
		x = e.x, y = e.y,
		w = if host.touch then math.min(math.floor((room - (#list - 1) * ph.gap) / #list), 84) else kind.w,
		h = if host.touch then (if tall then ph.tall else ph.h) else kind.h,
		gap = if host.touch then ph.gap else EDGE.gap,
		size = if host.touch then ph.size else kind.size,
		touch = host.touch, spine = spine and not host.touch,
		tabs = list, onPick = onPick,
	})
end
-- The order's button, walking ORDERS.
local ORDERS = { "high", "low", "reach" }
local ORDER_WORD = { high = "HIGH PRICE", low = "LOW PRICE", reach = "CAN BUY FIRST" } :: { [string]: string }
local function orderWord(host: Host): string
	local how = word("order." .. kept.order, ORDER_WORD[kept.order])
	return if host.touch then how else `{word("sortby", "SORT:")} {how}`
end
local function orderBlock(host: Host, x: number, y: number, w: number, fill: () -> ()): (Block, () -> ())
	local b: Block
	local function go()
		Sound.play("tab")
		kept.order = ORDERS[(table.find(ORDERS, kept.order) or 1) % #ORDERS + 1]
		b.label.Text = orderWord(host)
		fill()
	end
	b = block(host.touch, host.parent, "Order", orderWord(host), x, y, w, host.h, go)
	return b, go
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
	local list: { EdgeTabs.Tab } = { { id = "ALL", word = word("all", "ALL") } }
	-- Dearest first, the packs' over them; only the classes there are.
	local has: { [string]: boolean } = {}
	for _, c in host.cars do
		has[if c.pack then "pack" else c.class] = true
	end
	for _, id in { "pack", "legendary", "epic", "rare", "common" } do
		if has[id] then
			local look = Theme.carTile[id]
			-- The packs' rose, not their gold: that is the legendary's beside it.
			local colour = if id == "pack" then look.metal.Keypoints[2].Value else look.mark
			table.insert(list, { id = id, word = shelfWord(id), colour = colour, ink = look.ink, run = if id == "pack" then look.metal else nil })
		end
	end
	if not has[kept.rank] then
		kept.rank = "ALL"
	end
	local function fill()
		local cars: { Car } = {}
		for _, c in Shop.sortCars(host.cars, kept.order, host.cash()) do
			local rank = if c.pack then "pack" else c.class
			if (kept.rank == "ALL" or rank == kept.rank) and (kept.kind == "ALL" or c.body == kept.kind) then
				table.insert(cars, c)
			end
		end
		host.show({ { cars = cars, wide = kept.rank ~= "ALL" } })
	end
	local bar: EdgeTabs.Bar
	local function pick(id: string)
		Sound.play("tab")
		kept.rank = id
		bar.pick(id)
		fill()
	end
	bar = edgeTabs(host, list, EDGE.rank, false, false, host.edge.w, pick)
	bar.pick(kept.rank, true)

	-- A phone's six tabs fill their row: these two stand over it, small, at the
	-- left, clear of most of the car.
	local gap = 6
	local ph = EDGE.phone
	local x = if host.touch then host.edge.x else host.x
	local y = if host.touch then host.edge.y - ph.h - 18 - host.h - Theme.raisedLift else host.y
	local full = if host.touch then 2 * ph.order + gap else host.w
	local w = math.floor((full - gap) * (if host.touch then 0.5 else 0.42))
	local kind: Block
	kind = block(host.touch, host.parent, "Kind", kindWord(kept.kind), x, y, w, host.h, function()
		Sound.play("tab")
		kept.kind = KINDS[(table.find(KINDS, kept.kind) or 1) % #KINDS + 1]
		kind.label.Text = kindWord(kept.kind)
		fill()
	end)
	orderBlock(host, x + w + gap, y, full - w - gap, fill)
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

local function types(host: Host): Menu
	local function picture(id: string): string?
		local art = Make.painted[EDGE.pictures[id]]
		return art and art.image
	end
	local list: { EdgeTabs.Tab } = {
		{ id = "ALL", word = word("cars", "CARS"), big = tostring(#host.cars) },
		{ id = "SEDAN", word = word("sedan", "SEDAN"), picture = picture("SEDAN") },
		{ id = "SUV", word = word("suv", "SUV"), picture = picture("SUV") },
		{ id = "CAN", word = word("f.can", "CAN BUY"), picture = Make.art.coin },
	}
	local gap = 6
	local w = math.floor((host.w - gap) / 2)
	local onRow: Block? = nil
	local sorts: { [string]: Block } = {}
	local function fill()
		-- The two orders there are here.
		local how = if kept.order == "low" then "low" else "high"
		if onRow then
			onRow.label.Text = word("order." .. how, ORDER_WORD[how])
		end
		for id, b in sorts do
			if id == how then
				local light = Theme.raised.light
				b.paint(light.foot, light.lip, light.ink)
			else
				b.paint(Theme.color.block, Theme.color.lip, cream)
			end
		end
		local cars: { Car } = {}
		for _, c in Shop.sortCars(host.cars, how, host.cash()) do
			local t = kept.type
			if t == "ALL" or c.body == t or (t == "CAN" and c.pack == nil and not c.owned and c.price <= host.cash()) then
				table.insert(cars, c)
			end
		end
		host.show({ { cars = cars } })
	end
	if host.touch then
		-- One button at the end of the tabs, from one order to the other.
		onRow = block(true, host.parent, "Sort", "", host.edge.x + host.edge.w - EDGE.phone.order, host.y, EDGE.phone.order, host.h, function()
			Sound.play("tab")
			kept.order = if kept.order == "low" then "high" else "low"
			fill()
		end)
	else
		for i, id in { "high", "low" } do
			sorts[id] = block(false, host.parent, "Sort_" .. id, word("order." .. id, ORDER_WORD[id]), host.x + (i - 1) * (w + gap), host.y, w, host.h, function()
				Sound.play("tab")
				kept.order = id
				fill()
			end)
		end
	end
	local bar: EdgeTabs.Bar
	local function pick(id: string)
		Sound.play("tab")
		kept.type = id
		bar.pick(id)
		fill()
	end
	bar = edgeTabs(host, list, EDGE.type, true, false, host.edge.w - EDGE.phone.order - 8, pick)
	bar.pick(kept.type, true)
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

-- A collection's name, short enough for its tab.
local SPINE = { foryou = "FOR YOU", legends = "LEGENDS", big = "4X4", luxury = "LUXURY", all = "ALL" } :: { [string]: string }
local function lists(host: Host): Menu
	local all = ShopConfig.carPicks
	local list: { EdgeTabs.Tab } = {}
	for i, p in all do
		list[i] = { id = p.id, word = word("spine." .. p.id, SPINE[p.id] or p.name) }
	end
	-- The picked one's name at the head of a PC's list; a phone's tab says it.
	local orderW = if host.touch then EDGE.phone.order else math.floor(host.w * 0.44)
	local title = Make.text(host.parent, "Title", "", Theme.type.hero, cream)
	title.Position = UDim2.fromOffset(host.x + 4, host.y)
	title.Size = UDim2.fromOffset(host.w - orderW - 14, host.h)
	title.Visible = not host.touch
	title.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = 28
	cap.Parent = title
	local order: Block
	local function fill()
		local pick = all[kept.pick]
		title.Text = word("pick." .. pick.id, pick.name)
		-- FOR YOU has an order of its own.
		order.root.Visible = pick.id ~= "foryou"
		host.show(collection(host, pick, kept.order))
	end
	order = orderBlock(host, (if host.touch then host.edge.x + host.edge.w else host.x + host.w) - orderW, host.y, orderW, fill)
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
	bar = edgeTabs(host, list, EDGE.spine, false, true, host.edge.w - EDGE.phone.order - 8, pick)
	bar.pick(all[kept.pick].id, true)
	fill()
	return { keys = keysOf(list, pick), seen = function() end }
end

------------------------------------------------------------------
local ROWS = {
	{ name = "type", of = { { id = "SEDAN", word = "SEDAN" }, { id = "SUV", word = "SUV" } } },
	{ name = "class", of = { { id = "common", word = "COMMON" }, { id = "rare", word = "RARE" }, { id = "epic", word = "EPIC" }, { id = "legendary", word = "LEGENDARY" }, { id = "pack", word = "EXCLUSIVE" } } },
	{ name = "have", of = { { id = "can", word = "CAN BUY" }, { id = "new", word = "NOT OWNED" } } },
}
local function filter(host: Host): Menu
	local gap = 6
	local on = kept.filter
	local countW = if host.touch then 82 else 100
	local w = math.floor((host.w - countW - 2 * gap) / 2)
	local open: Block
	local order: Block
	local count = Make.text(host.parent, "Count", "", Theme.type.title, cream)
	count.Position = UDim2.fromOffset(host.x + host.w - countW, host.y)
	count.Size = UDim2.fromOffset(countW, host.h)
	count.TextXAlignment = Enum.TextXAlignment.Right
	count.TextSize = if host.touch then 16 else 21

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
					elseif o.id == "can" then
						yes = c.pack == nil and not c.owned and c.price <= host.cash()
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
		order.label.Text = `{word("sortby", "SORT:")} {word("order." .. kept.order, ORDER_WORD[kept.order])}`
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

	local function nextOrder()
		Sound.play("tab")
		kept.order = ORDERS[(table.find(ORDERS, kept.order) or 1) % #ORDERS + 1]
		fill()
	end
	open = block(host.touch, host.parent, "Filter", "", host.x, host.y, w, host.h, toggle)
	order = block(host.touch, host.parent, "Order", "", host.x + w + gap, host.y, w, host.h, nextOrder)
	fill()
	return { keys = { toggle, nextOrder }, seen = function() end }
end

------------------------------------------------------------------
-- The first version: ALL / SEDAN / SUV / ELITE and the order's button.
local FILTERS = { "ALL", "SEDAN", "SUV", "ELITE" }
local ELITE = { epic = true, legendary = true } :: { [string]: boolean }
local SORT_WORDS = { low = "LOW PRICE", high = "HIGH PRICE", reach = "CAN BUY" } :: { [string]: string }
local function tabs(host: Host): Menu
	local gap = if host.touch then 4 else 8
	local sortW = if host.touch then 88 else 122
	local tabW = math.floor((host.w - sortW - #FILTERS * gap) / #FILTERS)
	if host.touch then
		tabW = math.min(tabW, 78)
	end
	local bar: TabBar.Bar
	local function fill()
		local cars: { Car } = {}
		for _, c in Shop.sortCars(host.cars, host.sorted(), host.cash()) do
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
	local sort: Block
	local function next_()
		Sound.play("tab")
		local how = host.sort()
		sort.label.Text = word("sort." .. how, SORT_WORDS[how] or how)
		fill()
	end
	local how = host.sorted()
	sort = block(host.touch, host.parent, "Sort", word("sort." .. how, SORT_WORDS[how] or how), host.x + #FILTERS * (tabW + gap), host.y, sortW, host.h, next_)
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

local MENUS = { ranks = ranks, types = types, lists = lists, shelves = shelves, picks = picks, price = price, filter = filter, tabs = tabs } :: { [string]: (Host) -> Menu }

function DealerMenus.build(look: string, host: Host): Menu
	return (MENUS[look] or ranks)(host)
end

return DealerMenus
