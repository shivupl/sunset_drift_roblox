--!strict
-- GRID: the menu's CARS and PLATES as one wide panel on a PC, the list
-- first (ui-polish, 2026-11-09; the owner: "mobile is a good place but PC
-- needs some work still ... make a couple versions"). SHOWROOM (the other
-- look) puts the picked car first, big, beside a list; GRID turns it
-- round for a mouse: every car on one screen (four across, the whole
-- roster of twelve without scrolling at 1280x664), and the one picked in a
-- tray along the panel's foot with its lines and the action.
--
--   header   the CARS | PLATES switch, the sub-tabs beside it (one row,
--            where SHOWROOM has two), a search, the count, the close
--   list     the cars' cards four across, or the page's blocks eight
--            across under its form (the plates' field)
--   tray     the subject: its picture, its name, chip and star, its
--            stats, CUSTOMIZE and the action
--   legend   the keys, a line under the panel (Keys.legend)
--
-- A PC's only: a phone's 346 px of height has no room for a tray under a
-- list (MenuLooks). SETTINGS keeps the BOARD.
local Client = script.Parent.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local CarArt = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Hover = require(Client:WaitForChild("Hover"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Keys = require(Looks:WaitForChild("Keys"))
local Page = require(script.Parent.Parent:WaitForChild("Page"))
local Showroom = require(script.Parent:WaitForChild("Showroom"))

local Grid = {}

-- Its measures, drawing pixels at the 1280x664 reference (Parts.REF_PC).
--   width, foot   the panel's width and the strip left under it for the
--                 legend (SHOWROOM's, so the two looks share a frame)
--   cards         cars across: four is 292x138 a card at 1232 wide
--   blocks        plates across: eight is 137 px a block, two rows of
--                 the shop's shelf between its search box and the tray
--   tray          the tray's height
--   action        the action's width and height in the tray
Grid.PC = { width = 1232, foot = 40, cards = 4, blocks = 8, tray = 92, actionW = 260, actionH = 56 }

function Grid.build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local root, room = Parts.root(gui, ctx, "Grid")
	local scale = Parts.scaleFor(ctx.touch, ctx.screen)
	local w = math.min(Grid.PC.width, room.X - 48)
	local y0 = 12 + math.ceil(ctx.top or 0)
	local h = room.Y - y0 - Grid.PC.foot
	local x0 = math.floor((room.X - w) / 2)
	local pad = 16
	local gap = 10

	local panel, body = Kit.panel(root, "Roster", 16)
	panel.Position = UDim2.fromOffset(x0, y0)
	panel.Size = UDim2.fromOffset(w, h)
	Kit.pad(body, pad, pad, pad, pad)
	Kit.list(body, true, 12)
	local inner = w - 2 * pad

	------------------------------------------------------------------
	-- The header: the switch, the sub-tabs, a search, the count, close.
	local headH = 44
	local header = Kit.frame(body, "Header")
	header.LayoutOrder = 1
	header.Size = UDim2.new(1, 0, 0, headH)
	Kit.list(header, false, 14, Enum.VerticalAlignment.Center)
	local titleHolder = Kit.frame(header, "TitleHolder")
	titleHolder.LayoutOrder = 1
	titleHolder.AutomaticSize = Enum.AutomaticSize.X
	titleHolder.Size = UDim2.fromOffset(0, headH)
	local paintNav = Showroom.switch(titleHolder, ctx)
	local subH = 34
	local subHolder = Kit.frame(header, "Subs")
	subHolder.LayoutOrder = 2
	subHolder.AutomaticSize = Enum.AutomaticSize.X
	subHolder.Size = UDim2.fromOffset(0, subH)
	Kit.pad(subHolder, 0, 0, 0, 5)
	local spacer = Kit.frame(header, "Spacer")
	spacer.LayoutOrder = 3
	spacer.Size = UDim2.fromOffset(0, 1)
	Kit.fill(spacer)
	local searchHolder = Kit.frame(header, "SearchHolder")
	searchHolder.LayoutOrder = 4
	searchHolder.Size = UDim2.fromOffset(200, subH)
	searchHolder.Visible = false
	local count = Kit.text(header, "Count", "", 13, Enum.FontWeight.SemiBold, false, Kit.C.sub)
	count.LayoutOrder = 5
	count.AutomaticSize = Enum.AutomaticSize.X
	count.Size = UDim2.fromScale(0, 1)
	count.TextTruncate = Enum.TextTruncate.None
	local close = Kit.iconButton(header, "Close", nil, 36, "×")
	close.LayoutOrder = 6
	close.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)

	local note = Parts.note(body, 12)
	note.LayoutOrder = 2

	------------------------------------------------------------------
	-- The lists: the cars' cards, or the page's blocks.
	local cards = Parts.cards(body, ctx, Grid.PC.cards, 138, gap)
	cards.root.LayoutOrder = 4
	cards.root.Size = UDim2.fromScale(1, 0)
	Kit.fill(cards.root)
	local across = Grid.PC.blocks
	local block = math.floor((inner - Parts.LIST_PAD_X - Parts.railRoom("rail") - gap * (across - 1)) / across)
	local m: Parts.BoxMetrics = { name = 13, word = 11, swatch = 60, rows = false, inline = false, block = block, scroller = "rail", fitRows = true, band = true }
	local items = Parts.items(body, ctx, across, across, block, block, gap, m)
	items.root.LayoutOrder = 4
	items.root.Size = UDim2.fromScale(1, 0)
	Kit.fill(items.root)

	------------------------------------------------------------------
	-- The tray: a hairline, then the subject and the action.
	local rule = Kit.frame(body, "Rule", Color3.new(1, 1, 1), 0.9)
	rule.LayoutOrder = 5
	rule.Size = UDim2.new(1, 0, 0, 1)
	local trayH = Grid.PC.tray
	local tray = Kit.frame(body, "Tray")
	tray.LayoutOrder = 6
	tray.Size = UDim2.new(1, 0, 0, trayH)
	local actionW, actionH = Grid.PC.actionW, Grid.PC.actionH
	local pillW = 132
	local rightW = actionW + 12 + pillW
	-- The page draws the subject here (Page.StageForm "tray").
	local stage = Kit.frame(tray, "Stage")
	stage.Size = UDim2.new(1, -(rightW + 16), 1, 0)
	-- A lit box behind the picture, as the cards have.
	local picture = Kit.frame(stage, "Box", Kit.C.tileBottom, 0.1)
	picture.Size = UDim2.new(0, Page.TRAY.pictureW, 1, 0)
	picture.ZIndex = 0
	Kit.corner(picture, 10)
	Kit.stroke(picture, Color3.new(1, 1, 1), 1, 0.9)
	Kit.gradient(picture, Kit.C.tileTop, Kit.C.tileBottom)
	-- The name, its chip, IN USE and the star, level with the tray's
	-- middle (they sat over the car's blurb; Page.STAT_ROW).
	local head = Kit.frame(tray, "Head")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.new(0, Page.TRAY.pictureW + Page.TRAY.gap, 0.5, 0)
	head.Size = UDim2.fromOffset(Page.TRAY.textW, Page.TRAY.headH)
	head.ZIndex = 2
	Kit.list(head, false, 8, Enum.VerticalAlignment.Center)
	local name = Kit.text(head, "Name", "", 22, Enum.FontWeight.Heavy, true)
	name.LayoutOrder = 1
	name.AutomaticSize = Enum.AutomaticSize.X
	name.Size = UDim2.fromScale(0, 1)
	name.TextTruncate = Enum.TextTruncate.None
	local chipHolder = Kit.frame(head, "Drive")
	chipHolder.LayoutOrder = 2
	chipHolder.AutomaticSize = Enum.AutomaticSize.X
	chipHolder.Size = UDim2.fromOffset(0, 22)
	local chip: Frame? = nil
	local chipText = ""
	local inUse = Kit.inUse(head, 22, 11)
	inUse.LayoutOrder = 3
	inUse.Visible = false
	local star = Kit.iconButton(head, "Fav", CarArt.starLine, 30)
	star.LayoutOrder = 4
	star.Activated:Connect(function()
		local fn = ctx.act.star
		if fn and not ctx.busy() then
			fn()
		end
	end)
	local starIcon = star:FindFirstChild("Icon") :: ImageLabel

	local action = Parts.action(tray, ctx, actionW, actionH, 19)
	action.root.AnchorPoint = Vector2.new(1, 0.5)
	action.root.Position = UDim2.new(1, 0, 0.5, 0)
	local pill = Instance.new("TextButton")
	pill.Name = "Customize"
	pill.AutoButtonColor = false
	pill.Text = ""
	pill.BorderSizePixel = 0
	pill.BackgroundColor3 = Kit.C.chip
	pill.BackgroundTransparency = 0.14
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, -(actionW + 12), 0.5, 0)
	pill.Size = UDim2.fromOffset(pillW, 34)
	Kit.corner(pill, 17)
	Kit.stroke(pill, Kit.C.green, 1, 0.3)
	Showroom.customizeInner(pill, 11, 26)
	pill.Parent = tray
	pill.Activated:Connect(function()
		local fn = ctx.act.customize
		if fn and not ctx.busy() then
			fn()
		end
	end)
	Hover.watch(pill, function(over: boolean)
		pill.BackgroundTransparency = if over then 0 else 0.14
	end)

	local subs: Parts.Picker? = nil
	local form: Types.Form? = nil
	local searchBox: Frame? = nil
	local legend: Frame? = nil

	local function drawLegend()
		local old = legend
		legend = nil
		if old then
			old:Destroy()
		end
		local hints = if ctx.keys then ctx.keys() else nil
		if hints and #hints > 0 then
			local l = Keys.legend(root, hints)
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Position = UDim2.fromOffset(math.floor(room.X / 2), y0 + h + math.floor((room.Y - y0 - h) / 2))
			legend = l
		end
	end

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
		drawLegend()
		local defs = ctx.views()
		if #defs > 1 then
			subs = Parts.slants(subHolder, ctx, defs, subH, 13, 6)
		end
		local sr = ctx.search
		local hasSearch = sr ~= nil and sr.has()
		searchHolder.Visible = hasSearch
		if hasSearch then
			searchBox = Parts.searchBox(searchHolder, ctx, subH, 13)
		end
		local fills = false
		local builder = if ctx.form then ctx.form() else nil
		if builder then
			local made = builder(body, inner, false, "rail")
			made.root.LayoutOrder = 3
			if made.fills then
				Kit.fill(made.root)
			end
			fills = made.fills
			form = made
		end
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
		local what = if ctx.tab() == "cars" then "car" else "plate"
		count.Text = shown .. " " .. what .. (if shown == 1 then "" else "s")
		name.Text = ctx.carName()
		inUse.Visible = f.label == "RESPAWN"
		local drive = ctx.carDrive()
		if drive ~= chipText then
			chipText = drive
			local old = chip
			if old then
				old:Destroy()
			end
			chip = if drive ~= "" then Kit.chip(chipHolder, drive, 22, 11) else nil
		end
		local st = ctx.starred
		local v = if st then st() else nil
		star.Visible = v ~= nil
		local fav = v == true
		starIcon.Image = if fav then CarArt.star else CarArt.starLine
		starIcon.ImageColor3 = if fav then Kit.C.green else Color3.new(1, 1, 1)
		starIcon.ImageTransparency = if fav then 0 else 0.4
		pill.Visible = ctx.act.customize ~= nil and ctx.tab() == "cars"
	end

	local pieces: Parts.Pieces = {
		room = room,
		scale = scale,
		left = {},
		right = {},
		top = {},
		bottom = { panel },
		content = { panel },
	}
	return {
		root = root,
		stage = stage,
		stageForm = "tray",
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

return Grid
