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
--               The three steps share ONE GRID on it (the owner, 2026-11-13,
--               of the first build: "improve the overall stylization,
--               alignment etc of the first sequence as a whole"; the frames
--               seq_B_pick, seq_B_rolling and seq_B_yours are the target):
--                 the tab    a cream block on its top edge: PICK A COUNTRY,
--                            then the country
--                 the stage  one box, the same edges in every step: the
--                            countries' cards, then the reel in their place
--                 the foot   the roll's shares on the left, the action on
--                            the right; neither moves from step to step
--               One margin from the pane's sides and foot, along its lean.
--   pick        the four countries' plates as slanted cards, two across and
--               two down so a plate is large enough to read on a phone (four
--               across they were a sixteenth of the screen wide; `across = 4`
--               brings that row back), coming up one after the other; the
--               picked one is the light block with dark words (selection by
--               inversion). In the foot the roll's shares for that country
--               (PlateConfig.roll: free, once, never sold) and ROLL, the one
--               orange action. Nothing is picked for the player: the plate
--               is theirs for good, as the car is.
--   rolling     the cards go and the reel stands exactly where they stood:
--               that country's plates run past two gold marks, a tick for
--               each, and slow onto the one the server rolled. The shares
--               stay; ROLL stays, unlit.
--   yours       it steps out in a gold outline, the plates either side fall
--               back, and the share it landed in turns light. A plate of the
--               same number leaves the reel for the car's bumper and is
--               fitted there (the wrench; the car rocks: WelcomeCars'
--               `wear`). Where ROLL was, DRIVE.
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
local WelcomeCars = require(script.Parent:WaitForChild("WelcomeCars"))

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
	-- How many cards across (2 when nil; 4 is the first build's one row).
	across: number?,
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
	-- The plate is the player's: the share it landed in (its count of digits)
	-- turns light, and the action that ends the step stands where ROLL did.
	ready: (digits: number?, action: string) -> (),
	-- The pane slides away. Yields until it is gone.
	leave: () -> (),
	-- The way back to the cars, drawn on the pane's top edge beside its tab
	-- where WelcomeCars.backLook() is "tab" (nil takes it away).
	backable: (onBack: (() -> ())?) -> (),
}

