--!strict
-- The welcome's first step, CHOOSE YOUR STARTER CAR, in the "Sunset
-- hajwala" theme: the owner's pick of 2026-11-12 from the enhance round
-- (concept welcome_push_H, "the three cars parked on the highway shoulder
-- as the scene itself": "then do the same for this ... reiterate and view
-- until literally 1:1"). No panel: one painted scene fills the screen edge
-- to edge, the game's own three starters parked in a row on the shoulder of
-- the highway at sunset (Make.art.welcomePlate: the concept with its labels
-- taken off and its cars repainted as ours). Over it:
--   the title   a slanted dark block hanging from the screen's top, beside
--               Roblox's buttons, its words level with them
--   a plate     under each car: its name and its drive on a slanted block.
--               The picked one is the light block with dark words
--               (selection by inversion). A tap on a car or its plate picks
--   the action  bottom right: DRIVE KAMRI, the one orange button
-- It draws in a gui of its own that covers the whole screen (a notch's
-- strips and the top bar too), and keeps everything a finger must reach
-- inside the safe area the rest of the welcome is drawn in. Welcome owns the
-- choice and the talk with the server; this draws them and hands taps back.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local TopBar = require(Client:WaitForChild("TopBar"))

local WelcomeCars = {}

export type Car = { id: string, name: string, drive: string }
export type Model = {
	touch: boolean,
	-- The gui the rest of the welcome is in: its box is the screen's safe
	-- area. This screen's gui stands just under it.
	safe: ScreenGui,
	displayOrder: number,
	-- The starters, in the order they stand in the picture (ShopConfig's).
	cars: { Car },
	chosen: () -> string?,
	pick: (id: string) -> (),
	act: () -> (),
	-- Studio only: a small SKIP in the corner (Welcome's), nil for none.
	skip: (() -> ())?,
}
export type Built = {
	gui: ScreenGui,
	-- Painted again: the pick, the action's words (`working`: the server is
	-- being asked) and a line for what went wrong ("" for nothing).
	paint: (working: boolean, note: string) -> (),
	-- The car is the player's: its plate stays, the others and the action
	-- go, and the title says so.
	won: (id: string, en: string, ar: string) -> (),
	-- The screen goes dark; returns the seconds that takes.
	cover: () -> number,
	destroy: () -> (),
}

-- The picture, in its own pixels (Make.art.welcomePlateSize, 1376 x 768).
--   carTop, carTopAt   the nearest car's roof, and how far down the screen
--     it stands (a share of the height: the concept's is 0.34).
--   tall     the picture is laid at least this many times the screen's
--     height, so it reaches under a phone's home bar.
--   spots    each starter's plate: the middle of its top edge.
--   cars     each starter's box, for a tap on the car itself.
local SCENE = {
	carTop = 310,
	carTopAt = 0.34,
	tall = 1.1,
	spots = {
		{ x = 440, y = 612 },
		{ x = 815, y = 528 },
		{ x = 1150, y = 492 },
	},
	cars = {
		Rect.new(150, 310, 645, 600),
		Rect.new(525, 298, 995, 520),
		Rect.new(835, 292, 1250, 475),
	},
}
-- Shares of the room (the concept's, 1584 x 672): the title's block (how
-- far down the screen it hangs, and what it keeps clear at the far end), a
-- plate's height and width (the nearest car's is the wider), the action,
-- and the margins round it.
local SIZE = {
	title = 0.168,
	titleRight = 0.04,
	tagH = 0.125,
	tagW = 0.25,
	tagWide = 0.29,
	actionW = 0.33,
	actionH = 0.14,
	marginX = 0.03,
	marginY = 0.05,
}
-- A capital's width as a share of its size (the store's EM), for a title
-- that fits its block.
local EM = 0.5
-- Roblox's buttons sit this share of the inset's height under its middle
-- (Chrome's TOP_ROW_DROP).
local TOP_ROW_DROP = 5 / 58
-- The picked plate steps out by this.
local PICK_SCALE = 1.05
local COVER = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

function WelcomeCars.build(model: Model): Built
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaWelcomeScene"
	gui.ResetOnSpawn = false
	-- The whole screen: under the top bar and into a notch's strips.
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = model.displayOrder
	gui.Parent = player:WaitForChild("PlayerGui")
	-- Its size comes a frame after it is parented.
	local tries = 0
	while (gui.AbsoluteSize.X < 2 or model.safe.AbsoluteSize.X < 2) and tries < 30 do
		tries += 1
		task.wait()
	end
	local full = gui.AbsoluteSize
	local safePos = model.safe.AbsolutePosition - gui.AbsolutePosition
	local safeSize = model.safe.AbsoluteSize
	local touch = model.touch
	local s, room = Theme.fit(touch, safeSize)

	-- Nothing under it is pressed, and what the picture does not reach is
	-- the dusk ground, not the world.
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.AutoButtonColor = false
	back.Text = ""
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Theme.color.ground
	back.Size = UDim2.fromScale(1, 1)
	back:SetAttribute(Hover.BLOCK, true)
	back.Parent = gui

	-- The safe area, in reference pixels.
	local root = Make.frame(gui, "Cars")
	root.Position = UDim2.fromOffset(safePos.X, safePos.Y)
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- The picture: across the whole screen, its middle on the safe area's,
	-- two halves side by side (Make.art).
	local art = Make.art.welcomePlateSize
	local leftIn, topIn = safePos.X / s, safePos.Y / s
	local rightIn = (full.X - safePos.X - safeSize.X) / s
	local bottomIn = (full.Y - safePos.Y - safeSize.Y) / s
	local side = math.max(leftIn, rightIn, 0)
	local k = math.max((room.X + 2 * side) / art.X, (room.Y + topIn + bottomIn) * SCENE.tall / art.Y)
	local pw, ph = art.X * k, art.Y * k
	local px = math.floor((room.X - pw) / 2)
	local py = math.floor(math.clamp(SCENE.carTopAt * room.Y - SCENE.carTop * k, room.Y + bottomIn - ph, -topIn))
	local halfW = math.ceil(pw / 2)
	local left = Make.image(root, "SceneLeft", Make.art.welcomePlateLeft)
	left.Position = UDim2.fromOffset(px, py)
	left.Size = UDim2.fromOffset(halfW, math.ceil(ph))
	local right = Make.image(root, "SceneRight", Make.art.welcomePlateRight)
	-- A pixel under the first, so no line shows between them.
	right.Position = UDim2.fromOffset(px + halfW - 1, py)
	right.Size = UDim2.fromOffset(halfW, math.ceil(ph))

	------------------------------------------------------------------
	-- The title: a block hanging from the screen's top, from Roblox's
	-- buttons to near the far edge.
	------------------------------------------------------------------
	local rowLeft = TopBar.rowLeft()
	local titleX = if rowLeft then math.max((rowLeft - model.safe.AbsolutePosition.X) / s, 10) else 10
	local titleFoot = math.floor(room.Y * SIZE.title)
	-- Its top is off the screen, so only its foot's corners show.
	local over = 14
	local titleH = titleFoot + topIn + over
	local titleW = math.floor(room.X * (1 - SIZE.titleRight) - titleX)
	local title = Make.slant(root, "Title", titleH, Theme.color.block, Theme.alpha.block)
	title.Position = UDim2.fromOffset(titleX, -topIn - over)
	title.Size = UDim2.fromOffset(titleW, titleH)
	local titleLean = Make.lean(titleH)
	-- Its words: level with Roblox's buttons, or in the block's middle
	-- where there are none.
	local inset = GuiService:GetGuiInset().Y
	local middle = if inset > 0 then inset * (0.5 + TOP_ROW_DROP) / s - topIn else titleFoot / 2
	local en, ar = Loc.both("welcome.cars.title")
	local inner = titleW - 2 * titleLean - 20
	local row = Make.frame(root, "TitleRow")
	row.Position = UDim2.fromOffset(titleX + titleLean + 10, middle - titleFoot / 2)
	row.Size = UDim2.fromOffset(inner, titleFoot)
	local rowList = Make.list(row, false, 10)
	rowList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	-- The concept's title is a warm cream, not the plain light of a label.
	local cream = Theme.color.text:Lerp(Theme.color.gold, 0.4)
	local words = Make.text(row, "Words", en, Theme.type.hero, cream)
	words.AutomaticSize = Enum.AutomaticSize.X
	words.Size = UDim2.fromOffset(0, titleFoot)
	words.TextTruncate = Enum.TextTruncate.None
	words.LayoutOrder = 1
	local wordsAr = Make.text(row, "WordsAr", ar, Theme.type.arabic, Theme.color.gold)
	wordsAr.AutomaticSize = Enum.AutomaticSize.X
	wordsAr.Size = UDim2.fromOffset(0, titleFoot)
	wordsAr.TextTruncate = Enum.TextTruncate.None
	wordsAr.LayoutOrder = 2
	local function say(text: string, arabic: string)
		-- As large as the block's height takes, or as fits its width with
		-- the Arabic beside it.
		local letters = math.max(utf8.len(text) :: number, 1) + math.max(utf8.len(arabic) :: number, 0) * 0.45 + 1
		local size = math.min(math.floor(titleFoot * 0.52), math.floor(inner / (letters * EM)))
		words.Text = text
		words.TextSize = size
		wordsAr.Text = arabic
		wordsAr.TextSize = math.max(11, math.floor(size * 0.45))
		wordsAr.Visible = arabic ~= ""
	end
	say(en, ar)

	------------------------------------------------------------------
	-- A plate under each car.
	------------------------------------------------------------------
	type Tag = { id: string, root: Frame, back: ImageLabel, rim: Frame, name: TextLabel, chip: ImageLabel, chipText: TextLabel, scale: UIScale, picked: boolean }
	local tags: { Tag } = {}
	local tagH = math.floor(room.Y * SIZE.tagH)
	local lean = Make.lean(tagH)
	local function hit(name: string, x: number, y: number, w: number, h: number, id: string, tag: Tag?): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(w, h)
		b.Parent = root
		b.Activated:Connect(function()
			model.pick(id)
		end)
		if tag then
			local function press(down: boolean)
				local rest = if tag.picked then PICK_SCALE else 1
				Motion.play(tag.scale, if down then Theme.motion.pressDown else Theme.motion.pressUp, { Scale = if down then rest * Theme.pressScale else rest })
			end
			b.MouseButton1Down:Connect(function()
				press(true)
			end)
			b.MouseButton1Up:Connect(function()
				press(false)
			end)
			b.MouseLeave:Connect(function()
				press(false)
			end)
		end
		return b
	end
	for i, car in model.cars do
		local spot, box = SCENE.spots[i], SCENE.cars[i]
		if not spot or not box then
			break
		end
		local tw = math.floor(room.X * (if i == 1 then SIZE.tagWide else SIZE.tagW))
		local x = math.clamp(math.floor(px + spot.x * k - tw / 2), 10, math.floor(room.X - 10 - tw))
		local y = math.floor(py + spot.y * k)
		-- The car itself, under its plate in the order of things.
		hit("Car_" .. car.id, px + box.Min.X * k, py + box.Min.Y * k, box.Width * k, box.Height * k, car.id, nil)

		local tag = Make.frame(root, "Plate_" .. car.id)
		tag.AnchorPoint = Vector2.new(0.5, 0.5)
		tag.Position = UDim2.fromOffset(x + tw / 2, y + tagH / 2)
		tag.Size = UDim2.fromOffset(tw, tagH)
		local scale = Make.scale(tag)
		-- Solid to its foot (not Make.slant's smoked glass: over the bright
		-- road a plate's lower half let the road through, and its words with
		-- it; seen in the emulator, 2026-11-12).
		local tagBack = Make.image(tag, "Back", Make.art.slant, Theme.color.block, Theme.alpha.block)
		tagBack.ScaleType = Enum.ScaleType.Slice
		tagBack.SliceCenter = Make.art.slantSlice
		tagBack.SliceScale = tagH / Make.art.slantHeight
		tagBack.Size = UDim2.fromOffset(tw, tagH)
		-- A gold hairline along its top edge (the concept's resting plates).
		local rim = Make.frame(tag, "Rim", Theme.color.gold, 0.35)
		rim.Position = UDim2.fromOffset(lean + 3, 0)
		rim.Size = UDim2.fromOffset(tw - lean - 8, 1)
		local nameSize = math.floor(tagH * 0.54)
		local chipH = math.floor(tagH * 0.4)
		local chipW = math.floor(chipH * 2.1)
		local name = Make.text(tag, "Name", string.upper(car.name), Theme.type.hero, cream)
		name.TextSize = nameSize
		name.Position = UDim2.fromOffset(lean + 14, 0)
		name.Size = UDim2.fromOffset(tw - 2 * lean - 30 - chipW, tagH)
		name.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = nameSize
		cap.MinTextSize = 10
		cap.Parent = name
		local chip = Make.slant(tag, "Drive", chipH, Theme.color.gold)
		chip.AnchorPoint = Vector2.new(1, 0.5)
		chip.Position = UDim2.fromOffset(tw - lean - 10, math.floor(tagH * 0.6))
		chip.Size = UDim2.fromOffset(chipW, chipH)
		local chipText = Make.text(tag, "DriveText", car.drive, Theme.type.label, Theme.color.goldInk)
		chipText.TextSize = math.floor(chipH * 0.66)
		chipText.AnchorPoint = Vector2.new(1, 0.5)
		chipText.Position = chip.Position
		chipText.Size = chip.Size
		chipText.TextXAlignment = Enum.TextXAlignment.Center
		local t: Tag = { id = car.id, root = tag, back = tagBack, rim = rim, name = name, chip = chip, chipText = chipText, scale = scale, picked = false }
		table.insert(tags, t)
		hit("Hit_" .. car.id, x, y, tw, tagH, car.id, t)
		Motion.arrive(tag, Vector2.new(0, Theme.slide), 0.12 + i * 0.07)
	end

	------------------------------------------------------------------
	-- The action, and over it a line for what went wrong.
	------------------------------------------------------------------
	local aw, ah = math.floor(room.X * SIZE.actionW), math.floor(room.Y * SIZE.actionH)
	local ax = math.floor(room.X * (1 - SIZE.marginX)) - aw
	local ay = math.floor(room.Y * (1 - SIZE.marginY)) - ah
	local names: { [string]: string } = {}
	local longest = 4
	for _, car in model.cars do
		names[car.id] = string.upper(car.name)
		longest = math.max(longest, utf8.len(car.name) :: number)
	end
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = aw,
		height = ah,
		style = {
			font = Theme.type.button.font,
			-- DRIVE and the longest name fit.
			size = math.min(math.floor(ah * 0.5), math.floor((aw - 2 * Make.lean(ah) - 16) / ((longest + 6) * EM))),
		},
		sound = "",
		onActivated = model.act,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(ax, ay)
	Motion.arrive(action.root, Vector2.new(0, Theme.slide), 0.4)
	local note = Make.text(root, "Note", "", Theme.type.label, Theme.color.error)
	note.AnchorPoint = Vector2.new(1, 1)
	note.Position = UDim2.fromOffset(ax + aw, ay - 6)
	note.Size = UDim2.fromOffset(math.floor(room.X * 0.6), 18)
	note.TextXAlignment = Enum.TextXAlignment.Right
	note.TextTruncate = Enum.TextTruncate.None

	local skipNow = model.skip
	if skipNow then
		local skip = Instance.new("TextButton")
		skip.Name = "StudioSkip"
		skip.AutoButtonColor = false
		skip.BorderSizePixel = 0
		skip.BackgroundColor3 = Theme.color.block
		skip.BackgroundTransparency = 0.2
		skip.AnchorPoint = Vector2.new(0, 1)
		skip.Position = UDim2.fromOffset(10, room.Y - 10)
		skip.Size = UDim2.fromOffset(110, 26)
		skip.Text = "SKIP (STUDIO)"
		skip.TextSize = 11
		skip.TextColor3 = Theme.color.textDim
		skip.FontFace = Theme.type.label.font
		Make.corner(skip, Theme.radius.sm)
		skip.Parent = root
		skip.Activated:Connect(skipNow)
	end

	local done = false
	local function paint(working: boolean, line: string)
		if done then
			return
		end
		local chosen = model.chosen()
		for _, t in tags do
			local on = t.id == chosen
			t.back.ImageColor3 = if on then Theme.color.text else Theme.color.block
			t.rim.Visible = not on
			t.name.TextColor3 = if on then Theme.color.ink else cream
			t.chip.ImageColor3 = if on then Theme.color.ink else Theme.color.gold
			t.chipText.TextColor3 = if on then Theme.color.text else Theme.color.goldInk
			if on ~= t.picked then
				t.picked = on
				Motion.play(t.scale, Theme.motion.pick, { Scale = if on then PICK_SCALE else 1 })
			end
		end
		local name = if chosen then names[chosen] else nil
		if working then
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText("…")
		elseif name then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(Loc.t("welcome.cars.drive", { name = name }, `DRIVE {name}`))
		else
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText(Loc.t("welcome.cars.pick", nil, "PICK A CAR"))
		end
		note.Text = line
	end
	paint(false, "")

	return {
		gui = gui,
		paint = paint,
		won = function(id: string, text: string, arabic: string)
			done = true
			say(text, arabic)
			action.root.Visible = false
			note.Text = ""
			for _, t in tags do
				t.root.Visible = t.id == id
			end
			for _, c in root:GetChildren() do
				if c:IsA("TextButton") then
					c.Active = false
					-- (Studio's SKIP goes; the cars' and plates' are clear.)
					c.Visible = c.BackgroundTransparency == 1
				end
			end
		end,
		cover = function(): number
			local dark = Make.frame(gui, "Dark", Color3.new(0, 0, 0), 1)
			dark.Size = UDim2.fromScale(1, 1)
			dark.ZIndex = 20
			if Motion.calm() then
				dark.BackgroundTransparency = 0
				return 0
			end
			TweenService:Create(dark, COVER, { BackgroundTransparency = 0 }):Play()
			return COVER.Time
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return WelcomeCars
