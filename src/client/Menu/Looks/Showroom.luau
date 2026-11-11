--!strict
-- SHOWROOM: the car picker's two panels (the owner's favourite of its
-- looks), the menu's CARS and the store's pages (PLATES since 2026-10-12,
-- TODAY, CASE and PASSES since the store, 2026-11-11; of PICKER, SHOWROOM and
-- FRAME tried, "lets go with showroom for the cars menu"; of the RAIL and
-- SEGMENT ways to the pages and the STAGE and BUTTON CUSTOMIZE tried,
-- "go with showroom segment stage"). On the left the subject: its name,
-- chip and star over it, on a lit stage (the page draws the car with its
-- stats, or the plate), IN USE when you are in the car, CUSTOMIZE as a
-- dark pill with a green ring at the stage's bottom right, and the action
-- (SPAWN, BUY). On the right the page: a CARS | PLATES switch in the
-- header with the count and close beside it, the sub-tabs with a search
-- beside them, the page's form (the plates' field) and its items: the
-- picker's wide cards for cars, the blocks for plates. SETTINGS keeps the
-- screen's layout.
local Client = script.Parent.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local CarArt = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Hover = require(Client:WaitForChild("Hover"))
local Page = require(script.Parent.Parent:WaitForChild("Page"))

local Showroom = {}

-- A PC's frame, drawing pixels at the 1280x664 reference (Parts.REF_PC),
-- before `shrink`. The owner, 2026-11-09, of the first PC pass's panels
-- (1232 wide, the whole height): "its taking up too much space"; of the
-- COMPACT (82%, centred), SIDE (docked left) and FULL sizes tried and a
-- SIZE - / + tester, 2026-11-10: "95% looks good" (on FULL). So FULL's
-- panels drawn 5% smaller, no taller than its 612, centred.
--   width, left  the two panels' width together, the subject panel's;
--                SETTINGS (the BOARD) keeps `width` for its four columns.
--   shrink       how much smaller everything is drawn.
--   maxH         the panels' height at most.
--   margin       the room kept clear under them (the key legend's 40 px
--                strip went the same day: "remove this").
--   cards, cardH, blocks, searchW  the cars' cards across and their height,
--                the plates' blocks across, the search's width.
Showroom.PC = {
	width = 1232,
	left = 380,
	shrink = 0.95,
	maxH = 612,
	margin = 12,
	cards = 3,
	cardH = 138,
	blocks = 5,
	searchW = 180,
}

-- A layout's root drawn `shrink` of its size: its scale shrinks and its
-- room in drawing pixels grows to match. Returns the new scale and room.
function Showroom.shrinkRoot(root: Frame, screen: Vector2, scale: number, shrink: number): (number, Vector2)
	local s = scale * shrink
	local room = screen / s
	root.Size = UDim2.fromOffset(room.X, room.Y)
	local us = root:FindFirstChildOfClass("UIScale")
	if us then
		us.Scale = s
	end
	return s, room
end

