--!strict
-- The cash: the coin and the number. Its looks (LOOKS; the LocalPlayer
-- attribute `CashLook` names one, unset the first, the pill: the owner's pick
-- of the nine, 2026-12-06, "ok cash do 1", and the CASH chip that walked them
-- went):
-- "pill"  (the owner, 2026-12-06, of the coin rounds: "lets do something like
--         this [coin2_A_pill] but with the better looking gold coin like this
--         [round one's struck coin]"): a dark pill with round ends, the coin
--         over its left end and a little taller, the number upright in cream.
-- Then, the same day, on seeing it: "make some more variations that match the
-- rest of the game - let me switch between the variations". Each of these is
-- drawn in the language of something already on the screen:
-- "glass" the left column's glass tiles (and every title's block): the dark
--         block in its hairline, a corner of 7, the number in gold.
-- "line"  that glass with a line of sand gold along its foot (the glass tiles
--         with their line, the "finished" row).
-- "roblox" Roblox's own round button beside it and the tools' discs: near
--         black, all but solid, round ends, the number in cream.
-- "paint" the STORE tile's paint (orange to rose) as a square holding the
--         coin, joined to the tile's dark aubergine foot holding the number.
-- "ring"  the ringed tiles: a warm dark inside a 2 px edge of sand to rose.
-- "gold"  the gold chips (a price's discount, the picked thing): sand gold,
--         the number in its dark ink, the coin on a dark disc.
-- "cream" the picked tab's inversion: cream, the number in the dark ink.
-- "slant" the slanted dark block (the owner's pick of 2026-11-12, concepts
--         store_passes_A, garage_D and cars_C), the cash until 2026-12-06;
--         the dealership's price still wears it.
-- Then (the owner, 2026-12-08: "for the point / money counter add the options
-- back and create more"; a test panel walked them all; the owner kept the
-- pill, 2026-12-09: "cash: option 1"):
-- "raised" one of the left menu's raised buttons, its face over a lip, in the
--         menu's own orange; "raised_dark" / "raised_white" / "raised_gold".
-- "bare"  the coin and the number in an outline, nothing behind them.
-- "odo"   an odometer's drums, a digit each.
-- Every look but "slant" shows the struck gold coin, cut out of concept
-- coin/coin_A_endblock.png (assets/generated/ui/coin/coin_gold.png).
-- A chip made to `follow` the attribute redraws itself when it changes.
-- The number counts to a new value instead of jumping (the spec §6: "Count,
-- don't jump"); the first value shown lands at once.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local TilePaint = require(UI.Parent:WaitForChild("TilePaint"))

local CurrencyChip = {}

export type Chip = {
	root: Frame,
	-- `instant`: no count (the screen has just opened).
	set: (amount: number, instant: boolean?) -> (),
}

export type Look = "pill" | "glass" | "line" | "roblox" | "paint" | "ring" | "gold" | "cream" | "slant" | "raised" | "raised_dark" | "raised_white" | "raised_gold" | "bare" | "odo"
local LOOKS: { Look } = {
	"pill",
	"raised",
	"raised_dark",
	"raised_white",
	"raised_gold",
	"bare",
	"odo",
	"glass",
	"line",
	"roblox",
	"paint",
	"ring",
	"gold",
	"cream",
	"slant",
}
CurrencyChip.LOOKS = LOOKS
CurrencyChip.ATTRIBUTE = "CashLook"

-- The struck gold coin (see the top of the file).
local COIN = "rbxassetid://101981017536077"
CurrencyChip.COIN = COIN
-- The pill's measures as shares of the chip's height (the coin's), off
-- concept coin2_A_pill: pill 126 px tall under a 158 px coin.
local PILL = {
	height = 0.8,
	-- The number's size, of the chip's height.
	text = 0.54,
	-- Space between the coin's edge and the number, and after the number.
	gap = 0.16,
	tail = 0.4,
	-- How see-through the pill is: a little of the sky shows (the concept).
	alpha = 0.12,
}
-- The blocks' measures, shares of the chip's height: the coin, the number,
-- the padding at the number's end and between the two, a corner (the
-- tiles' 7 at their 52).
local BLOCK = { coin = 0.66, text = 0.5, pad = 0.2, gap = 0.12, radius = 7 / 52 }
-- Colours borrowed from the left column's tiles (TopBar TILES) and Roblox's
-- own button (TopBar DISC_COLOR), so the cash matches what it stands beside.
local TILE = {
	paint = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
	foot = Color3.fromRGB(34, 26, 42),
	hair = Color3.fromRGB(234, 184, 124),
	ringFill = { Color3.fromRGB(114, 85, 54), Color3.fromRGB(92, 44, 38) },
	ringRim = { Color3.fromRGB(238, 188, 126), Color3.fromRGB(216, 144, 114) },
	disc = Color3.fromRGB(18, 18, 21),
	discAlpha = 0.08,
}

-- A raised look's face (top, foot), its lip and its number; "raised" itself
-- takes the left menu's (TilePaint). Shares of the chip's height.
local RAISED: { [string]: { Color3 } } = {
	raised_dark = { Color3.fromHex("#574B64"), Color3.fromHex("#352B40"), Color3.fromHex("#150F1C"), Color3.new(1, 1, 1) },
	raised_white = { Color3.fromHex("#FFFFFF"), Color3.fromHex("#F1E7DB"), Color3.fromHex("#A8998C"), Theme.color.ink },
	raised_gold = { Color3.fromHex("#FFE08A"), Color3.fromHex("#F5B32E"), Color3.fromHex("#A8650A"), Color3.fromHex("#3A2105") },
}
local LIFT = { face = 0.82, lip = 0.09, radius = 0.22, text = 0.52 }
local ODO = { tall = 0.8, wide = 0.42, text = 0.6, comma = 4 }
local HEAVY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)

-- The cash's numerals: the game's (italic) or upright (the pill).
local UPRIGHT = Font.new(Theme.type.numberBig.font.Family, Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local function numberIn(parent: Instance, height: number, size: number, color: Color3, upright: boolean?): TextLabel
	local number = Make.text(parent, "Amount", "", Theme.type.numberBig, color)
	if upright then
		number.FontFace = UPRIGHT
	end
	number.AutomaticSize = Enum.AutomaticSize.X
	number.Size = UDim2.fromOffset(0, height)
	number.TextSize = math.floor(size)
	number.TextTruncate = Enum.TextTruncate.None
	return number
end

local function coinIn(parent: Instance, size: number): ImageLabel
	local coin = Make.image(parent, "Coin", COIN)
	coin.Size = UDim2.fromOffset(size, size)
	return coin
end

local function gradient(o: Instance, colors: { Color3 }, rotation: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(colors[1], colors[2])
	g.Rotation = rotation
	g.Parent = o
end

local function pill(root: Frame, height: number): TextLabel
	local coinS = height
	local barH = math.floor(height * PILL.height)
	local l = Make.list(root, false, -math.floor(coinS / 2))
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	local coin = coinIn(root, coinS)
	coin.LayoutOrder = 1
	coin.ZIndex = 2
	local bar = Make.frame(root, "Back", Theme.color.block, PILL.alpha)
	bar.LayoutOrder = 2
	bar.AutomaticSize = Enum.AutomaticSize.X
	bar.Size = UDim2.fromOffset(0, barH)
	Make.corner(bar, Theme.radius.pill)
	Make.pad(bar, 0, math.floor(height * PILL.tail), 0, math.floor(coinS / 2 + height * PILL.gap))
	return numberIn(bar, barH, height * PILL.text, Theme.color.text, true)
end

-- One block holding the coin and the number: `fill` and its see-through,
-- `radius` (nil: the tiles' corner; Theme.radius.pill: round ends).
local function block(root: Frame, height: number, fill: Color3, alpha: number, radius: number?, ink: Color3): (Frame, TextLabel, ImageLabel)
	local back = Make.frame(root, "Back", fill, alpha)
	back.AutomaticSize = Enum.AutomaticSize.X
	back.Size = UDim2.fromOffset(0, height)
	Make.corner(back, radius or math.floor(height * BLOCK.radius + 0.5))
	local pad = math.floor(height * BLOCK.pad)
	-- The coin's side: as far from the edge as from the top and foot.
	local coinS = math.floor(height * BLOCK.coin)
	local near = math.floor((height - coinS) / 2)
	Make.pad(back, 0, pad, 0, near)
	Make.list(back, false, math.floor(height * BLOCK.gap))
	local coin = coinIn(back, coinS)
	coin.LayoutOrder = 1
	local number = numberIn(back, height, height * BLOCK.text, ink)
	number.LayoutOrder = 2
	return back, number, coin
end

local function raised(root: Frame, height: number, look: string): TextLabel
	local own = RAISED[look]
	local from, to, lipColor = TilePaint.raised("store", "fade")
	local ink = Color3.new(1, 1, 1)
	if own then
		from, to, lipColor, ink = own[1], own[2], own[3], own[4]
	end
	local faceH, down = math.floor(height * LIFT.face), math.max(3, math.floor(height * LIFT.lip))
	local top, r = math.floor((height - faceH - down) / 2), math.floor(height * LIFT.radius)
	local face, number = block(root, faceH, Color3.new(1, 1, 1), 0, r, ink)
	face.Position = UDim2.fromOffset(0, top)
	face.ZIndex = 2
	gradient(face, { from, to }, 70)
	number.FontFace = HEAVY
	number.TextSize = math.floor(height * LIFT.text)
	-- As wide as the face, which is as wide as its number ("line" below).
	local lip = Make.frame(root, "Lip", lipColor, 0)
	lip.Position = UDim2.fromOffset(0, top + down)
	Make.corner(lip, r)
	local function fit()
		local abs = face.AbsoluteSize
		lip.Size = UDim2.fromOffset(if abs.Y > 0 then abs.X * faceH / abs.Y else 0, faceH)
	end
	face:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return number
end

local function bare(root: Frame, height: number): TextLabel
	Make.list(root, false, math.floor(height * 0.14))
	local coin = coinIn(root, math.floor(height * 0.9))
	coin.LayoutOrder = 1
	local number = numberIn(root, height, height * 0.68, Color3.new(1, 1, 1))
	number.LayoutOrder = 2
	number.FontFace = HEAVY
	local s = Make.stroke(number, Theme.color.ground, 2.5, 0.08)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	return number
end

-- The number is kept unseen; its drums read it.
local function odo(root: Frame, height: number): TextLabel
	Make.list(root, false, math.floor(height * 0.12))
	local coin = coinIn(root, math.floor(height * 0.9))
	coin.LayoutOrder = 1
	local dark = Color3.fromHex("#120C19")
	local lit = Color3.fromHex("#3A3342")
	local case = Make.frame(root, "Case", dark, 0)
	case.LayoutOrder = 2
	local h, w = math.floor(height * ODO.tall), math.floor(height * ODO.wide)
	Make.corner(case, 6)
	local number = numberIn(root, height, height * ODO.text, Theme.color.text)
	number.Visible = false
	local drums: { TextLabel } = {}
	local drawn = -1
	local function show()
		local digits = (number.Text:gsub("%D", ""))
		if #digits ~= drawn then
			drawn = #digits
			case:ClearAllChildren()
			Make.corner(case, 6)
			table.clear(drums)
			local x = 3
			for i = 1, #digits do
				local d = Make.frame(case, "Drum", Color3.new(1, 1, 1), 0)
				d.Position = UDim2.fromOffset(x, 3)
				d.Size = UDim2.fromOffset(w, h - 6)
				local g = Instance.new("UIGradient")
				g.Rotation = 90
				local edge = lit:Lerp(dark, 0.75)
				g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, edge), ColorSequenceKeypoint.new(0.5, lit), ColorSequenceKeypoint.new(1, edge) })
				g.Parent = d
				local t = numberIn(d, h - 6, height * ODO.text, Color3.new(1, 1, 1), true)
				t.AutomaticSize = Enum.AutomaticSize.None
				t.Size = UDim2.fromOffset(w, h - 6)
				t.TextXAlignment = Enum.TextXAlignment.Center
				drums[i] = t
				-- A little room where the commas were.
				x += w + (if i < #digits and (#digits - i) % 3 == 0 then ODO.comma else 1)
			end
			case.Size = UDim2.fromOffset(x + 2, h)
		end
		for i, t in drums do
			t.Text = digits:sub(i, i)
		end
	end
	number:GetPropertyChangedSignal("Text"):Connect(show)
	show()
	return number
end

local function slant(root: Frame, height: number): TextLabel
	local back = Make.slant(root, "Back", height, Theme.color.block, Theme.alpha.block)
	back.Size = UDim2.fromScale(1, 1)
	local row = Make.frame(root, "Row")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, height)
	local lean = Make.lean(height)
	Make.pad(row, 0, lean + 8, 0, lean + 2)
	Make.list(row, false, 6)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	-- The concept's coin is 60 of the block's 84.
	local coinS = math.floor(height * 0.72)
	coin.Size = UDim2.fromOffset(coinS, coinS)
	local number = numberIn(row, height, height * 0.56, Theme.color.gold)
	number.LayoutOrder = 2
	return number
end

local function build(root: Frame, height: number, look: Look): TextLabel
	if look == "pill" then
		return pill(root, height)
	elseif look == "slant" then
		return slant(root, height)
	elseif look == "bare" then
		return bare(root, height)
	elseif look == "odo" then
		return odo(root, height)
	elseif look == "raised" or RAISED[look] then
		return raised(root, height, look)
	elseif look == "glass" or look == "line" then
		local back, number = block(root, height, Theme.color.block, Theme.alpha.block, nil, Theme.color.gold)
		Make.stroke(back, Theme.color.line, Theme.stroke.hair)
		if look == "line" then
			-- A line along the foot, clear of the corners, over the block.
			local r = math.floor(height * BLOCK.radius + 0.5)
			-- Over the block and out of its row, sized in pixels from it: a
			-- scale-sized child of a frame that sizes itself to its content
			-- stretches that frame.
			local f = Make.frame(root, "Line", Theme.color.gold, 0)
			f.ZIndex = 2
			local lift = math.max(2, math.floor(height * 0.06))
			local function place()
				-- AbsoluteSize is the screen's pixels; the gui may be scaled.
				local abs = back.AbsoluteSize
				local w = if abs.Y > 0 then abs.X * height / abs.Y else 0
				f.Size = UDim2.fromOffset(math.max(w - 2 * (r + 2), 0), 2)
				f.Position = UDim2.fromOffset(r + 2, height - lift - 2)
			end
			back:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
			place()
		end
		return number
	elseif look == "roblox" then
		local _, number = block(root, height, TILE.disc, TILE.discAlpha, Theme.radius.pill, Theme.color.text)
		return number
	elseif look == "ring" then
		local back, number = block(root, height, Color3.new(1, 1, 1), 0.04, math.floor(height * 8 / 52 + 0.5), Theme.color.text)
		gradient(back, TILE.ringFill, 90)
		local st = Make.stroke(back, Color3.new(1, 1, 1), 2)
		gradient(st, TILE.ringRim, 90)
		return number
	elseif look == "gold" then
		local _, number, coin = block(root, height, Theme.color.gold, 0, nil, Theme.color.goldInk)
		-- The coin on a dark disc: gold on gold would vanish.
		local s = coin.Size.X.Offset
		local seat = Make.frame(coin.Parent, "Seat", Theme.color.ink, 0)
		seat.LayoutOrder = 1
		seat.Size = UDim2.fromOffset(s + 4, s + 4)
		Make.corner(seat, Theme.radius.pill)
		coin.Parent = seat
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.fromScale(0.5, 0.5)
		return number
	elseif look == "cream" then
		local _, number = block(root, height, Theme.color.text, 0, nil, Theme.color.ink)
		return number
	else -- "paint"
		local r = math.floor(height * 6 / 52 + 0.5)
		local l = Make.list(root, false, -r)
		l.VerticalAlignment = Enum.VerticalAlignment.Center
		local tile = Make.frame(root, "Paint", Color3.new(1, 1, 1), 0)
		tile.LayoutOrder = 1
		tile.ZIndex = 2
		tile.Size = UDim2.fromOffset(height, height)
		Make.corner(tile, r)
		gradient(tile, TILE.paint, 40)
		Make.stroke(tile, TILE.hair, 1)
		local coin = coinIn(tile, math.floor(height * 0.72))
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.Position = UDim2.fromScale(0.5, 0.5)
		coin.ZIndex = 3
		local footH = math.floor(height * 0.84)
		local foot = Make.frame(root, "Back", TILE.foot, 0)
		foot.LayoutOrder = 2
		foot.AutomaticSize = Enum.AutomaticSize.X
		foot.Size = UDim2.fromOffset(0, footH)
		Make.corner(foot, r)
		local pad = math.floor(height * BLOCK.pad)
		Make.pad(foot, 0, pad, 0, pad + r)
		return numberIn(foot, footH, height * BLOCK.text, Theme.color.text)
	end
end

-- The look `CashLook` names now (unset or unknown: the first).
function CurrencyChip.current(): Look
	local want = Players.LocalPlayer:GetAttribute(CurrencyChip.ATTRIBUTE)
	for i = 1, #LOOKS do
		if LOOKS[i] == want then
			return LOOKS[i]
		end
	end
	return LOOKS[1]
end

-- `look` nil: "slant". `follow`: drawn in CurrencyChip.current() and drawn
-- again whenever `CashLook` changes (every screen's cash: Chrome.cash).
function CurrencyChip.new(parent: Instance?, height: number, look: Look?, follow: boolean?): Chip
	-- Named "Cash": the top row keeps clear of it (TopBar.cashLeft).
	local root = Make.frame(parent, "Cash")
	root.AutomaticSize = Enum.AutomaticSize.X
	root.Size = UDim2.fromOffset(0, height)
	Make.solid(root)
	local number = build(root, height, if follow then CurrencyChip.current() else look or "slant")

	local shown: number? = nil
	local stop: (() -> ())? = nil
	if follow then
		local conn = Players.LocalPlayer:GetAttributeChangedSignal(CurrencyChip.ATTRIBUTE):Connect(function()
			local s = stop
			if s then
				s()
				stop = nil
			end
			-- Everything the look drew; Make.solid's own stays.
			for _, c in root:GetChildren() do
				if c:IsA("GuiObject") or c:IsA("UIListLayout") then
					c:Destroy()
				end
			end
			number = build(root, height, CurrencyChip.current())
			number.Text = if shown then Make.money(shown) else ""
		end)
		root.Destroying:Connect(function()
			conn:Disconnect()
		end)
	end
	return {
		root = root,
		set = function(amount: number, instant: boolean?)
			local s = stop
			if s then
				s()
				stop = nil
			end
			local from = shown
			shown = amount
			if from == nil or instant then
				number.Text = Make.money(amount)
				return
			end
			stop = Motion.count(from, amount, function(n: number)
				number.Text = Make.money(n)
			end)
		end,
	}
end

return CurrencyChip