-- The pane, as shares (the concepts are 1584 x 672; the pane 798 x 433 at
-- 712, 182 in seq_B_pick).
--   y, h      its top and its height, of the room's height
--   w, margin its width and what it keeps from the screen's edge, of the
--             room's width (the concept keeps 74; on a phone the car's nose
--             bounds the pane's near side, so it takes the far side's room
--             for its plates); gap (reference pixels) and carAt: it stands
--             this clear of the car, whose nose is level with the side this
--             share of the lean in
-- Of the pane's height:
--   pad       from a side or the foot to what stands on it: the one margin
--   tabH      the tab on the top edge
--   stageY, stageH   the stage: the cards, then the reel
--   footY, footH     the foot's row: the shares, the action
--   chipH     a share's chip
-- A card (cardGap, reference pixels, between two):
--   plateFace the plate's width beside its name, of the card's face (the
--             frame's is a half; the name has the rest); plateH: and its
--             height at most, of the card's
--   nameBeside   the name's greatest size there, of the card's height; it
--             is as large as lets the longest word stand in its room (a
--             name of two words takes two lines, as the frame's ABU DHABI)
--   nameMin   under this, of the card's height, the name goes under the
--             plate instead, where it has the card's whole width (a card
--             too narrow for both: four across); nameUnder: its size there
-- Of the pane's width:
--   actionW, laterW   the action and LATER
-- The reel:
--   reelPlate, reelTall   a plate in it, of the stage's width and at most
--             this much of its height; reelGap: between two plates, of a
--             plate's height
local K = {
	y = 182 / 672,
	h = 433 / 672,
	w = 798 / 1584,
	margin = 40 / 1584,
	gap = 10,
	carAt = 0.25,
	pad = 24 / 433,
	tabH = 52 / 433,
	stageY = 52 / 433,
	stageH = 262 / 433,
	footY = 340 / 433,
	footH = 73 / 433,
	chipH = 46 / 433,
	cardGap = 8,
	plateFace = 0.5,
	plateH = 0.56,
	nameBeside = 0.27,
	nameMin = 0.13,
	nameUnder = 0.21,
	actionW = 232 / 798,
	laterW = 150 / 798,
	reelPlate = 0.5,
	reelTall = 0.48,
	reelGap = 0.2,
}
-- How see-through each piece is (0 solid): the pane at its top and its
-- foot (the road shows in it, as in the concept; its words all stand on
-- cards, chips and buttons of their own, never on the bare glass), its
-- outline and the gold hairline along its top, a resting card at its top
-- and its foot (glass, as the pane) and its outline, a chip's outline, the
-- reel's ground and its gold outline, the plates either side of the won one.
local GLASS = {
	pane = 0.2,
	paneFoot = 0.34,
	edge = 0.72,
	rim = 0.25,
	card = 0.04,
	cardFoot = 0.12,
	cardEdge = 0.75,
	chipEdge = 0.72,
	reel = 0.05,
	reelEdge = 0.2,
	fallBack = 0.5,
}
-- The picked frame's own colours, read off its pixels (seq_B_pick; the
-- owner, 2026-11-13: "make sure the button styles match this more 1:1"):
-- a resting card is a warm grey falling darker toward its foot (where ours
-- was the panel's violet, see-through), a chip the same a step darker, the
-- picked card and the tab a warm cream, ROLL an orange lighter at its top.
-- The button, the chips and the tab are rounded by a sixth of their height
-- (Make.round), the cards by a twelfth (Make.card).
-- Since 2026-12-08 (the owner's pick B: Theme.raised) the light blocks are
-- the one cream every menu has, ROLL is raised and the pane's corners are a
-- card's.
local FACE = {
	card = { top = Color3.fromHex("#72626C"), foot = Color3.fromHex("#453843") },
	chip = { top = Color3.fromHex("#473940"), foot = Color3.fromHex("#392F3C") },
	light = Theme.color.text,
}
-- Motion. Seconds.
--   slide     how far the pane comes from and goes to (reference pixels), and
--             how long it takes to go
--   cardFrom, cardEvery   a card comes up from this size, each this long
--             after the one before
--   reelFrom  the reel comes up from this size, where the cards stood
--   wonScale  the won plate steps out to this size
--   lift      the plate's way from the reel to the bumper (0: it is on the
--             car at once)
local MOVE = {
	slide = 90,
	leave = 0.22,
	cardFrom = 0.6,
	cardEvery = 0.07,
	reelFrom = 0.96,
	wonScale = 1.14,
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

-- Draws the plate `key` into a bumper's place (WelcomeCars' `wear`, which
-- has given that place the plate's own shape: stretched to the painted
-- holder's it read as a sticker, not a plate). A thin dark edge, as pressed
-- metal has, so it stands off white paint.
function WelcomePlate.fit(into: Frame, key: string)
	local art = PlateStyles.draw(into, key, "short")
	if art then
		Make.corner(art, 2)
		Make.stroke(art, Theme.color.ink, 1, 0.3)
	end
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

-- How far the pane reaches from the car's side, in the room's reference
-- pixels: its width and its gap to the car (less the lean it tucks under the
-- car's nose). The scene stands the car so the two are centred.
function WelcomePlate.beside(room: Vector2): number
	local H = math.floor(room.Y * K.h)
	return math.floor(room.X * K.w) + K.gap - Make.lean(H) * K.carAt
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
	-- Against the car, at the one gap; the car stands where the two are
	-- centred on the screen (WelcomeCars' `plates`, told `WelcomePlate.
	-- beside`). It was pinned to the screen's far edge, so beside a car that
	-- stood off the middle the gap was a third of the screen (the owner,
	-- 2026-11-13: "make sure this is somehow a little more centered").
	if right then
		local far = math.floor(room.X) - margin
		X = math.floor(model.right + K.gap - lean * K.carAt)
		W = math.min(full, far - X)
	else
		local near = math.floor(model.left - K.gap + lean * K.carAt)
		X = math.max(margin, near - full)
		W = near - X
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
	local glass = Make.card(pane, "Glass", H, Theme.color.panel, GLASS.pane)
	glass.Size = UDim2.fromScale(1, 1)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new(0, (GLASS.paneFoot - GLASS.pane) / (1 - GLASS.pane))
	fall.Parent = glass
	local edge = Make.card(pane, "Edge", H, Theme.color.text, GLASS.edge, true)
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

	-- The grid. A slanted box of a height that keeps the one margin from the
	-- pane's sides: where it starts and how wide its frame is.
	local pad = math.floor(H * K.pad)
	local function span(y: number, h: number): (number, number)
		local x = math.floor(nearX(y + h)) + pad
		return x, math.floor(farX(y)) - pad - x
	end
	local stageY, stageH = math.floor(H * K.stageY), math.floor(H * K.stageH)
	local stageX, stageW = span(stageY, stageH)
	local footY, footH = math.floor(H * K.footY), math.floor(H * K.footH)
	local footX, footW = span(footY, footH)

	------------------------------------------------------------------
	-- The tab, on the middle of the pane's top edge.
	------------------------------------------------------------------
	local tabH = math.floor(H * K.tabH)
	local tabSize = math.floor(tabH * 0.6)
	local tab = Make.round(pane, "Tab", tabH, FACE.light, 0)
	tab.AnchorPoint = Vector2.new(0.5, 0.5)
	tab.Position = UDim2.fromOffset(math.floor(lean + (W - lean) / 2), 0)
	tab.ZIndex = 3
	local tabWords = Make.text(tab, "Words", "", Theme.type.hero, Theme.color.ink)
	tabWords.TextSize = tabSize
	tabWords.Size = UDim2.fromScale(1, 1)
	tabWords.TextXAlignment = Enum.TextXAlignment.Center
	tabWords.TextTruncate = Enum.TextTruncate.None
	-- The way back on the top edge, at its near end ("tab"); the tab then
	-- stands in the middle of what that leaves of the edge.
	local onBack: (() -> ())? = nil
	local backText = "‹  BACK"
	local backSize = math.floor(tabH * 0.5)
	local backW = math.ceil(wide(backText, Theme.type.button.font, backSize)) + 2 * Make.lean(tabH) + 18
	local backChip = Button.new(pane, {
		text = backText,
		kind = "block",
		width = backW,
		height = tabH,
		style = { font = Theme.type.button.font, size = backSize },
		round = true,
		onActivated = function()
			local f = onBack
			if f then
				f()
			end
		end,
	})
	backChip.root.Name = "Back"
	backChip.root.AnchorPoint = Vector2.new(0, 0.5)
	backChip.root.Position = UDim2.fromOffset(lean + pad, 0)
	backChip.root.ZIndex = 3
	backChip.root.Visible = false
	local function placeTab()
		local w = tab.Size.X.Offset
		local from = if backChip.root.Visible then lean + pad + backW + 8 else lean
		local to = if backChip.root.Visible then W - pad else W
		tab.Position = UDim2.fromOffset(math.floor(math.max((from + to) / 2, from + w / 2)), 0)
	end
	local function head(text: string)
		tabWords.Text = text
		tab.Size = UDim2.fromOffset(math.ceil(wide(text, Theme.type.hero.font, tabSize)) + 2 * Make.lean(tabH) + 28, tabH)
		placeTab()
	end
	head("PICK A COUNTRY")

	------------------------------------------------------------------
	-- The foot: the action at its far end (ROLL, then DRIVE), a line over it
	-- for what went wrong, the shares at its near end.
	------------------------------------------------------------------
	local actionW = math.floor(W * K.actionW)
	local actionX = footX + footW - actionW
	local mode: "roll" | "reel" | "drive" = "roll"
	local action = Button.new(pane, {
		text = "ROLL",
		kind = "primary",
		width = actionW,
		height = footH,
		style = { font = Theme.type.button.font, size = math.floor(footH * 0.56) },
		sound = "",
		round = true,
		raised = true,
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
	note.Position = UDim2.fromOffset(actionX + actionW, footY - 3)
	note.Size = UDim2.fromOffset(W - 2 * pad - lean, 16)
	note.TextXAlignment = Enum.TextXAlignment.Right
	note.TextTruncate = Enum.TextTruncate.None
	note.ZIndex = 5

	local chipH = math.floor(H * K.chipH)
	local chipY = footY + math.floor((footH - chipH) / 2)
	local chipX = span(chipY, chipH)
	local chipRoom = actionX - 10 - chipX
	local chips = Make.frame(pane, "Shares")
	chips.Position = UDim2.fromOffset(chipX, chipY)
	chips.Size = UDim2.fromOffset(chipRoom, chipH)
	type Chip = { block: ImageLabel, words: TextLabel, plain: string }
	local chipOf: { [number]: Chip } = {}
	local shownFor: string? = nil
	local function shares(code: string?)
		if code == shownFor then
			return
		end
		shownFor = code
		chips:ClearAllChildren()
		table.clear(chipOf)
		local odds = if code then PlateConfig.roll.digits[code] else nil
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
		local size = math.floor(chipH * 0.58)
		local font = Theme.type.label.font
		local function widths(at: number): ({ number }, number)
			local each, sum = {}, 0
			for i, d in order do
				local w = math.ceil(wide(`{d} DIGITS  {odds[d]}%`, font, at)) + 2 * chipLean + 8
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
			local chip = Make.round(chips, `D{d}`, chipH, FACE.chip.top, Theme.alpha.block)
			Make.fall(chip, FACE.chip.top, FACE.chip.foot)
			chip.Position = UDim2.fromOffset(x, 0)
			chip.Size = UDim2.fromOffset(each[i], chipH)
			local line = Make.round(chip, "Edge", chipH, Theme.color.text, GLASS.chipEdge, true)
			line.Size = UDim2.fromScale(1, 1)
			local words = Make.text(chip, "Words", `{d} DIGITS  <font color="#{Theme.color.gold:ToHex()}">{odds[d]}%</font>`, Theme.type.label, cream)
			words.RichText = true
			words.TextSize = size
			words.Size = UDim2.fromScale(1, 1)
			words.TextXAlignment = Enum.TextXAlignment.Center
			words.TextTruncate = Enum.TextTruncate.None
			chipOf[d] = { block = chip, words = words, plain = `{d} DIGITS  {odds[d]}%` }
			x += each[i] - chipLean + 6
		end
	end

	------------------------------------------------------------------
	-- Pick: the countries' cards on the stage, LATER.
	------------------------------------------------------------------
	local picker = Make.frame(pane, "Pick")
	picker.Size = UDim2.fromScale(1, 1)
	local n = math.max(#model.styles, 1)
	local across = math.clamp(model.across or 2, 1, n)
	local rows = math.ceil(n / across)
	local cardH = math.floor((stageH - (rows - 1) * K.cardGap) / rows)
	local cardLean = Make.lean(cardH)
	-- Slanted, a card overlaps the next by its lean less the gap between them.
	local over = cardLean - K.cardGap
	local _, rowW = span(stageY, cardH)
	local cardW = math.floor((rowW + (across - 1) * over) / across)
	local face = cardW - cardLean
	local inner = math.max(6, math.floor(cardH * 0.09))
	-- One plate box and one size of name for every card, so the four match:
	-- the widest plate's shape, the longest name (or its longest word, where
	-- it may take two lines), measured in the name's own face.
	local nameFont = Theme.type.hero.font
	local widest, longWord, longName = 1, 0, 0
	for _, st in model.styles do
		local shape = PlateStyles.sizeOf(st.sample, "short")
		widest = math.max(widest, shape.X / shape.Y)
		longName = math.max(longName, wide(string.upper(st.name), nameFont, 100) / 100)
		for _, word in string.split(string.upper(st.name), " ") do
			longWord = math.max(longWord, wide(word, nameFont, 100) / 100)
		end
	end
	-- Beside the plate, the name has what the plate leaves of the card's face.
	local plateW = math.floor(face * K.plateFace)
	local plateH = math.min(math.floor(cardH * K.plateH), math.floor(plateW / widest * 1.2))
	local nameRoom = face - plateW - 3 * inner - math.floor(cardLean / 2)
	local nameSize = math.min(math.floor(cardH * K.nameBeside), math.floor(nameRoom / longWord))
	local beside = across <= 2 and nameSize >= math.floor(cardH * K.nameMin)
	if not beside then
		-- Under it, the name has the face; the plate, the rest of the height.
		nameSize = math.min(math.floor(cardH * K.nameUnder), math.floor((face - 2 * inner) / longName))
		plateH = cardH - 2 * inner - nameSize - 8
		plateW = math.min(math.floor(plateH * widest), face - 2 * inner - math.floor(cardLean * plateH / cardH))
		plateH = math.min(plateH, plateW)
	end
	-- A card's middle at a height: its sides lean, so what stands on it
	-- follows them.
	local function midAt(y: number): number
		return cardW / 2 + cardLean * (0.5 - y / cardH)
	end
	type Card = { code: string, fill: ImageLabel, sheer: UIGradient, edge: ImageLabel, name: TextLabel, scale: UIScale, picked: boolean }
	local cards: { Card } = {}
	for i, st in model.styles do
		local col, row = (i - 1) % across, (i - 1) // across
		local y = stageY + row * (cardH + K.cardGap)
		local x = span(y, cardH) + col * (cardW - over)
		local card = Make.frame(picker, "Card_" .. st.code)
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromOffset(x + math.floor(cardW / 2), y + math.floor(cardH / 2))
		card.Size = UDim2.fromOffset(cardW, cardH)
		local scale = Make.scale(card)
		local ground = Make.card(card, "Fill", cardH, FACE.card.top, GLASS.card)
		ground.Size = UDim2.fromScale(1, 1)
		-- Darker and a little more see-through toward its foot (off while it
		-- is the picked card's light block).
		local sheer = Make.fall(ground, FACE.card.top, FACE.card.foot)
		sheer.Transparency = NumberSequence.new(0, (GLASS.cardFoot - GLASS.card) / (1 - GLASS.card))
		local outline = Make.card(card, "Edge", cardH, Theme.color.text, GLASS.cardEdge, true)
		outline.Size = UDim2.fromScale(1, 1)
		local art = Make.frame(card, "Plate")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Size = UDim2.fromOffset(plateW, plateH)
		local name = Make.text(card, "Name", string.upper(st.name), Theme.type.hero, cream)
		name.TextSize = nameSize
		name.AnchorPoint = Vector2.new(0.5, 0.5)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.TextTruncate = Enum.TextTruncate.None
		if beside then
			-- The plate against the card's near side, the name in what is left.
			local plateX = cardLean * (0.5 + plateH / (2 * cardH)) + inner
			art.Position = UDim2.fromOffset(math.floor(plateX + plateW / 2), math.floor(cardH / 2))
			local nameH = 2 * nameSize + 4
			local from = plateX + plateW + inner
			local to = cardW - cardLean * (0.5 + nameH / (2 * cardH)) - inner
			name.TextWrapped = true
			name.Position = UDim2.fromOffset(math.floor((from + to) / 2), math.floor(cardH / 2))
			name.Size = UDim2.fromOffset(math.floor(to - from), nameH)
		else
			local plateY = inner + plateH / 2
			art.Position = UDim2.fromOffset(math.floor(midAt(plateY)), math.floor(plateY))
			local nameY = cardH - inner - nameSize / 2 - 1
			name.Position = UDim2.fromOffset(math.floor(midAt(nameY)), math.floor(nameY))
			name.Size = UDim2.fromOffset(face, nameSize + 6)
		end
		-- Its own edge, so it reads on the light block of the picked card.
		local drawn = PlateStyles.draw(art, st.sample, "short")
		if drawn then
			Make.corner(drawn, 3)
			Make.stroke(drawn, Theme.color.ink, 1, 0.25)
		end
		local c: Card = { code = st.code, fill = ground, sheer = sheer, edge = outline, name = name, scale = scale, picked = false }
		table.insert(cards, c)
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 5
		hit.Parent = card
		-- (A picked card does not grow, as one in a strip does: in a grid it
		-- would lie over its neighbours and the pane's edge.)
		local function press(down: boolean)
			Motion.play(scale, if down then Theme.motion.pressDown else Theme.motion.pressUp, { Scale = if down then Theme.pressScale else 1 })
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
					Motion.play(scale, Theme.motion.pop, { Scale = 1 })
				end
			end)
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
		round = true,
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
			c.picked = on
			c.fill.ImageColor3 = if on then FACE.light else FACE.card.top
			c.fill.ImageTransparency = if on then 0 else GLASS.card
			c.sheer.Enabled = not on
			c.edge.ImageColor3 = if on then Theme.color.gold else Theme.color.text
			c.edge.ImageTransparency = if on then 0 else GLASS.cardEdge
			c.name.TextColor3 = if on then Theme.color.ink else cream
		end
		local showLater = failed and not working
		later.root.Visible = showLater
		chips.Visible = not showLater
		shares(chosen)
		-- Always the orange, faded until a country is picked (the frame's ROLL
		-- is the orange; a grey block read as no button at all).
		action.setKind("primary")
		action.setEnabled(chosen ~= nil and not working)
		action.setText(if working then "…" else "ROLL")
		note.Text = line
	end

	------------------------------------------------------------------
	-- The reel, where the cards stood.
	------------------------------------------------------------------
	local wonCell: Frame? = nil
	local wonKey = ""

	local function spin(key: string, style: Style, seconds: number)
		mode = "reel"
		picker:Destroy()
		chips.Visible = true
		shares(style.code)
		-- ROLL stays where it is, unlit: nothing on the pane jumps.
		action.setText("ROLL")
		action.setKind("primary")
		action.setEnabled(false)
		note.Text = ""
		wonKey = key
		head(string.upper(style.name))

		local bayLean = Make.lean(stageH)
		local bay = Make.frame(pane, "Reel")
		bay.AnchorPoint = Vector2.new(0.5, 0.5)
		bay.Position = UDim2.fromOffset(stageX + math.floor(stageW / 2), stageY + math.floor(stageH / 2))
		bay.Size = UDim2.fromOffset(stageW, stageH)
		local ground = Make.card(bay, "Ground", stageH, REEL_COLOR, GLASS.reel)
		ground.Size = UDim2.fromScale(1, 1)
		-- The plates are cut by a box inside the bay's slanted sides (a frame
		-- can only cut square): they run down its middle and never reach them.
		local window = Make.frame(bay, "Window")
		window.Position = UDim2.fromOffset(bayLean, 3)
		window.Size = UDim2.fromOffset(stageW - 2 * bayLean, stageH - 6)
		window.ClipsDescendants = true
		local outline = Make.card(bay, "Edge", stageH, Theme.color.gold, GLASS.reelEdge, true)
		outline.Size = UDim2.fromScale(1, 1)
		outline.ZIndex = 4
		-- The plates hang from the window's middle.
		local mid = Make.frame(window, "Middle")
		mid.Position = UDim2.fromScale(0.5, 0.5)
		mid.Size = UDim2.fromOffset(0, 0)
		local strip = Make.frame(mid, "Strip")
		strip.Size = UDim2.fromOffset(0, 0)
		local shape = PlateStyles.sizeOf(key, "short")
		local plateWide = math.min(
			math.floor(stageW * K.reelPlate),
			math.floor(stageH * K.reelTall * shape.X / shape.Y),
			math.floor((stageW - 2 * bayLean - 16) / MOVE.wonScale)
		)
		local plateTall = math.floor(plateWide * shape.Y / shape.X)
		local step = plateTall + math.floor(plateTall * K.reelGap)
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
			cell.Size = UDim2.fromOffset(plateWide, plateTall)
			local drawn = PlateStyles.draw(cell, shown or style.sample, "short")
			if drawn then
				Make.corner(drawn, 4)
			end
			if i == count then
				wonCell = cell
			end
		end
		-- Where a plate stops: a short gold mark inside each of the bay's sides.
		for _, side in { 0, 1 } do
			local mark = Make.frame(bay, "Mark", Theme.color.gold, 0)
			mark.AnchorPoint = Vector2.new(side, 0.5)
			mark.Position = UDim2.new(side, (if side == 0 then 1 else -1) * (math.floor(bayLean / 2) + 10), 0.5, 0)
			mark.Size = UDim2.fromOffset(18, 4)
			mark.ZIndex = 3
			Make.corner(mark, 2)
		end
		if not calm then
			local scale = Make.scale(bay)
			scale.Scale = MOVE.reelFrom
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
		if not bay.Parent then
			return
		end

		-- It is the player's: it steps out in a gold outline and the plates
		-- either side fall back. The bay keeps its size.
		local won = wonCell :: Frame
		won.ZIndex = 3
		local ring = Make.frame(won, "Ring")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.new(1, 8, 1, 8)
		Make.corner(ring, Theme.radius.sm)
		Make.stroke(ring, Theme.color.gold, 2, 0)
		local out = Make.scale(won)
		local half = math.ceil(plateTall * MOVE.wonScale / 2) + 8
		for _, side in { 0, 1 } do
			local shade = Make.frame(window, "FallBack", REEL_COLOR, 1)
			shade.AnchorPoint = Vector2.new(0, side)
			shade.Position = UDim2.fromScale(0, side)
			shade.Size = UDim2.new(1, 0, 0.5, -half)
			shade.ZIndex = 2
			Motion.play(shade, Theme.motion.fade, { BackgroundTransparency = GLASS.fallBack })
		end
		if calm then
			out.Scale = MOVE.wonScale
		else
			Motion.play(out, Theme.motion.pop, { Scale = MOVE.wonScale })
			task.wait(Theme.motion.pop.seconds)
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

	local function ready(digits: number?, words: string)
		mode = "drive"
		-- The share it landed in is the light block (its odds in dark: gold
		-- does not read on cream).
		local chip = if digits then chipOf[digits] else nil
		if chip then
			chip.block.ImageColor3 = FACE.light
			chip.block.ImageTransparency = 0
			local f = chip.block:FindFirstChild("Fall")
			if f and f:IsA("UIGradient") then
				f.Enabled = false
			end
			chip.words.RichText = false
			chip.words.Text = chip.plain
			chip.words.TextColor3 = Theme.color.ink
		end
		action.setText(words)
		action.setKind("primary")
		action.setEnabled(true)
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

	local function placeBack()
		local on = onBack ~= nil and mode == "roll" and WelcomeCars.backLook() == "tab"
		if backChip.root.Visible ~= on then
			backChip.root.Visible = on
			placeTab()
		end
	end
	local watching = game:GetService("Players").LocalPlayer:GetAttributeChangedSignal(WelcomeCars.BACK_ATTRIBUTE):Connect(placeBack)
	pane.Destroying:Once(function()
		watching:Disconnect()
	end)

	return {
		paint = paint,
		spin = spin,
		lift = lift,
		ready = ready,
		leave = leave,
		backable = function(f: (() -> ())?)
			onBack = f
			placeBack()
		end,
	}
end

return WelcomePlate
