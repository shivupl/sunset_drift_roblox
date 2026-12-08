--!strict
-- SUNSET's driving HUD (Versions.luau):
--
--   Speed   one of SunsetSpeedos' (five half-dials: switched in Settings).
--   Score   8 clean, boxless drift score variations riffing on Chalk (#1) and
--           Gold (#6) + the 360/natl shout popups (LocalPlayer attribute
--           HudScoreStyle):
--             1. chalk     - Stark white -6° ink + thin centered white hairline
--             2. gold      - 24K bullion gold + ivory x3 near coin (zero bar)
--             3. gold_tilt - Gold + Chalk fused: -6° tilted gold + gold hairline
--             4. heat      - Color climbs with combo (white -> gold -> sunset orange)
--             5. coin_lean - Tilted white + gold x3 beside coin + subtle +$ payout
--             6. clean_ar  - Chalk -6° + single whisper Arabic word (تفحيط/هجولة/ترفيع!)
--             7. bare_big  - Larger -4° pure white + gold x3, thick outline, zero bar
--             8. split     - Calm upright white 2,480 / gold x3 + right-draining gold line
--   Cash    not here: SunsetTop, up on foot too.
--   Keys    a PC's key guide, bottom left (KeyGuide).
--   Shout   a 360, two wheels, a big chain, stamped left of the car (W.shout).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local R = require(HudLab:WaitForChild("Readouts"))
local SunsetTop = require(HudLab:WaitForChild("SunsetTop"))
local SunsetSpeedos = require(HudLab:WaitForChild("SunsetSpeedos"))
local Desk = require(HudLab:WaitForChild("Desk"))
local KeyGuide = require(HudLab:WaitForChild("KeyGuide"))
local Client = HudLab.Parent
local Make = require(Client:WaitForChild("UI"):WaitForChild("Make"))
local TopBar = require(Client:WaitForChild("TopBar"))

local SunsetHud = {}

export type ScoreStyleId = "chalk" | "gold" | "gold_tilt" | "heat" | "coin_lean" | "clean_ar" | "bare_big" | "split"
export type ScorePosId = "top" | "below" | "side"

local POS_ORDER: { ScorePosId } = { "top", "below", "side" }
local POS_LABELS: { [ScorePosId]: string } = {
	top = "TOP",
	below = "BELOW",
	side = "SIDE",
}
SunsetHud.POS_ATTRIBUTE = "HudScorePos"

local STYLE_ORDER: { ScoreStyleId } = {
	"chalk",
	"gold",
	"gold_tilt",
	"heat",
	"coin_lean",
	"clean_ar",
	"bare_big",
	"split",
}
local STYLE_LABELS: { [ScoreStyleId]: string } = {
	chalk = "1/8 CHALK",
	gold = "2/8 GOLD",
	gold_tilt = "3/8 GOLD TILT",
	heat = "4/8 HEAT",
	coin_lean = "5/8 COIN+$",
	clean_ar = "6/8 ARABIC",
	bare_big = "7/8 BARE BIG",
	split = "8/8 SPLIT",
}

SunsetHud.ATTRIBUTE = "HudScoreStyle"
SunsetHud.STYLES = STYLE_ORDER

local K = {
	hold = 1.4,
	fly = 0.56,
	gap = 8,
	reserveTop = 140,
}

-- Callout shouts (360 تخميسة!, two wheels ترفيع!, chain هجولة!).
local SHOUT_X, SHOUT_Y = 0.43, 0.44
local SHOUT_TILT = -8
local SHOUT_JITTER = 0.012
local SHOUT_JITTER_DEG = 3

local PAL = {
	white = Color3.fromHex("#FFFFFF"),
	ivory = Color3.fromHex("#FFF4E8"),
	black = Color3.fromHex("#0B0A0F"),
	muted = Color3.fromHex("#8E8A98"),
	gold = Color3.fromHex("#FFD15C"),
	goldInk = Color3.fromHex("#221506"),
	orange = Color3.fromHex("#FF7A3D"),
	slash = Color3.fromHex("#BFAF9F"),
}

local FONT_COND = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
local FONT_COND_UP = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

type Flyer = { label: TextLabel, from: Vector2, to: Vector2, lift: number, t: number }

type ScoreWidget = {
	root: Frame,
	setVisible: (on: boolean) -> (),
	update: (points: number, mult: number, chain: number, angle: number, natl: boolean, dropped: boolean, scale: number, multScale: number) -> (),
	place: () -> (),
	center: () -> Vector2,
	destroy: () -> (),
}

local player = Players.LocalPlayer

local function getCashPerPoint(): number
	local cfg = ConfigLoader.current()
	if cfg and cfg.scoring and type(cfg.scoring.cashPerPoint) == "number" then
		return cfg.scoring.cashPerPoint
	end
	return 0.1
end

local function resolveStyle(): ScoreStyleId
	local raw = player:GetAttribute(SunsetHud.ATTRIBUTE)
	if raw == "gold" then
		return "gold"
	elseif raw == "gold_tilt" then
		return "gold_tilt"
	elseif raw == "heat" then
		return "heat"
	elseif raw == "coin_lean" then
		return "coin_lean"
	elseif raw == "clean_ar" then
		return "clean_ar"
	elseif raw == "bare_big" then
		return "bare_big"
	elseif raw == "split" then
		return "split"
	end
	return "chalk"
end

local function resolvePos(): ScorePosId
	local raw = player:GetAttribute(SunsetHud.POS_ATTRIBUTE)
	if raw == "below" then
		return "below"
	elseif raw == "side" then
		return "side"
	end
	return "top"
end

local function mkText(parent: Instance, name: string, font: Font, color: Color3, size: number): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.FontFace = font
	t.Text = ""
	t.TextColor3 = color
	t.TextSize = size
	t.TextTruncate = Enum.TextTruncate.None
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Parent = parent
	return t
end

local function stroke(obj: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0.06
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = obj
	return s
end

-- Places the score widget according to HudScorePos:
--   "top"   - centered in the open top sky pocket between discs and coin pill
--   "below" - centered below the car bumper (between steer arrows & brake)
--   "side"  - tucked cleanly to the left of the BARS speedometer
local function placeTopGap(root: Frame, holder: Frame, scaleObj: UIScale, minW: number, biasRight: number?, yShift: number?)
	local posMode = resolvePos()
	if posMode == "below" then
		holder.AnchorPoint = Vector2.new(0.5, 1)
		holder.Position = UDim2.new(0.5, 0, 1, -104)
		return
	elseif posMode == "side" then
		holder.AnchorPoint = Vector2.new(1, 0.5)
		holder.Position = UDim2.new(1, -24, 0.42, 0)
		return
	end

	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	local origin = root.AbsolutePosition
	local size = root.AbsoluteSize
	local middle, rowH = SunsetTop.row()
	local y = middle - origin.Y
	local rowEnd = TopBar.rowEnd()
	local cashLeft = SunsetTop.left()
	local lo = (if rowEnd then rowEnd - origin.X else 0) + K.gap
	local hi = (if cashLeft then cashLeft - origin.X else size.X) - K.gap
	local w = math.max(holder.AbsoluteSize.X / math.max(scaleObj.Scale, 0.01), minW)
	if hi - lo >= w then
		local t = biasRight or 0.5
		local cx = math.clamp(lo + (hi - lo) * t, lo + w * 0.5, hi - w * 0.5)
		holder.Position = UDim2.fromOffset(math.floor(cx), math.floor(y + (yShift or 2)))
	else
		holder.Position = UDim2.fromOffset(math.floor(size.X * 0.5), math.floor(y + rowH + 8))
	end
end

-- Arabic single-word whisper for 6/8.
local function arabicWord(mult: number, natl: boolean, dropped: boolean): (string, Color3)
	if dropped then
		return "ضاعت", PAL.muted
	elseif natl then
		return "ترفيع!", PAL.orange
	elseif mult >= 4 then
		return "نار!", PAL.orange
	elseif mult >= 2 then
		return "هجولة", PAL.gold
	else
		return "تفحيط", PAL.gold
	end
end

------------------------------------------------------------------------
-- 1. CHALK: Original winner #1 — stark white -6° + thin centered hairline.
------------------------------------------------------------------------
local function buildChalk(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreChalk")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -6
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, 2)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 6)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(row, "Points", FONT_COND, PAL.white, math.max(26, math.floor(u * 1.02)))
	points.LayoutOrder = 1
	stroke(points, PAL.black, 3.6, 0.04)

	local mult = mkText(row, "Mult", FONT_COND, PAL.white, math.max(15, math.floor(u * 0.56)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	stroke(mult, PAL.black, 2.8, 0.06)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local lineW = math.max(76, math.floor(u * 2.6))
	local track = W.frame(holder, "Track", PAL.black, 0.55)
	track.LayoutOrder = 2
	track.Size = UDim2.fromOffset(lineW, 3)
	W.corner(track)
	local fill = W.frame(track, "Fill", PAL.white, 0)
	fill.AnchorPoint = Vector2.new(0.5, 0)
	fill.Position = UDim2.fromScale(0.5, 0)
	fill.Size = UDim2.fromScale(1, 1)
	W.corner(fill)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -2 else -6 + math.clamp(-angle * 0.04, -2, 2)
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted else PAL.white
			mult.Text = R.mult(math.max(m, 1))
			mult.TextTransparency = if dropped then 0.5 else 0.12
			fill.Size = UDim2.fromScale(if dropped then 0 else math.clamp(chain, 0, 1), 1)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 110, 0.5, 2)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 2. GOLD: Original winner #6 — pure bullion gold + ivory x3 near coin,
--    zero bar, gently breathes as grace runs down.
------------------------------------------------------------------------
local function buildGold(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreGold")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local rl = Make.list(holder, false, 6)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(holder, "Points", FONT_COND, PAL.gold, math.max(25, math.floor(u * 0.96)))
	points.LayoutOrder = 1
	local pStroke = stroke(points, PAL.goldInk, 3.4, 0.08)

	local mult = mkText(holder, "Mult", FONT_COND, PAL.ivory, math.max(15, math.floor(u * 0.56)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	local mStroke = stroke(mult, PAL.goldInk, 2.6, 0.1)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, _angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			local dim = if dropped then 0.55 else (1 - math.clamp(chain, 0.35, 1)) * 0.45
			points.Text = if p > 0 then "+" .. Motion.comma(p) else "+0"
			points.TextColor3 = if dropped then PAL.muted else PAL.gold
			points.TextTransparency = dim
			pStroke.Transparency = math.clamp(0.08 + dim * 0.7, 0, 0.9)
			mult.Text = R.mult(math.max(m, 1))
			mult.TextTransparency = dim
			mStroke.Transparency = math.clamp(0.1 + dim * 0.7, 0, 0.9)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 118, 0.72, 1)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 3. GOLD TILT: Direct fusion of #1 (Chalk) + #6 (Gold) — tilted -6°
--    warm 24K gold +2,480, stark white x3, crisp 3px gold center hairline.
------------------------------------------------------------------------
local function buildGoldTilt(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreGoldTilt")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -6
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, 2)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 6)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(row, "Points", FONT_COND, PAL.gold, math.max(26, math.floor(u * 1.02)))
	points.LayoutOrder = 1
	stroke(points, PAL.goldInk, 3.6, 0.05)

	local mult = mkText(row, "Mult", FONT_COND, PAL.white, math.max(16, math.floor(u * 0.58)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	stroke(mult, PAL.black, 2.8, 0.06)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local lineW = math.max(82, math.floor(u * 2.7))
	local track = W.frame(holder, "Track", PAL.goldInk, 0.55)
	track.LayoutOrder = 2
	track.Size = UDim2.fromOffset(lineW, 3)
	W.corner(track)
	local fill = W.frame(track, "Fill", PAL.gold, 0)
	fill.AnchorPoint = Vector2.new(0.5, 0)
	fill.Position = UDim2.fromScale(0.5, 0)
	fill.Size = UDim2.fromScale(1, 1)
	W.corner(fill)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -2 else -6 + math.clamp(-angle * 0.04, -2, 2)
			points.Text = if p > 0 then "+" .. Motion.comma(p) else "+0"
			points.TextColor3 = if dropped then PAL.muted else PAL.gold
			mult.Text = R.mult(math.max(m, 1))
			mult.TextColor3 = if dropped then PAL.muted else PAL.white
			fill.Size = UDim2.fromScale(if dropped then 0 else math.clamp(chain, 0, 1), 1)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 118, 0.58, 2)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 4. HEAT: White -> Gold -> Sunset Orange color progression with combo!
--    Tilted -5°, punchy slightly larger colored x3, matching hairline.
------------------------------------------------------------------------
local function buildHeat(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreHeat")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -5
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, 2)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 5)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(row, "Points", FONT_COND, PAL.white, math.max(26, math.floor(u * 1.04)))
	points.LayoutOrder = 1
	stroke(points, PAL.black, 3.6, 0.04)

	local mult = mkText(row, "Mult", FONT_COND, PAL.orange, math.max(19, math.floor(u * 0.72)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 2, 0)
	stroke(mult, PAL.black, 3.2, 0.04)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local lineW = math.max(80, math.floor(u * 2.6))
	local track = W.frame(holder, "Track", PAL.black, 0.55)
	track.LayoutOrder = 2
	track.Size = UDim2.fromOffset(lineW, 3)
	W.corner(track)
	local fill = W.frame(track, "Fill", PAL.orange, 0)
	fill.AnchorPoint = Vector2.new(0.5, 0)
	fill.Position = UDim2.fromScale(0.5, 0)
	fill.Size = UDim2.fromScale(1, 1)
	W.corner(fill)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -2 else -5 + math.clamp(-angle * 0.045, -2.5, 2.5)
			local hotCol = if dropped
				then PAL.muted
				elseif natl or m >= 3 then PAL.orange
				elseif m >= 2 then PAL.gold
				else PAL.white
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted elseif m >= 4 then PAL.gold else PAL.white
			mult.Text = R.mult(math.max(m, 1))
			mult.TextColor3 = hotCol
			fill.BackgroundColor3 = hotCol
			fill.Size = UDim2.fromScale(if dropped then 0 else math.clamp(chain, 0, 1), 1)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 114, 0.5, 2)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 5. COIN+$: Tilted white + gold x3 leaning right beside the coin pill,
--    with a quiet gold +$248 payout whisper underneath (no bar!).
------------------------------------------------------------------------
local function buildCoinLean(root: Frame, u: number, cashRate: number): ScoreWidget
	local holder = W.frame(root, "ScoreCoinLean")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -5
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, -2)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Right

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 5)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(row, "Points", FONT_COND, PAL.white, math.max(25, math.floor(u * 0.96)))
	points.LayoutOrder = 1
	local pStroke = stroke(points, PAL.black, 3.4, 0.05)

	local mult = mkText(row, "Mult", FONT_COND, PAL.gold, math.max(15, math.floor(u * 0.56)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	local mStroke = stroke(mult, PAL.goldInk, 2.6, 0.06)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local cash = mkText(holder, "Cash", FONT_COND, PAL.gold, math.max(12, math.floor(u * 0.42)))
	cash.LayoutOrder = 2
	local cStroke = stroke(cash, PAL.goldInk, 2.2, 0.08)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -2 else -5 + math.clamp(-angle * 0.035, -2, 2)
			local dim = if dropped then 0.55 else (1 - math.clamp(chain, 0.35, 1)) * 0.42
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted else PAL.white
			points.TextTransparency = dim
			pStroke.Transparency = math.clamp(0.05 + dim * 0.7, 0, 0.9)
			mult.Text = R.mult(math.max(m, 1))
			mult.TextTransparency = dim
			mStroke.Transparency = math.clamp(0.06 + dim * 0.7, 0, 0.9)
			local est = math.floor(p * cashRate)
			cash.Visible = not dropped and est > 0
			if est > 0 then
				cash.Text = "+$" .. Motion.comma(est)
				cash.TextTransparency = dim
				cStroke.Transparency = math.clamp(0.08 + dim * 0.7, 0, 0.9)
			end
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 118, 0.76, 6)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 6. ARABIC: Chalk #1 + ONE single whisper Arabic word above (تفحيط /
--    هجولة / نار! / ترفيع!) — zero English clutter, pure 360-shout soul.
------------------------------------------------------------------------
local function buildCleanArabic(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreArabic")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -6
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, -2)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local ar = mkText(holder, "Ar", FONT_COND, PAL.gold, math.max(12, math.floor(u * 0.42)))
	ar.LayoutOrder = 1
	stroke(ar, PAL.black, 2.6, 0.06)

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 2
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 6)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(row, "Points", FONT_COND, PAL.white, math.max(25, math.floor(u * 0.98)))
	points.LayoutOrder = 1
	stroke(points, PAL.black, 3.6, 0.04)

	local mult = mkText(row, "Mult", FONT_COND, PAL.gold, math.max(15, math.floor(u * 0.56)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	stroke(mult, PAL.black, 2.8, 0.05)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local lineW = math.max(76, math.floor(u * 2.5))
	local track = W.frame(holder, "Track", PAL.black, 0.55)
	track.LayoutOrder = 3
	track.Size = UDim2.fromOffset(lineW, 2)
	W.corner(track)
	local fill = W.frame(track, "Fill", PAL.gold, 0)
	fill.AnchorPoint = Vector2.new(0.5, 0)
	fill.Position = UDim2.fromScale(0.5, 0)
	fill.Size = UDim2.fromScale(1, 1)
	W.corner(fill)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -2 else -6 + math.clamp(-angle * 0.04, -2, 2)
			local w, colr = arabicWord(m, natl, dropped)
			ar.Text = w
			ar.TextColor3 = colr
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted else PAL.white
			mult.Text = R.mult(math.max(m, 1))
			mult.TextColor3 = colr
			fill.BackgroundColor3 = colr
			fill.Size = UDim2.fromScale(if dropped then 0 else math.clamp(chain, 0, 1), 1)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 114, 0.5, 5)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 7. BARE BIG: Slightly bolder zero-bar pure type (-4° tilt, thick 4px
--    shout-popup outline, stark white 2,480 + warm gold x3).
------------------------------------------------------------------------
local function buildBareBig(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreBareBig")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.Rotation = -4
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local rl = Make.list(holder, false, 6)
	rl.VerticalAlignment = Enum.VerticalAlignment.Bottom

	local points = mkText(holder, "Points", FONT_COND, PAL.white, math.max(30, math.floor(u * 1.18)))
	points.LayoutOrder = 1
	local pStroke = stroke(points, PAL.black, 4.0, 0.04)

	local mult = mkText(holder, "Mult", FONT_COND, PAL.gold, math.max(18, math.floor(u * 0.68)))
	mult.LayoutOrder = 2
	Make.pad(mult, 0, 0, 3, 0)
	local mStroke = stroke(mult, PAL.black, 3.2, 0.05)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			holder.Rotation = if dropped then -1 else -4 + math.clamp(-angle * 0.035, -2, 2)
			local dim = if dropped then 0.55 else (1 - math.clamp(chain, 0.35, 1)) * 0.42
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted else PAL.white
			points.TextTransparency = dim
			pStroke.Transparency = math.clamp(0.04 + dim * 0.7, 0, 0.9)
			mult.Text = R.mult(math.max(m, 1))
			mult.TextColor3 = if dropped then PAL.muted else PAL.gold
			mult.TextTransparency = dim
			mStroke.Transparency = math.clamp(0.05 + dim * 0.7, 0, 0.9)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 134, 0.54, 2)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------
-- 8. SPLIT: Calm upright stark white 2,480 / bullion gold x3 with a
--    razor-thin gold hairline draining cleanly toward the coin pill.
------------------------------------------------------------------------
local function buildSplit(root: Frame, u: number): ScoreWidget
	local holder = W.frame(root, "ScoreSplit")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.AutomaticSize = Enum.AutomaticSize.XY
	holder.Visible = false
	holder.ZIndex = 4
	local mainScale = Instance.new("UIScale")
	mainScale.Parent = holder

	local col = Make.list(holder, true, 3)
	col.HorizontalAlignment = Enum.HorizontalAlignment.Right

	local row = W.frame(holder, "Row")
	row.LayoutOrder = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	local rl = Make.list(row, false, 5)
	rl.VerticalAlignment = Enum.VerticalAlignment.Center

	local points = mkText(row, "Points", FONT_COND_UP, PAL.white, math.max(24, math.floor(u * 0.92)))
	points.LayoutOrder = 1
	stroke(points, PAL.black, 3.0, 0.08)

	local slash = mkText(row, "Slash", FONT_COND, PAL.slash, math.max(17, math.floor(u * 0.64)))
	slash.LayoutOrder = 2
	slash.Text = "/"
	stroke(slash, PAL.black, 2.2, 0.14)

	local mult = mkText(row, "Mult", FONT_COND_UP, PAL.gold, math.max(17, math.floor(u * 0.66)))
	mult.LayoutOrder = 3
	stroke(mult, PAL.goldInk, 2.6, 0.08)
	local multScale = Instance.new("UIScale")
	multScale.Parent = mult

	local lineW = math.max(82, math.floor(u * 2.7))
	local track = W.frame(holder, "Track", PAL.black, 0.5)
	track.LayoutOrder = 2
	track.Size = UDim2.fromOffset(lineW, 2)
	local fill = W.frame(track, "Fill", PAL.gold, 0)
	fill.AnchorPoint = Vector2.new(1, 0)
	fill.Position = UDim2.fromScale(1, 0)
	fill.Size = UDim2.fromScale(1, 1)

	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = function(p: number, m: number, chain: number, _angle: number, _natl: boolean, dropped: boolean, sc: number, msc: number)
			mainScale.Scale = sc
			multScale.Scale = msc
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then PAL.muted else PAL.white
			mult.Text = R.mult(math.max(m, 1))
			mult.TextColor3 = if dropped then PAL.muted else PAL.gold
			fill.Size = UDim2.fromScale(if dropped then 0 else math.clamp(chain, 0, 1), 1)
		end,
		place = function()
			placeTopGap(root, holder, mainScale, 118, 0.68, 2)
		end,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

------------------------------------------------------------------------

function SunsetHud.build(gui: ScreenGui, touch: boolean): any
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local root = W.frame(gui, "SunsetHud")
	root.Size = UDim2.fromScale(1, 1)

	local updateSpeed = SunsetSpeedos.build(root, touch)
	local guide: KeyGuide.Guide? = if touch then nil else KeyGuide.build(root, Desk.current().guide)
	local cashRate = getCashPerPoint()

	------------------------------------------------------------------
	-- Score widget (swappable live via HudScoreStyle attribute).
	------------------------------------------------------------------
	local _, h0 = SunsetTop.row()
	local u = math.clamp(math.floor(h0 + 0.5), 26, 44)
	local activeStyle: ScoreStyleId = resolveStyle()
	local activePos: ScorePosId = resolvePos()
	local scoreWidget: ScoreWidget

	local function syncReserve()
		TopBar.setReserve(if activePos == "top" then K.reserveTop + 2 * K.gap else 0)
	end

	local function makeWidget(id: ScoreStyleId): ScoreWidget
		syncReserve()
		if id == "gold" then
			return buildGold(root, u)
		elseif id == "gold_tilt" then
			return buildGoldTilt(root, u)
		elseif id == "heat" then
			return buildHeat(root, u)
		elseif id == "coin_lean" then
			return buildCoinLean(root, u, cashRate)
		elseif id == "clean_ar" then
			return buildCleanArabic(root, u)
		elseif id == "bare_big" then
			return buildBareBig(root, u)
		elseif id == "split" then
			return buildSplit(root, u)
		else
			return buildChalk(root, u)
		end
	end

	scoreWidget = makeWidget(activeStyle)

	-- The drift score's test switch, under the cash, where nothing is pressed
	-- while driving: ‹ 1/8 CHALK › | TOP/BELOW/SIDE | DEMO. It goes once the
	-- owner has picked. (The dial's went 2026-12-08: RING, SOFT.)
	local SWITCH = { top = 64, right = 8, width = 258, height = 30 }
	local previewUntil = 0
	local demoPinned = player:GetAttribute("HudScoreDemo") == true
	local switchBar: Frame? = nil
	local styleLabel: TextButton? = nil
	local posBtn: TextButton? = nil
	local demoBtn: TextButton? = nil

	local function updateSwitchChip()
		local show = player:GetAttribute("HudScoreHideSwitch") ~= true
		local bar = switchBar
		local lbl = styleLabel
		if bar and lbl then
			bar.Visible = show
			lbl.Text = STYLE_LABELS[activeStyle] or activeStyle
		end
		local pb = posBtn
		if pb then
			pb.Text = POS_LABELS[activePos] or "TOP"
			pb.BackgroundColor3 = if activePos == "below" then Theme.color.accent else Theme.color.panelHi
			pb.BackgroundTransparency = if activePos == "below" then 0.1 else 0.35
			pb.TextColor3 = if activePos == "below" then Theme.color.ink else Theme.color.text
		end
		local db = demoBtn
		if db then
			db.BackgroundColor3 = if demoPinned then Theme.color.gold else Theme.color.panelHi
			db.BackgroundTransparency = if demoPinned then 0 else 0.35
			db.TextColor3 = if demoPinned then Theme.color.ink else Theme.color.textDim
		end
	end

	local function stepStyle(delta: number)
		local idx = 1
		for i, id in STYLE_ORDER do
			if id == activeStyle then
				idx = i
				break
			end
		end
		local nextIdx = ((idx - 1 + delta) % #STYLE_ORDER) + 1
		previewUntil = os.clock() + 6.0
		player:SetAttribute(SunsetHud.ATTRIBUTE, STYLE_ORDER[nextIdx])
	end

	local function cyclePos()
		local idx = 1
		for i, id in POS_ORDER do
			if id == activePos then
				idx = i
				break
			end
		end
		local nextIdx = (idx % #POS_ORDER) + 1
		previewUntil = os.clock() + 6.0
		player:SetAttribute(SunsetHud.POS_ATTRIBUTE, POS_ORDER[nextIdx])
	end

	local conns: { RBXScriptConnection } = {}
	do
		local function mkNavBtn(parent: Frame, name: string, txt: string, w: number, order: number, isMain: boolean): TextButton
			local b = Instance.new("TextButton")
			b.Name = name
			b.LayoutOrder = order
			b.AutoButtonColor = true
			b.Size = UDim2.new(0, w, 1, 0)
			b.BackgroundColor3 = if isMain then Theme.color.panel else Theme.color.panelHi
			b.BackgroundTransparency = if isMain then 1 else 0.35
			b.BorderSizePixel = 0
			b.FontFace = Theme.type.label.font
			b.TextSize = if isMain then 11 else 16
			b.TextColor3 = if isMain then Theme.color.gold else Theme.color.text
			b.Text = txt
			b.ZIndex = 21
			if not isMain then
				W.corner(b, UDim.new(0, 5))
			end
			b.Parent = parent
			return b
		end

		local bar = W.frame(root, "ScoreStyleBar", Theme.color.ground, 0.14)
		bar.AnchorPoint = Vector2.new(1, 0)
		bar.Position = UDim2.new(1, -SWITCH.right, 0, SWITCH.top)
		bar.Size = UDim2.fromOffset(SWITCH.width, SWITCH.height)
		bar.ZIndex = 20
		W.corner(bar, UDim.new(0, 7))
		stroke(bar, Theme.color.gold, 1.3, 0.35)
		local bl = Make.list(bar, false, 3)
		bl.VerticalAlignment = Enum.VerticalAlignment.Center
		bl.HorizontalAlignment = Enum.HorizontalAlignment.Center
		Make.pad(bar, 3, 4, 3, 4)

		local prevBtn = mkNavBtn(bar, "Prev", "‹", 24, 1, false)
		local mainBtn = mkNavBtn(bar, "Label", STYLE_LABELS[activeStyle], 88, 2, true)
		local nextBtn = mkNavBtn(bar, "Next", "›", 24, 3, false)
		local pb = mkNavBtn(bar, "Pos", POS_LABELS[activePos], 46, 4, false)
		pb.TextSize = 10
		local db = mkNavBtn(bar, "Demo", "DEMO", 42, 5, false)
		db.TextSize = 10

		switchBar = bar
		styleLabel = mainBtn
		posBtn = pb
		demoBtn = db
		updateSwitchChip()

		table.insert(conns, prevBtn.Activated:Connect(function()
			stepStyle(-1)
		end))
		table.insert(conns, mainBtn.Activated:Connect(function()
			stepStyle(1)
		end))
		table.insert(conns, nextBtn.Activated:Connect(function()
			stepStyle(1)
		end))
		table.insert(conns, pb.Activated:Connect(cyclePos))
		table.insert(conns, db.Activated:Connect(function()
			demoPinned = not demoPinned
			player:SetAttribute("HudScoreDemo", demoPinned)
			if not demoPinned then
				previewUntil = 0
			end
			updateSwitchChip()
		end))
		table.insert(conns, player:GetAttributeChangedSignal("HudScoreHideSwitch"):Connect(updateSwitchChip))
		table.insert(
			conns,
			UserInputService.InputBegan:Connect(function(io: InputObject, gp: boolean)
				if not gp and io.KeyCode == Enum.KeyCode.J then
					stepStyle(1)
				end
			end)
		)
	end

	local blockPop = Motion.spring(1, 6, 0.55)

	table.insert(
		conns,
		player:GetAttributeChangedSignal(SunsetHud.ATTRIBUTE):Connect(function()
			local nextId: ScoreStyleId = resolveStyle()
			if nextId == activeStyle then
				return
			end
			activeStyle = nextId :: ScoreStyleId
			scoreWidget.destroy()
			scoreWidget = makeWidget(activeStyle)
			scoreWidget.place()
			blockPop.x, blockPop.v = 0.86, 0
			updateSwitchChip()
		end)
	)
	table.insert(
		conns,
		player:GetAttributeChangedSignal(SunsetHud.POS_ATTRIBUTE):Connect(function()
			local nextPos: ScorePosId = resolvePos()
			if nextPos == activePos then
				return
			end
			activePos = nextPos :: ScorePosId
			syncReserve()
			scoreWidget.place()
			blockPop.x, blockPop.v = 0.88, 0
			updateSwitchChip()
		end)
	)

	------------------------------------------------------------------
	-- The callouts (360 تخميسة!, two wheels ترفيع!, big chain هجولة!).
	------------------------------------------------------------------
	local shout = W.shout(root, "Shout", {
		font = Theme.type.hero.font,
		color = Theme.color.text,
		stroke = Theme.color.ground,
		strokeThickness = 4,
		subFont = Theme.type.label.font,
		subColor = Theme.color.gold,
		tilt = SHOUT_TILT,
	})
	W.box(shout.root, 0.56, 0.2)
	W.at(shout.root, SHOUT_X, SHOUT_Y)
	local function stamp(word: string, sub: string)
		shout.root.Rotation = SHOUT_TILT + (math.random() - 0.5) * 2 * SHOUT_JITTER_DEG
		shout.root.Position = UDim2.fromScale(SHOUT_X + (math.random() - 0.5) * 2 * SHOUT_JITTER, SHOUT_Y + (math.random() - 0.5) * 2 * SHOUT_JITTER)
		shout.fire(word, sub)
	end

	------------------------------------------------------------------

	local roller = Motion.roller()
	local chipPop = Motion.spring(1, 5.5, 0.42)
	local held, heldUntil = 0, 0
	local dropped = false
	local wasShowing = false
	local flyers: { Flyer } = {}

	-- A banked slide's cash, flying from the score straight into the coin.
	local function fly(amount: number)
		local to = SunsetTop.coin()
		if not to then
			return
		end
		local origin = root.AbsolutePosition
		local label = mkText(root, "Fly", FONT_COND, Theme.color.gold, math.max(16, math.floor(u * 0.56)))
		label.Text = "+$" .. Motion.comma(amount)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Rotation = -4
		label.ZIndex = 6
		stroke(label, Theme.color.ground, 2.8, 0.08)
		table.insert(flyers, {
			label = label,
			from = scoreWidget.center(),
			to = to - origin,
			lift = root.AbsoluteSize.Y * 0.045,
			t = 0,
		})
	end

	local function update(v: any, dt: number)
		local now = os.clock()
		local speedView = v
		if player:GetAttribute("HudOdoRev") == true and (v.speed or 0) < 3 then
			speedView = SunsetSpeedos.demo(dt)
		end
		local kg = guide
		if kg then
			kg.update(dt)
		end

		local preview = demoPinned or (now < previewUntil) or (RunService:IsStudio() and player:GetAttribute("HudScorePreview") == true)
		local live = v.sliding or preview
		updateSpeed(speedView, dt, live) -- DEMO's drift too, to see AUTO while parked
		local rawPoints = if preview and not v.sliding then 2480 else v.points
		local rawMult = if preview and not v.sliding then 3 else v.mult
		local rawChain = if preview and not v.sliding then 0.72 else v.chain
		local rawAngle = if preview and not v.sliding then 24 else (v.angle or 0)
		local rawNatl = if preview and not v.sliding then false else (v.natl == true)

		if live then
			held, heldUntil = rawPoints, if preview and not v.sliding then (if demoPinned then now + 0.5 else previewUntil) else now + K.hold
			dropped = false
		end
		local showing = live or now < heldUntil
		if showing and not wasShowing then
			blockPop.x, blockPop.v = 0.84, 0
			scoreWidget.place()
		end
		wasShowing = showing
		scoreWidget.setVisible(showing)

		local sc = Motion.step(blockPop, 1, dt)
		local msc = Motion.step(chipPop, 1, dt)
		if showing then
			local p = if preview and not v.sliding then rawPoints else Motion.roll(roller, if live then rawPoints else held, dt, 9)
			scoreWidget.update(p, rawMult, if live then rawChain else 0, rawAngle, rawNatl, dropped, sc, msc)
			scoreWidget.place()
		end

		for i = #flyers, 1, -1 do
			local fl = flyers[i]
			fl.t += dt
			local k = math.clamp(fl.t / K.fly, 0, 1)
			local e = k * k * (3 - 2 * k)
			local pos = fl.from:Lerp(fl.to, e) - Vector2.new(0, math.sin(math.pi * k) * fl.lift)
			fl.label.Position = UDim2.fromOffset(pos.X, pos.Y)
			fl.label.TextTransparency = if k > 0.78 then (k - 0.78) / 0.22 else 0
			if k >= 1 then
				fl.label:Destroy()
				table.remove(flyers, i)
			end
		end
		shout.update(dt)
	end

	local function event(kind: string, a: number, b: number)
		local now = os.clock()
		if kind == "spin" then
			stamp("تخميسة!", `{if b > 1 then b * 360 else 360}  +{Motion.comma(a)}`)
			Motion.kick(blockPop, 3.2)
		elseif kind == "natl" then
			stamp("ترفيع!", string.format("%.1fs", a))
		elseif kind == "chain" then
			stamp("هجولة!", R.mult(a) .. " CHAIN")
		elseif kind == "mult" then
			Motion.kick(chipPop, 6.5)
			Motion.kick(blockPop, 1.8)
		elseif kind == "banked" then
			held, heldUntil = a, now + K.hold
			dropped = false
			Motion.kick(blockPop, 3)
			if b > 0 then
				fly(b)
			end
		elseif kind == "dropped" then
			dropped = true
			heldUntil = now + 0.7
		end
	end

	return {
		update = update,
		event = event,
		destroy = function()
			for _, c in conns do
				c:Disconnect()
			end
			table.clear(conns)
			scoreWidget.destroy()
			TopBar.setReserve(0)
			root:Destroy()
		end,
	}
end

return SunsetHud