-- A phone's header has room for every Arabic word with up to this many
-- pages; with more (the store's four) only the page showing wears its
-- Arabic, and the count beside the switch goes (Showroom.build).
local PHONE_FULL_TABS = 2

-- The pages' switch: a dark track, the page showing a green half with its
-- Arabic. The pages are the header's (ctx.tabs: the showing page's group,
-- CARS alone or the store's TODAY | PLATES | CASE | PASSES). Returns its
-- painter (the page showing lit).
function Showroom.switch(parent: GuiObject, ctx: Types.Ctx): () -> ()
	local touch = ctx.touch
	local tight = touch and #ctx.tabs > PHONE_FULL_TABS
	type Half = { b: TextButton, word: TextLabel, ar: TextLabel }
	local halves: { [string]: Half } = {}
	local track = Kit.frame(parent, "Switch", Color3.new(0, 0, 0), 0.55)
	track.AutomaticSize = Enum.AutomaticSize.X
	track.Size = UDim2.fromOffset(0, if touch then 34 else 40)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromScale(0, 0.5)
	Kit.corner(track, 10)
	Kit.stroke(track, Color3.new(1, 1, 1), 1, 0.92)
	Kit.pad(track, 3, 3, 3, 3)
	Kit.list(track, false, 2, Enum.VerticalAlignment.Center)
	for i, d in ctx.tabs do
		local id = d.id
		do
			local b = Instance.new("TextButton")
			b.Name = "Half_" .. id
			b.LayoutOrder = i
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.Text = ""
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			b.BackgroundTransparency = 1
			b.AutomaticSize = Enum.AutomaticSize.X
			b.Size = UDim2.fromScale(0, 1)
			Kit.corner(b, 8)
			Kit.pad(b, 0, if touch then 12 else 14, 0, if touch then 12 else 14)
			Kit.list(b, false, 6, Enum.VerticalAlignment.Center)
			local word = Kit.text(b, "Word", d.label, if touch then 14 else 17, Enum.FontWeight.Heavy, true)
			word.AutomaticSize = Enum.AutomaticSize.X
			word.Size = UDim2.fromScale(0, 1)
			word.TextTruncate = Enum.TextTruncate.None
			local ar = Kit.text(b, "Arabic", d.arabic, Parts.arabicSize(if touch then 11 else 13), Enum.FontWeight.Bold, false, Parts.C.sand)
			ar.LayoutOrder = 1
			ar.AutomaticSize = Enum.AutomaticSize.X
			ar.Size = UDim2.fromScale(0, 1)
			ar.TextTruncate = Enum.TextTruncate.None
			b.Activated:Connect(function()
				if not ctx.busy() then
					ctx.act.tab(id)
				end
			end)
			b.Parent = track
			halves[id] = { b = b, word = word, ar = ar }
			-- Under a PC's pointer the idle half's word lifts to white.
			Hover.watch(b, function(over: boolean)
				if b.BackgroundTransparency == 1 then
					word.TextColor3 = if over then Kit.C.text else Kit.C.tabInk
				end
			end)
		end
	end
	return function()
		local id = ctx.tab()
		for key, hf in halves do
			local on = key == id
			hf.b.BackgroundTransparency = if on then 0 else 1
			local g = hf.b:FindFirstChildOfClass("UIGradient")
			if g then
				g:Destroy()
			end
			if on then
				Kit.gradient(hf.b, Kit.C.greenTop, Kit.C.greenBottom)
			end
			hf.word.TextColor3 = if on then Kit.C.inUseInk else Kit.C.tabInk
			hf.ar.TextColor3 = if on then Kit.C.inUseInk else Parts.C.sand
			hf.ar.Visible = on or not tight
		end
	end
end

-- A CUSTOMIZE: the garage's icon in green and the word.
function Showroom.customizeInner(parent: GuiObject, size: number, iconSize: number)
	local row = Kit.frame(parent, "Row")
	row.Size = UDim2.fromScale(1, 1)
	row.ZIndex = parent.ZIndex + 1
	local l = Kit.list(row, false, 6, Enum.VerticalAlignment.Center)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local icon = Parts.icon(row, Parts.TOPBAR_ICON.garage, iconSize, Kit.C.green, Parts.TOPBAR_ICONS)
	icon.ZIndex = row.ZIndex
	local t = Kit.text(row, "Label", "CUSTOMIZE", size, Enum.FontWeight.ExtraBold, true)
	t.LayoutOrder = 1
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromScale(0, 1)
	t.TextTruncate = Enum.TextTruncate.None
	t.ZIndex = row.ZIndex
end

function Showroom.build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local root, room = Parts.root(gui, ctx, "Showroom")
	local scale = Parts.scaleFor(touch, ctx.screen)
	local pc = Showroom.PC
	if not touch then
		scale, room = Showroom.shrinkRoot(root, ctx.screen, scale, pc.shrink)
	end
	local w = if touch then math.min(748, room.X - 16) else math.min(pc.width, room.X - 48)
	-- Under the phone's top row, which stays up (ctx.top).
	local y0 = (if touch then 8 else 12) + math.ceil(ctx.top or 0)
	local roomH = room.Y - y0 - (if touch then 8 else pc.margin)
	local h = if touch then roomH else math.min(roomH, pc.maxH)
	-- A shorter frame sits in the middle of the room under the top row.
	if not touch then
		y0 += math.floor((roomH - h) / 2)
	end
	local gap = if touch then 8 else 10
	local leftW = if touch then 262 else pc.left
	local x0 = math.floor((room.X - w) / 2)
	local pad = if touch then 10 else 16
	local actionH = if touch then 44 else 52

	local px = x0

	------------------------------------------------------------------
	-- The subject.
	local leftFrame, left = Kit.panel(root, "Picked", if touch then 14 else 16)
	leftFrame.Position = UDim2.fromOffset(px, y0)
	leftFrame.Size = UDim2.fromOffset(leftW, h)
	Kit.pad(left, pad, pad, pad, pad)
	Kit.list(left, true, if touch then 8 else 12)

	local innerW = leftW - 2 * pad
	-- CARS draws the car's stats in a row at its stage's foot (Cars.stage's
	-- rowH); the box is the room over that row, down from the head to the
	-- action. PLATES has no row: its box is the whole stage (refresh).
	local under = Page.stageFoot(touch) + 6

	-- The name, chip and star in a row over the box.
	local head = Kit.frame(left, "Head")
	head.LayoutOrder = 1
	head.Size = UDim2.new(1, 0, 0, if touch then 32 else 36)
	Kit.list(head, false, 8, Enum.VerticalAlignment.Center)
	local name = Kit.text(head, "Name", "", if touch then 17 else 22, Enum.FontWeight.Heavy, true)
	name.LayoutOrder = 1
	name.Size = UDim2.fromScale(0, 1)
	Kit.fill(name)
	local chipHolder = Kit.frame(head, "Drive")
	chipHolder.LayoutOrder = 2
	chipHolder.AutomaticSize = Enum.AutomaticSize.X
	chipHolder.Size = UDim2.fromOffset(0, if touch then 19 else 22)
	local chip: Frame? = nil
	local chipText = ""
	local star = Kit.iconButton(head, "Fav", CarArt.starLine, if touch then 32 else 36)
	star.LayoutOrder = 3
	star.Activated:Connect(function()
		local fn = ctx.act.star
		if fn and not ctx.busy() then
			fn()
		end
	end)
	local starIcon = star:FindFirstChild("Icon") :: ImageLabel

	-- The stage: the page draws the subject in it (Cars.stage, Plates.stage)
	-- over the box, its stats in the row under it; the IN USE tag over the
	-- box's top left, CUSTOMIZE in its bottom right.
	local stage = Kit.frame(left, "Stage")
	stage.LayoutOrder = 2
	stage.Size = UDim2.fromScale(1, 0)
	Kit.fill(stage)
	-- A framed stage box (F1 from the canvas's row F; of its looks tried,
	-- the owner, 2026-10-12: "lets just go with the original f1
	-- background"): the panel's graphite, a hairline round it.
	local box = Kit.frame(stage, "Box", Kit.C.tileBottom, 0.1)
	box.Size = UDim2.new(1, 0, 1, -under)
	box.ZIndex = 0
	Kit.corner(box, 10)
	Kit.stroke(box, Color3.new(1, 1, 1), 1, 0.9)
	Kit.gradient(box, Kit.C.tileTop, Kit.C.tileBottom)
	local inUse = Kit.inUse(stage, if touch then 18 else 22, if touch then 9 else 11)
	inUse.Position = UDim2.fromOffset(6, 6)
	inUse.ZIndex = 5
	inUse.Visible = false
	local pill = Instance.new("TextButton")
	pill.Name = "Customize"
	pill.AutoButtonColor = false
	pill.Text = ""
	pill.BorderSizePixel = 0
	pill.BackgroundColor3 = Kit.C.chip
	pill.BackgroundTransparency = 0.14
	-- In the box's bottom right, a phone's and a PC's (the ui-polish pass
	-- had a PC's in the top right; the owner, 2026-11-09: "i liked how the
	-- customize thing was on the bottom before").
	local pillIn = if touch then 6 else 8
	pill.AnchorPoint = Vector2.new(1, 1)
	pill.Position = UDim2.new(1, -pillIn, 1, -(under + pillIn))
	pill.Size = UDim2.fromOffset(if touch then 108 else 128, if touch then 26 else 30)
	pill.ZIndex = 5
	Kit.corner(pill, if touch then 13 else 15)
	Kit.stroke(pill, Kit.C.green, 1, 0.3)
	Showroom.customizeInner(pill, if touch then 9 else 11, if touch then 22 else 26)
	pill.Parent = stage
	pill.Visible = ctx.act.customize ~= nil
	pill.Activated:Connect(function()
		local fn = ctx.act.customize
		if fn and not ctx.busy() then
			fn()
		end
	end)
	Hover.watch(pill, function(over: boolean)
		pill.BackgroundTransparency = if over then 0 else 0.14
	end)

	-- The action.
	local foot = Kit.frame(left, "Foot")
	foot.LayoutOrder = 3
	foot.Size = UDim2.new(1, 0, 0, actionH)
	local action = Parts.action(foot, ctx, innerW, actionH, if touch then 15 else 19)

	------------------------------------------------------------------
	-- The page.
	local rightX = px + leftW + gap
	local rightW = x0 + w - rightX
	local rightFrame, right = Kit.panel(root, "Cars", if touch then 14 else 16)
	rightFrame.Position = UDim2.fromOffset(rightX, y0)
	rightFrame.Size = UDim2.fromOffset(rightW, h)
	if touch then
		Kit.pad(right, 10, 12, 10, 12)
	else
		Kit.pad(right, 16, 16, 16, 16)
	end
	Kit.list(right, true, if touch then 8 else 12)
	local inner = rightW - (if touch then 24 else 32)

	local headH = if touch then 36 else 44
	local header = Kit.frame(right, "Header")
	header.LayoutOrder = 1
	header.Size = UDim2.new(1, 0, 0, headH)
	Kit.list(header, false, 8, Enum.VerticalAlignment.Center)
	-- The pages' switch.
	local titleHolder = Kit.frame(header, "TitleHolder")
	titleHolder.LayoutOrder = 1
	titleHolder.AutomaticSize = Enum.AutomaticSize.X
	titleHolder.Size = UDim2.fromOffset(0, headH)
	local paintNav = Showroom.switch(titleHolder, ctx)
	local spacer = Kit.frame(header, "Spacer")
	spacer.LayoutOrder = 2
	spacer.Size = UDim2.fromOffset(0, 1)
	Kit.fill(spacer)
	local count = Kit.text(header, "Count", "", if touch then 11 else 13, Enum.FontWeight.SemiBold, false, Kit.C.sub)
	count.LayoutOrder = 3
	count.AutomaticSize = Enum.AutomaticSize.X
	count.Size = UDim2.fromScale(0, 1)
	count.TextTruncate = Enum.TextTruncate.None
	-- The close, always, at the top right (the owner, 2026-10-13: "there
	-- should always be a like x button ... top right, as it was before"),
	-- beside the top row's lit button and a tap outside.
	local close = Kit.iconButton(header, "Close", nil, if touch then 32 else 36, "×")
	close.LayoutOrder = 5
	close.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)

	local subH = if touch then 30 else 34
	local filter = Kit.frame(right, "Filter")
	filter.LayoutOrder = 2
	filter.Size = UDim2.new(1, 0, 0, subH)
	Kit.list(filter, false, 8, Enum.VerticalAlignment.Center)
	local subHolder = Kit.frame(filter, "Subs")
	subHolder.LayoutOrder = 1
	subHolder.AutomaticSize = Enum.AutomaticSize.X
	subHolder.Size = UDim2.fromOffset(0, subH)
	Kit.pad(subHolder, 0, 0, 0, 5)
	local gapF = Kit.frame(filter, "Gap")
	gapF.LayoutOrder = 2
	gapF.Size = UDim2.fromOffset(0, 1)
	Kit.fill(gapF)
	local searchHolder = Kit.frame(filter, "SearchHolder")
	searchHolder.LayoutOrder = 3
	searchHolder.Size = UDim2.new(0, if touch then 120 else pc.searchW, 1, 0)
	searchHolder.Visible = false

	local note = Parts.note(right, if touch then 10 else 12)
	note.LayoutOrder = 3

	-- The lists: the cars' cards, or the page's blocks (the plates).
	local cards = Parts.cards(right, ctx, if touch then 2 else pc.cards, if touch then 104 else pc.cardH, if touch then 8 else 10)
	cards.root.LayoutOrder = 5
	cards.root.Size = UDim2.fromScale(1, 0)
	Kit.fill(cards.root)
	-- A PC's blocks five across, so two rows of the plate shop's shelf show
	-- under its search box (one plate was a 264 px block alone in a 564 px
	-- panel).
	-- A phone's are three across (ui-polish): two were 150 px blocks in a
	-- list 130 px tall under the plates' search box, so every block was cut
	-- above its name and price; three are 93, one row whole. A PC's carry
	-- the price on the garage's band.
	local across = if touch then 3 else pc.blocks
	local block = math.floor((inner - Parts.LIST_PAD_X - Parts.railRoom("rail") - gap * (across - 1)) / across)
	local m: Parts.BoxMetrics = if touch
		then { name = 11, word = 10, swatch = 54, rows = false, inline = false, block = block, scroller = "rail", fitRows = true }
		else { name = 13, word = 11, swatch = 60, rows = false, inline = false, block = block, scroller = "rail", fitRows = true, band = true }
	local items = Parts.items(right, ctx, across, across, block, block, gap, m)
	items.root.LayoutOrder = 5
	items.root.Size = UDim2.fromScale(1, 0)
	Kit.fill(items.root)

	local subs: Parts.Picker? = nil
	local form: Types.Form? = nil
	local searchBox: Frame? = nil
	-- The page's form has the whole column (the store's TODAY draws its
	-- own shelf): no list, and no count of it.
	local formFills = false

	local function fill()
		local s, f, sb = subs, form, searchBox
		if s then
			s.root:Destroy()
		end
		if f then
			f.root:Destroy()
		end
		if sb then
			sb:Destroy()
		end
		subs, form, searchBox = nil, nil, nil
		paintNav()
		local defs = ctx.views()
		if #defs > 1 then
			subs = Parts.slants(subHolder, ctx, defs, subH, if touch then 10 else 13, if touch then 4 else 6)
		end
		local sr = ctx.search
		local hasSearch = sr ~= nil and sr.has()
		searchHolder.Visible = hasSearch
		-- A page with neither sub-tabs nor a search (the store's TODAY and
		-- PASSES) has no row for them: its blocks start under the header.
		filter.Visible = #defs > 1 or hasSearch
		if hasSearch then
			searchBox = Parts.searchBox(searchHolder, ctx, subH, if touch then 11 else 13)
		end
		local fills = false
		local builder = if ctx.form then ctx.form() else nil
		if builder then
			-- The column's height under the header (and the sub-tabs' row,
			-- when the page has one), for a form that fills it.
			local padY = if touch then 10 else 16
			local listGap = if touch then 8 else 12
			local formH = h - 2 * padY - headH - listGap - (if #defs > 1 or hasSearch then subH + listGap else 0)
			local made = builder(right, inner, false, "rail", formH)
			made.root.LayoutOrder = 4
			if made.fills then
				Kit.fill(made.root)
			end
			fills = made.fills
			form = made
		end
		formFills = fills
		local useCards = ctx.tab() == "cars"
		cards.root.Visible = useCards and not fills
		items.root.Visible = not useCards and not fills
		local entries = if fills then {} else ctx.entries()
		cards.fill(if useCards then entries else {})
		items.fill(if useCards then {} else entries)
	end

	local function refresh()
		local s = subs
		if s then
			s.set(ctx.view())
		end
		local n = ctx.note()
		note.Visible = n ~= nil
		note.Text = n or ""
		cards.refresh()
		items.refresh()
		local f = ctx.foot()
		action.set(f)
		local shown = #ctx.entries()
		local tab = ctx.tab()
		local what = if tab == "cars" then "car" elseif tab == "plates" then "plate" else "item"
		count.Text = shown .. " " .. what .. (if shown == 1 then "" else "s")
		-- A phone's header with the store's four pages has no room for it.
		count.Visible = not (touch and #ctx.tabs > PHONE_FULL_TABS) and not formFills
		name.Text = ctx.carName()
		inUse.Visible = f.label == "RESPAWN"
		local drive = ctx.carDrive()
		if drive ~= chipText then
			chipText = drive
			local old = chip
			if old then
				old:Destroy()
			end
			chip = if drive ~= "" then Kit.chip(chipHolder, drive, if touch then 19 else 22, if touch then 9 else 11) else nil
		end
		local st = ctx.starred
		local v = if st then st() else nil
		star.Visible = v ~= nil
		local fav = v == true
		starIcon.Image = if fav then CarArt.star else CarArt.starLine
		starIcon.ImageColor3 = if fav then Kit.C.green else Color3.new(1, 1, 1)
		starIcon.ImageTransparency = if fav then 0 else 0.4
		local onCars = ctx.tab() == "cars"
		pill.Visible = ctx.act.customize ~= nil and onCars
		box.Size = UDim2.new(1, 0, 1, if onCars then -under else 0)
	end

	local pieces: Parts.Pieces = {
		room = room,
		scale = scale,
		left = { leftFrame },
		right = { rightFrame },
		top = {},
		bottom = {},
		content = { leftFrame, rightFrame },
	}
	return {
		root = root,
		stage = stage,
		fill = fill,
		refresh = refresh,
		pop = function(key: string)
			cards.pop(key)
			items.pop(key)
		end,
		cols = function(): number
			return if cards.root.Visible then cards.cols() else items.cols()
		end,
		focus = function(key: string?, quiet: boolean?)
			if cards.root.Visible then
				cards.focus(key, quiet)
			else
				items.focus(key, quiet)
			end
		end,
		destroy = function()
			root:Destroy()
		end,
		intro = function(switch_: boolean)
			Parts.intro(pieces, switch_)
		end,
		outro = function(): number
			return Parts.outro(pieces)
		end,
	}
end

return Showroom
