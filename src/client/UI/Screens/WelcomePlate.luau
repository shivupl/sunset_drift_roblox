--!strict
-- The welcome's second step, ROLL YOUR FIRST PLATE, in the starter cars' own
-- scene (the owner's pick of 2026-11-13, the flow round's plate_1_pick,
-- plate_2_rolling and plate_3_yours: "go ahead and implement your suggested
-- plate roll workflow it looks good", and, while it was being built, "use
-- same level and depth as you did with the inital car select animation").
-- It was a flat panel over the dimmed game, cut to from the dark the
-- player's car had just driven into. Now the car stays on the road
-- (WelcomeCars.plates) and this draws beside it, on the side it leaves free:
--   the pane    a slanted pane of smoked glass, as the car menu's. It slides
--               in from its side of the screen once the others have gone.
--   pick        the four countries' plates as slanted cards on it, coming up
--               one after the other; the picked one is the light block with
--               dark words (selection by inversion). Under them the roll's
--               shares for that country (PlateConfig.roll: free, once, never
--               sold) and ROLL, the one orange action. Nothing is picked for
--               the player: the plate is theirs for good, as the car is.
--   rolling     the cards go; the country's name hangs on the pane's top edge
--               and the pane holds the reel: that country's plates run past
--               two gold marks, a tick for each, and slow onto the one the
--               server rolled.
--   yours       the reel closes down on it: it steps out in a gold outline,
--               the plates either side fall back. A plate of the same number
--               leaves the reel for the car's bumper and is fitted there (the
--               wrench; the car rocks: WelcomeCars' `wear`). Its number
--               stands at the pane's foot beside DRIVE.
-- DRIVE: the pane slides away and the car drives off wearing it.
-- Nothing glows, sparkles or flashes (the owner's rule, 2026-11-11). Under
-- Roblox's Reduce Motion nothing slides or travels: the reel still turns,
-- shorter (Welcome's `still`), and the plate is on the car at once.
--
-- Welcome owns the choice and the talk with the server; this draws them and
-- hands taps back. Everything is in the scene's reference pixels.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local PlateConfig = require(Shared:WaitForChild("PlateConfig"))
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local PlateText = require(Shared:WaitForChild("PlateText"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))

local WelcomePlate = {}

export type Style = { code: string, name: string, sample: string }
export type Model = {
	-- The scene's safe area, in reference pixels, and its size.
	root: Frame,
	room: Vector2,
	-- The side of the road the car leaves free, and the car's box.
	side: "left" | "right",
	left: number,
	right: number,
	styles: { Style },
	chosen: () -> string?,
	pick: (code: string) -> (),
	roll: () -> (),
	-- After a roll that could not be made: the plate waits for another visit.
	later: () -> (),
	drive: () -> (),
}
export type Built = {
	-- Painted again: the pick and its shares, the action (`working`: the
	-- server is being asked), a line for what went wrong ("" for nothing),
	-- and LATER beside the action once a roll has failed.
	paint: (working: boolean, note: string, failed: boolean) -> (),
	-- The reel, for `seconds`, stopping on `key`. Yields until it has.
	spin: (key: string, style: Style, seconds: number) -> (),
	-- A plate leaves the reel for `to` (its middle, its size and its turn, in
	-- the root's pixels). Yields until it is there; `fitted` then runs.
	lift: (to: () -> (Vector2, Vector2, number), fitted: () -> ()) -> (),
	-- The plate's number at the pane's foot, and the action that ends it.
	ready: (number: string, action: string) -> (),
	-- The pane slides away. Yields until it is gone.
	leave: () -> (),
}

-- The pane, as shares (the concepts are 1584 x 672; the pane 798 x 433 at
-- 712, 182 in plate_1_pick).
--   y, h      its top and its height, of the room's height
--   w, margin its width and what it keeps from the screen's edge, of the
--             room's width; gap (reference pixels) and carAt: it stands this
--             clear of the car, whose nose is level with the side this share
--             of the lean in
-- Of the pane's height:
--   pad       from a side or the foot to what stands on it
--   cardY, cardH   the countries' cards; plateAt, nameAt: a card's plate and
--             its name, down the card; cardGap (reference pixels) between two
--   footY, footH   the foot's row: the shares, the action
--   chipH     a share's chip
--   tabH      the country's name on the top edge while it rolls
--   reelY, reelH, reelWon   the reel's top, its height rolling and its height
--             once it has stopped (the foot's row is under it then)
-- Of the pane's width:
--   actionW, laterW   the action and LATER
--   reelW     the reel; reelPlate: a plate in it, of the reel's width;
--             reelGap: between two plates, of a plate's height
local K = {
	y = 182 / 672,
	h = 433 / 672,
	w = 798 / 1584,
	margin = 74 / 1584,
	gap = 10,
	carAt = 0.25,
	pad = 24 / 433,
	cardY = 52 / 433,
	cardH = 190 / 433,
	plateAt = 0.41,
	nameAt = 0.83,
	cardGap = 5,
	footY = 338 / 433,
	footH = 77 / 433,
	chipH = 46 / 433,
	tabH = 44 / 433,
	reelY = 38 / 433,
	reelH = 348 / 433,
	reelWon = 284 / 433,
	actionW = 232 / 798,
	laterW = 150 / 798,
	reelW = 440 / 798,
	reelPlate = 0.6,
	reelGap = 0.22,
}
-- How see-through each piece is (0 solid): the pane at its top and its
-- foot (nearer solid than the car menu's: its words stand over a bright
-- road), its outline and the gold hairline along its top, a resting card
-- and its outline, the reel's window, the plates either side of the won one.
local GLASS = {
	pane = 0.05,
	paneFoot = 0.16,
	edge = 0.72,
	rim = 0.25,
	card = 0.04,
	cardEdge = 0.7,
	reel = 0.06,
	reelEdge = 0.45,
	fallBack = 0.45,
}
-- Motion. Seconds.
--   slide     how far the pane comes from and goes to (reference pixels), and
--             how long it takes to go
--   cardFrom, cardEvery   a card comes up from this size, each this long
--             after the one before
--   wonScale  the won plate steps out to this size
--   close     the reel closing down on it
--   lift      the plate's way from the reel to the bumper (0: it is on the
--             car at once)
local MOVE = {
	slide = 90,
	leave = 0.22,
	cardFrom = 0.6,
	cardEvery = 0.07,
	wonScale = 1.22,
	close = 0.28,
	lift = 0.5,
}
-- A capital's width as a share of its size (the store's EM), for words that
-- must fit their block.
local EM = 0.5
-- The reel's ground: darker than the pane, so the plates read as lit.
local REEL_COLOR = Color3.fromHex("#0E0A14")
-- No two ticks nearer than this: fast, they run into one noise.
local TICK_GAP = 0.07

-- The game's plates fill their box at their own shape; one that is seen at
-- an angle (on a bumper) fills the box it is given instead.
local function fill(art: Frame?)
	if not art then
		return
	end
	local aspect = art:FindFirstChildOfClass("UIAspectRatioConstraint")
	if aspect then
		aspect:Destroy()
	end
end

-- Draws the plate `key` into a bumper's place (WelcomeCars' `wear`).
function WelcomePlate.fit(into: Frame, key: string)
	fill(PlateStyles.draw(into, key, "short"))
end

local function wide(text: string, font: Font, size: number): number
	local ask = Instance.new("GetTextBoundsParams")
	ask.Text = text
	ask.Font = font
	ask.Size = size
	ask.Width = 4000
	local ok, bounds = pcall(function(): Vector2
		return TextService:GetTextBoundsAsync(ask)
	end)
	return if ok then bounds.X else (utf8.len(text) or #text) * size * EM
end

function WelcomePlate.build(model: Model): Built
	local root, room = model.root, model.room
	local calm = Motion.calm()
	local cream = Theme.color.text:Lerp(Theme.color.gold, 0.4)

	-- The pane's box: beside the car, clear of it.
	local H = math.floor(room.Y * K.h)
	local lean = Make.lean(H)
	local top = math.floor(room.Y * K.y)
	local full = math.floor(room.X * K.w)
	local margin = math.floor(room.X * K.margin)
	local X: number, W: number
	local right = model.side == "right"
	if right then
		local far = math.floor(room.X) - margin
		X = math.max(far - full, math.floor(model.right + K.gap - lean * K.carAt))
		W = far - X
	else
		X = margin
		W = math.min(full, math.floor(model.left - K.gap + lean * K.carAt) - X)
	end
	-- Where the pane's sides are at a height: it leans as every block does,
	-- its top to the right.
	local function nearX(y: number): number
		return lean * (1 - y / H)
	end
	local function farX(y: number): number
		return W - lean * (y / H)
	end

	local pane = Make.frame(root, "PlatePane")
	pane.Position = UDim2.fromOffset(X, top)
	pane.Size = UDim2.fromOffset(W, H)
	pane.ZIndex = 6
	local glass = Make.panel(pane, "Glass", H, Theme.color.panel, GLASS.pane)
	glass.Size = UDim2.fromScale(1, 1)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new(0, (GLASS.paneFoot - GLASS.pane) / (1 - GLASS.pane))
	fall.Parent = glass
	local edge = Make.panel(pane, "Edge", H, Theme.color.text, GLASS.edge, true)
	edge.Size = UDim2.fromScale(1, 1)
	local rim = Make.frame(pane, "Rim", Theme.color.gold, 0)
	rim.Position = UDim2.fromOffset(lean + 6, 0)
	rim.Size = UDim2.fromOffset(W - lean - 12, 1)
	local rimFade = Instance.new("UIGradient")
	rimFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, GLASS.rim),
		NumberSequenceKeypoint.new(0.7, GLASS.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	rimFade.Parent = rim
	if not calm then
		Motion.arrive(pane, Vector2.new(if right then MOVE.slide else -MOVE.slide, 0))
	end

	local pad = math.floor(H * K.pad)
	local footY, footH = math.floor(H * K.footY), math.floor(H * K.footH)

	------------------------------------------------------------------
	-- The action, at the foot's far end: ROLL, then DRIVE. Over it a line
	-- for what went wrong.
	------------------------------------------------------------------
	local actionW = math.floor(W * K.actionW)
	local actionX = math.floor(farX(footY) - pad - actionW)
	local mode: "roll" | "reel" | "drive" = "roll"
	local action = Button.new(pane, {
		text = "",
		kind = "primary",
		width = actionW,
		height = footH,
		style = { font = Theme.type.button.font, size = math.floor(footH * 0.52) },
		sound = "",
		onActivated = function()
			if mode == "roll" then
				model.roll()
			elseif mode == "drive" then
				model.drive()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(actionX, footY)
	local note = Make.text(pane, "Note", "", Theme.type.label, Theme.color.error)
	note.AnchorPoint = Vector2.new(1, 1)
	note.Position = UDim2.fromOffset(actionX + actionW, footY - 4)
	note.Size = UDim2.fromOffset(W - 2 * pad - lean, 16)
	note.TextXAlignment = Enum.TextXAlignment.Right
	note.TextTruncate = Enum.TextTruncate.None

	------------------------------------------------------------------
	-- Pick: the countries' cards, the shares, LATER.
	------------------------------------------------------------------
	local picker = Make.frame(pane, "Pick")
	picker.Size = UDim2.fromScale(1, 1)
	local cardY, cardH = math.floor(H * K.cardY), math.floor(H * K.cardH)
	local cardLean = Make.lean(cardH)
	-- (The row keeps half the pad from the sides: a slanted card's face is
	-- narrow, and its plate must be read.)
	local rowX = nearX(cardY + cardH) + math.floor(pad / 2)
	local rowW = farX(cardY) - math.floor(pad / 2) - rowX
	local n = math.max(#model.styles, 1)
	-- Slanted, a card overlaps the next by its lean less the gap between them.
	local over = cardLean - K.cardGap
	local cardW = math.floor((rowW + (n - 1) * over) / n)
	local face = cardW - cardLean
	local longest = 4
	for _, st in model.styles do
		longest = math.max(longest, utf8.len(st.name) :: number)
	end
	local nameSize = math.min(math.floor(cardH * 0.17), math.floor((face - 4) / (longest * EM)))
	type Card = { code: string, fill: ImageLabel, edge: ImageLabel, name: TextLabel, scale: UIScale, picked: boolean }
	local cards: { Card } = {}
	for i, st in model.styles do
		local card = Make.frame(picker, "Card_" .. st.code)
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromOffset(math.floor(rowX + (i - 1) * (cardW - over) + cardW / 2), cardY + math.floor(cardH / 2))
		card.Size = UDim2.fromOffset(cardW, cardH)
		local scale = Make.scale(card)
		local ground = Make.panel(card, "Fill", cardH, Theme.color.panelHi, GLASS.card)
		ground.Size = UDim2.fromScale(1, 1)
		local outline = Make.panel(card, "Edge", cardH, Theme.color.text, GLASS.cardEdge, true)
		outline.Size = UDim2.fromScale(1, 1)
		-- (Clear of the card's slanted sides at the plate's own height.)
		local plateW = face - 16
		local art = Make.frame(card, "Plate")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromScale(0.5, K.plateAt)
		art.Size = UDim2.fromOffset(plateW, math.ceil(plateW / 2) + 2)
		-- Its own edge, so it reads on the light block of the picked card.
		local drawn = PlateStyles.draw(art, st.sample, "short")
		if drawn then
			Make.corner(drawn, 3)
			Make.stroke(drawn, Theme.color.ink, 1, 0.25)
		end
		local name = Make.text(card, "Name", string.upper(st.name), Theme.type.hero, cream)
		name.TextSize = nameSize
		name.AnchorPoint = Vector2.new(0.5, 0.5)
		name.Position = UDim2.fromScale(0.5, K.nameAt)
		name.Size = UDim2.fromOffset(cardW, nameSize + 6)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.TextTruncate = Enum.TextTruncate.None
		local c: Card = { code = st.code, fill = ground, edge = outline, name = name, scale = scale, picked = false }
		table.insert(cards, c)
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 5
		hit.Parent = card
		local function press(down: boolean)
			local rest = if c.picked then Theme.pickScale else 1
			Motion.play(scale, if down then Theme.motion.pressDown else Theme.motion.pressUp, { Scale = if down then rest * Theme.pressScale else rest })
		end
		hit.MouseButton1Down:Connect(function()
			press(true)
		end)
		hit.MouseButton1Up:Connect(function()
			press(false)
		end)
		hit.MouseLeave:Connect(function()
			press(false)
		end)
		hit.Activated:Connect(function()
			if mode == "roll" and model.chosen() ~= st.code then
				Sound.play("select")
				model.pick(st.code)
			end
		end)
		-- It comes up after the one before it, once the pane is in.
		if not calm then
			scale.Scale = MOVE.cardFrom
			card.Visible = false
			task.delay(Theme.motion.panel.seconds * 0.6 + (i - 1) * MOVE.cardEvery, function()
				if card.Parent then
					card.Visible = true
					Motion.play(scale, Theme.motion.pop, { Scale = if c.picked then Theme.pickScale else 1 })
				end
			end)
		end
	end

	-- The shares, at the foot's near end: a chip for each count of digits.
	local chipH = math.floor(H * K.chipH)
	local chipY = footY + math.floor((footH - chipH) / 2)
	local chipX = math.floor(nearX(chipY + chipH) + pad)
	local chipRoom = actionX - 10 - chipX
	local chips = Make.frame(picker, "Shares")
	chips.Position = UDim2.fromOffset(chipX, chipY)
	chips.Size = UDim2.fromOffset(chipRoom, chipH)
	-- Before a country is picked: what to do, where the shares will stand.
	local ask = Make.text(picker, "Ask", "PICK A COUNTRY", Theme.type.label, Theme.color.textDim)
	ask.TextSize = math.floor(chipH * 0.56)
	ask.Position = UDim2.fromOffset(chipX + 6, chipY)
	ask.Size = UDim2.fromOffset(chipRoom, chipH)
	local shownFor: string? = nil
	local function shares(code: string?)
		if code == shownFor then
			return
		end
		shownFor = code
		chips:ClearAllChildren()
		local odds = if code then PlateConfig.roll.digits[code] else nil
		ask.Visible = odds == nil
		if not odds then
			return
		end
		local order: { number } = {}
		for d in odds do
			table.insert(order, d)
		end
		table.sort(order, function(a, b)
			return a > b
		end)
		-- As large as the chip takes, or as lets them all stand in the room.
		local chipLean = Make.lean(chipH)
		local size = math.floor(chipH * 0.56)
		local font = Theme.type.label.font
		local function widths(at: number): ({ number }, number)
			local each, sum = {}, 0
			for i, d in order do
				local w = math.ceil(wide(`{d} DIGITS  {odds[d]}%`, font, at)) + 2 * chipLean + 14
				each[i] = w
				sum += w - (if i > 1 then chipLean - 6 else 0)
			end
			return each, sum
		end
		local each, sum = widths(size)
		if sum > chipRoom then
			size = math.max(10, math.floor(size * chipRoom / sum))
			each, sum = widths(size)
		end
		local x = 0
		for i, d in order do
			local chip = Make.slant(chips, `D{d}`, chipH, Theme.color.block, Theme.alpha.block)
			chip.Position = UDim2.fromOffset(x, 0)
			chip.Size = UDim2.fromOffset(each[i], chipH)
			local words = Make.text(chip, "Words", `{d} DIGITS  <font color="#{Theme.color.gold:ToHex()}">{odds[d]}%</font>`, Theme.type.label, cream)
			words.RichText = true
			words.TextSize = size
			words.Size = UDim2.fromScale(1, 1)
			words.TextXAlignment = Enum.TextXAlignment.Center
			words.TextTruncate = Enum.TextTruncate.None
			x += each[i] - chipLean + 6
		end
	end

	-- After a roll that could not be made: the plate can wait for the next
	-- visit (the welcome asks again), the car need not.
	local laterW = math.floor(W * K.laterW)
	local later = Button.new(picker, {
		text = "LATER",
		kind = "secondary",
		width = laterW,
		height = footH,
		style = { font = Theme.type.button.font, size = math.floor(footH * 0.4) },
		onActivated = model.later,
	})
	later.root.Name = "Later"
	later.root.Position = UDim2.fromOffset(actionX - laterW + Make.lean(footH) - 6, footY)
	later.root.Visible = false

	local function paint(working: boolean, line: string, failed: boolean)
		if mode ~= "roll" then
			return
		end
		local chosen = model.chosen()
		for _, c in cards do
			local on = c.code == chosen
			c.fill.ImageColor3 = if on then Theme.color.text else Theme.color.panelHi
			c.fill.ImageTransparency = if on then 0 else GLASS.card
			c.edge.ImageColor3 = if on then Theme.color.gold else Theme.color.text
			c.edge.ImageTransparency = if on then 0.2 else GLASS.cardEdge
			c.name.TextColor3 = if on then Theme.color.ink else cream
			if on ~= c.picked then
				c.picked = on
				Motion.play(c.scale, Theme.motion.pick, { Scale = if on then Theme.pickScale else 1 })
			end
		end
		local showLater = failed and not working
		later.root.Visible = showLater
		chips.Visible = not showLater
		shares(chosen)
		ask.Visible = chosen == nil and not showLater
		action.setKind(if working or not chosen then "secondary" else "primary")
		action.setEnabled(chosen ~= nil and not working)
		action.setText(if working then "…" else "ROLL")
		note.Text = line
	end

	------------------------------------------------------------------
	-- The reel.
	------------------------------------------------------------------
	local wonCell: Frame? = nil
	local wonKey = ""
	local reelX = 0

	local function spin(key: string, style: Style, seconds: number)
		mode = "reel"
		picker:Destroy()
		action.root.Visible = false
		note.Text = ""
		wonKey = key

		local reelW = math.floor(W * K.reelW)
		local tall, short = math.floor(H * K.reelH), math.floor(H * K.reelWon)
		local reelY = math.floor(H * K.reelY)
		-- Across the pane's middle at the reel's own height.
		local midX = math.floor(nearX(reelY + tall / 2) + (W - lean) / 2)
		reelX = midX - math.floor(reelW / 2)

		-- The country, on the pane's top edge over the reel.
		local tabH = math.floor(H * K.tabH)
		local tabText = string.upper(style.name)
		local tabSize = math.floor(tabH * 0.6)
		local tabW = math.ceil(wide(tabText, Theme.type.hero.font, tabSize)) + 2 * Make.lean(tabH) + 28
		local tab = Make.slant(pane, "Country", tabH, Theme.color.text)
		tab.AnchorPoint = Vector2.new(0.5, 0.5)
		tab.Position = UDim2.fromOffset(midX, 0)
		tab.Size = UDim2.fromOffset(tabW, tabH)
		tab.ZIndex = 3
		local tabWords = Make.text(tab, "Words", tabText, Theme.type.hero, Theme.color.ink)
		tabWords.TextSize = tabSize
		tabWords.Size = UDim2.fromScale(1, 1)
		tabWords.TextXAlignment = Enum.TextXAlignment.Center

		local box = Make.frame(pane, "Reel")
		box.AnchorPoint = Vector2.new(0.5, 0)
		box.Position = UDim2.fromOffset(midX, reelY)
		box.Size = UDim2.fromOffset(reelW, tall)
		local window = Make.frame(box, "Window", REEL_COLOR, GLASS.reel)
		window.Size = UDim2.fromScale(1, 1)
		window.ClipsDescendants = true
		Make.corner(window, Theme.radius.md)
		Make.stroke(window, Theme.color.gold, 1, GLASS.reelEdge)
		-- The plates hang from the window's middle, so it can close down on
		-- the one that stops there.
		local mid = Make.frame(window, "Middle")
		mid.Position = UDim2.fromScale(0.5, 0.5)
		mid.Size = UDim2.fromOffset(0, 0)
		local strip = Make.frame(mid, "Strip")
		strip.Size = UDim2.fromOffset(0, 0)
		local plateW = math.floor(reelW * K.reelPlate)
		local shape = PlateStyles.sizeOf(key, "short")
		local plateH = math.floor(plateW * shape.Y / shape.X)
		local step = plateH + math.floor(plateH * K.reelGap)
		local count = PlateConfig.roll.spinPlates
		local rng = Random.new()
		local digits: { number } = {}
		local counts: { [number]: number } = PlateConfig.roll.digits[style.code] or {}
		for d in counts do
			table.insert(digits, d)
		end
		if #digits == 0 then
			table.insert(digits, 4)
		end
		for i = 1, count + 1 do
			local shown: string? = if i == count then key else nil
			for _ = 1, 4 do
				if shown then
					break
				end
				shown = PlateText.normalise(style.code, PlateText.randomText(style.code, digits[rng:NextInteger(1, #digits)], rng))
			end
			local cell = Make.frame(strip, `P{i}`)
			cell.AnchorPoint = Vector2.new(0.5, 0.5)
			cell.Position = UDim2.fromOffset(0, (i - 1) * step)
			cell.Size = UDim2.fromOffset(plateW, plateH)
			PlateStyles.draw(cell, shown or style.sample, "short")
			if i == count then
				wonCell = cell
			end
		end
		-- Where a plate stops: a gold mark on each side of the reel.
		for _, side in { 0, 1 } do
			local mark = Make.frame(box, "Mark", Theme.color.gold, 0)
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.Position = UDim2.fromScale(side, 0.5)
			mark.Size = UDim2.fromOffset(4, math.floor(plateH * 0.9))
			mark.ZIndex = 3
			Make.corner(mark, 2)
		end
		if not calm then
			local scale = Make.scale(box)
			scale.Scale = 0.9
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end

		local stop = -(count - 1) * step
		local turning = TweenService:Create(strip, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, stop) })
		-- A tick as each plate passes the marks, while they can be told apart.
		local last, lastTick = 1, 0
		local ticking = RunService.RenderStepped:Connect(function()
			local at = math.floor(-strip.Position.Y.Offset / step + 0.5) + 1
			if at ~= last then
				last = at
				if os.clock() - lastTick > TICK_GAP then
					lastTick = os.clock()
					Sound.play("tab")
				end
			end
		end)
		turning:Play()
		turning.Completed:Wait()
		ticking:Disconnect()
		if not box.Parent then
			return
		end

		-- It is the player's: it steps out in a gold outline, the plates
		-- either side fall back, and the reel closes down on it.
		local won = wonCell :: Frame
		won.ZIndex = 3
		local ring = Make.frame(won, "Ring")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.new(1, 8, 1, 8)
		Make.corner(ring, Theme.radius.sm)
		Make.stroke(ring, Theme.color.gold, 2, 0)
		local out = Make.scale(won)
		local half = math.ceil(plateH * MOVE.wonScale / 2) + 8
		for _, side in { 0, 1 } do
			local shade = Make.frame(window, "FallBack", Color3.new(0, 0, 0), 1)
			shade.AnchorPoint = Vector2.new(0, side)
			shade.Position = UDim2.fromScale(0, side)
			shade.Size = UDim2.new(1, 0, 0.5, -half)
			shade.ZIndex = 2
			Motion.play(shade, Theme.motion.fade, { BackgroundTransparency = GLASS.fallBack })
		end
		if calm then
			out.Scale = MOVE.wonScale
			box.Size = UDim2.fromOffset(reelW, short)
		else
			Motion.play(out, Theme.motion.pop, { Scale = MOVE.wonScale })
			local closing = TweenService:Create(box, TweenInfo.new(MOVE.close, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(reelW, short) })
			closing:Play()
			closing.Completed:Wait()
		end
	end

	local function lift(to: () -> (Vector2, Vector2, number), fitted: () -> ())
		local won = wonCell
		if calm or MOVE.lift <= 0 or not won or not won.Parent then
			fitted()
			return
		end
		-- A plate of the same number, from where the won one stands.
		local s = root.AbsoluteSize.X / room.X
		local from = (won.AbsolutePosition + won.AbsoluteSize / 2 - root.AbsolutePosition) / s
		local size = won.AbsoluteSize / s
		local fly = Make.frame(root, "PlateOnItsWay")
		fly.AnchorPoint = Vector2.new(0.5, 0.5)
		fly.Position = UDim2.fromOffset(from.X, from.Y)
		fly.Size = UDim2.fromOffset(size.X, size.Y)
		fly.ZIndex = 8
		fill(PlateStyles.draw(fly, wonKey, "short"))
		local at, into, turn = to()
		local going = TweenService:Create(fly, TweenInfo.new(MOVE.lift, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Position = UDim2.fromOffset(at.X, at.Y),
			Size = UDim2.fromOffset(into.X, into.Y),
			Rotation = turn,
		})
		going:Play()
		going.Completed:Wait()
		fly:Destroy()
		fitted()
	end

	local function ready(plate: string, words: string)
		mode = "drive"
		-- The number, from the reel's near side to the action.
		local size = math.floor(footH * 0.6)
		local roomFor = actionX - 12 - reelX
		size = math.min(size, math.floor(roomFor / (math.max(utf8.len(plate) :: number, 1) * EM)))
		local text = Make.text(pane, "Number", plate, Theme.type.hero, cream)
		text.TextSize = size
		text.Position = UDim2.fromOffset(reelX, footY)
		text.Size = UDim2.fromOffset(roomFor, footH)
		text.TextTruncate = Enum.TextTruncate.None
		action.setKind("primary")
		action.setEnabled(true)
		action.setText(words)
		action.root.Visible = true
		Motion.arrive(text, Vector2.new(0, Theme.slide))
		Motion.arrive(action.root, Vector2.new(0, Theme.slide))
	end

	local function leave()
		mode = "reel"
		action.setEnabled(false)
		if calm then
			pane:Destroy()
			return
		end
		local by = if right then room.X - X + MOVE.slide else -(X + W + MOVE.slide)
		local going = TweenService:Create(pane, TweenInfo.new(MOVE.leave, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.fromOffset(X + by, top) })
		going:Play()
		going.Completed:Wait()
		pane:Destroy()
	end

	return {
		paint = paint,
		spin = spin,
		lift = lift,
		ready = ready,
		leave = leave,
	}
end

return WelcomePlate
