--!strict
-- The reveal: a card of the thing that has just become yours, by tier
-- (ref/garage-store-presentation.md §9; GarageConfig.reveal). The garage's
-- purchases, the store's and the daily case all call it, each only after
-- the server has said "done": this module celebrates, it decides nothing.
--
-- How it plays: the screen dims (rare and up), a glow in the tier's colour
-- builds where the card will be while a sealed card shakes (the charge,
-- longer by tier: the wait is the point), then the card opens out with the
-- item on it, a light crosses it, sparks fly and the name pops. It is the
-- welcome's language (the owner, 2026-11-11: "i really like the small
-- effect/animations you have after you select the car"): the thing won
-- stands alone, a glow opens, a light sweeps, the words pop.
--
-- A tap anywhere jumps to the open card; a tap on the open card sends it
-- away; left alone it goes after its hold. A tier seen before plays
-- shorter. Under Reduce Motion the card fades in, with no shake, sparks or
-- sweep. A tier is told by its mark as well as its colour (ref §9: "never
-- by colour alone"): a dot, a ring, a diamond, a star, a sun.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local Cases = require(Shared:WaitForChild("Cases"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Client = script.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))

local Reveal = {}

export type Info = {
	tier: string, -- a CaseConfig tier id
	name: string,
	-- Paints the thing on the card's tile (a square, opaque; the way a
	-- shop item paints its swatch: ItemArt.draw).
	draw: (tile: Frame) -> (),
	-- The tile is a ball (a colour: paint, rims, lamps), not a rounded
	-- square.
	round: boolean?,
	-- A line under the name in the tier's colour instead of the tier's
	-- name: "DUPLICATE  +40 SCRAP".
	line: string?,
	-- The card has opened (the caller's own flourish: the car's backfire).
	onOpen: (() -> ())?,
	-- It has gone.
	onDone: (() -> ())?,
}

local GUI_NAME = "HajwalaReveal"
-- Over the menu (20), the garage's fade (50) and the welcome.
local DISPLAY_ORDER = 70

-- The kinds drawn as a ball, as on their shop cards (Menu/Today's ROUND).
local ROUND: { [string]: boolean } = { paint = true, tint = true, rims = true, head = true, tail = true }

local TIER_RANK: { [string]: number } = {}
for i, id in CaseConfig.tiers do
	TIER_RANK[id] = i
end

-- Tiers shown already this session: they play shorter.
local seen: { [string]: boolean } = {}
-- The one showing: a new reveal sends it away first.
local dismissLive: (() -> ())? = nil

local function calm(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

-- The tier of an item id: the case's, or for one the case does not hold,
-- rare when marked rare, epic when sold for Robux, otherwise common.
function Reveal.tierOf(id: string): string
	local tier = Cases.tierOf(id)
	if tier then
		return tier
	end
	local item = CosmeticsConfig.find(id)
	if item and (item.robux or 0) > 0 then
		return "epic"
	elseif item and item.rare then
		return "rare"
	end
	return "common"
end

-- The highest tier among `ids` (a set's), at least `floor`.
function Reveal.top(ids: { string }, floor: string): string
	local best = floor
	for _, id in ids do
		local t = Reveal.tierOf(id)
		if (TIER_RANK[t] or 1) > (TIER_RANK[best] or 1) then
			best = t
		end
	end
	return best
end

function Reveal.color(tier: string): Color3
	return CaseConfig.tierColors[tier] or CaseConfig.tierColors.common
end

-- A tier's mark, `size` pixels, centred in `parent`: a dot (common), a
-- ring (uncommon), a diamond (rare), a star (epic), a sun (legendary).
function Reveal.mark(parent: GuiObject, tier: string, size: number): Frame
	local c = Reveal.color(tier)
	local holder = Kit.frame(parent, "Mark")
	holder.Size = UDim2.fromOffset(size, size)
	local function square(name: string, scale: number, turn: number): Frame
		local f = Kit.frame(holder, name, c, 0)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromOffset(math.floor(size * scale + 0.5), math.floor(size * scale + 0.5))
		f.Rotation = turn
		return f
	end
	local rank = TIER_RANK[tier] or 1
	if rank <= 1 then
		Kit.corner(square("Dot", 0.56, 0), 999)
	elseif rank == 2 then
		local ring = square("Ring", 0.66, 0)
		ring.BackgroundTransparency = 1
		Kit.corner(ring, 999)
		Kit.stroke(ring, c, math.max(2, math.floor(size * 0.14)), 0)
	elseif rank == 3 then
		Kit.corner(square("Diamond", 0.6, 45), 2)
	else
		-- Two squares, one on its corner: eight points.
		square("StarA", 0.58, 0)
		square("StarB", 0.58, 45)
		if rank >= 5 then
			-- The sun: a ring round the star.
			local ring = square("Halo", 0.98, 0)
			ring.BackgroundTransparency = 1
			Kit.corner(ring, 999)
			Kit.stroke(ring, c, math.max(1, math.floor(size * 0.08)), 0.15)
		end
	end
	return holder
end

local function tween(o: Instance, seconds: number, style: Enum.EasingStyle, dir: Enum.EasingDirection, goal: { [string]: any }): Tween
	local t = TweenService:Create(o, TweenInfo.new(seconds, style, dir), goal)
	t:Play()
	return t
end

function Reveal.show(info: Info)
	local old = dismissLive
	if old then
		old()
	end
	local player = Players.LocalPlayer
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		local done = info.onDone
		if done then
			done()
		end
		return
	end
	local cfg = GarageConfig.reveal
	local tier = if TIER_RANK[info.tier] then info.tier else "common"
	local rank = TIER_RANK[tier]
	local color = Reveal.color(tier)
	local still = calm()
	local short = if seen[tier] then cfg.repeatShorten else 1
	seen[tier] = true
	local charge = (cfg.charge[tier] or 0) * short
	local hold = (cfg.hold[tier] or 1) * short
	local dims = rank >= (TIER_RANK[cfg.dimFrom] or 3)

	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = DISPLAY_ORDER
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- A tier that dims takes the whole screen's taps (jump, then away). A
	-- lesser one is short and stands aside: taps go through to what is
	-- under it, so buying and browsing never wait on it (ref §6: "Nothing
	-- blocks input").
	local hit: GuiObject
	local button: TextButton? = nil
	if dims then
		local b = Instance.new("TextButton")
		b.Text = ""
		b.AutoButtonColor = false
		hit = b
		button = b
	else
		local f = Instance.new("Frame")
		f.Active = false
		hit = f
	end
	hit.Name = "Hit"
	hit.BorderSizePixel = 0
	hit.BackgroundColor3 = Color3.new(0, 0, 0)
	hit.BackgroundTransparency = 1
	hit.Size = UDim2.fromScale(1, 1)
	hit.Parent = gui

	local cam = workspace.CurrentCamera
	local vp = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	local h = math.clamp(math.floor(vp.Y * 0.46), 150, 360)
	local w = math.floor(h * 0.78)

	local glow = Kit.image(hit, "Glow", Art.spot, color, 1)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.5)
	glow.Size = UDim2.fromOffset(h * 0.6, h * 0.6)

	local card = Kit.frame(hit, "Card", Color3.new(1, 1, 1), 0)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(w, h)
	card.ClipsDescendants = true
	Kit.corner(card, math.floor(h * 0.07))
	local wash = Instance.new("UIGradient")
	wash.Rotation = 62
	wash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(Kit.C.tileBottom, 0.35)),
		ColorSequenceKeypoint.new(0.62, Kit.C.tileBottom:Lerp(color, 0.1)),
		ColorSequenceKeypoint.new(1, Kit.C.tileBottom),
	})
	wash.Parent = card
	local edge = Kit.stroke(card, color, 2, 0.1)
	local scale = Instance.new("UIScale")
	scale.Parent = card

	-- Sealed: only the tier's mark, big, until it opens.
	local seal = Reveal.mark(card, tier, math.floor(h * 0.3))
	seal.AnchorPoint = Vector2.new(0.5, 0.5)
	seal.Position = UDim2.fromScale(0.5, 0.5)

	-- Open: the thing, its name, its tier.
	local open = Kit.frame(card, "Open")
	open.Size = UDim2.fromScale(1, 1)
	open.Visible = false
	local tileSize = math.floor(h * 0.44)
	local tile = Kit.frame(open, "Tile", Color3.new(1, 1, 1), 0)
	tile.AnchorPoint = Vector2.new(0.5, 0)
	tile.Position = UDim2.new(0.5, 0, 0, math.floor(h * 0.1))
	tile.Size = UDim2.fromOffset(tileSize, tileSize)
	tile.ClipsDescendants = true
	local tileCorner = Instance.new("UICorner")
	tileCorner.CornerRadius = if info.round then UDim.new(0.5, 0) else UDim.new(0, math.floor(tileSize * 0.14))
	tileCorner.Parent = tile
	Kit.stroke(tile, Color3.new(1, 1, 1), 1.5, 0.7)
	local okDraw, err = pcall(function(): any
		info.draw(tile)
		return nil
	end)
	if not okDraw then
		warn(`[Reveal] drawing {info.name}: {err}`)
	end
	if info.round then
		-- What the item drew inside takes the ball's corners.
		for _, c in tile:GetChildren() do
			if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
				local r = Instance.new("UICorner")
				r.CornerRadius = UDim.new(0.5, 0)
				r.Parent = c
			end
		end
	end
	local nameSize = math.max(13, math.floor(h * 0.085))
	local name = Kit.text(open, "Name", info.name, nameSize, Enum.FontWeight.Heavy, true)
	name.AnchorPoint = Vector2.new(0.5, 0)
	name.Position = UDim2.new(0.5, 0, 0, math.floor(h * 0.62))
	name.Size = UDim2.new(1, -16, 0, math.floor(nameSize * 1.25))
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextScaled = true
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MaxTextSize = nameSize
	nameCap.MinTextSize = 9
	nameCap.Parent = name
	local nameScale = Instance.new("UIScale")
	nameScale.Parent = name
	local row = Kit.frame(open, "Tier")
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, math.floor(h * 0.76))
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, math.floor(h * 0.1))
	Kit.list(row, false, math.floor(h * 0.025), Enum.VerticalAlignment.Center)
	local markSize = math.floor(h * 0.075)
	Reveal.mark(row, tier, markSize).LayoutOrder = 1
	local wordSize = math.max(11, math.floor(h * 0.058))
	local word = Kit.text(row, "Word", info.line or (CaseConfig.tierNames[tier] or string.upper(tier)), wordSize, Enum.FontWeight.ExtraBold, true, color)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, math.floor(wordSize * 1.3))

	gui.Parent = playerGui

	local gone = false
	local opened = false
	local trembling: RBXScriptConnection? = nil

	local function dismiss()
		if gone then
			return
		end
		gone = true
		if dismissLive == dismiss then
			dismissLive = nil
		end
		local tr = trembling
		if tr then
			tr:Disconnect()
			trembling = nil
		end
		local out = cfg.outSeconds
		tween(hit, out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundTransparency = 1 })
		tween(glow, out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { ImageTransparency = 1 })
		tween(scale, out, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.86 })
		local group = Instance.new("CanvasGroup")
		group.BackgroundTransparency = 1
		group.Size = UDim2.fromScale(1, 1)
		group.Parent = hit
		card.Parent = group
		tween(group, out, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { GroupTransparency = 1 })
		task.delay(out + 0.03, function()
			gui:Destroy()
			local done = info.onDone
			if done then
				done()
			end
		end)
	end
	dismissLive = dismiss

	local function openCard()
		if opened or gone then
			return
		end
		opened = true
		local tr = trembling
		if tr then
			tr:Disconnect()
			trembling = nil
		end
		card.Position = UDim2.fromScale(0.5, 0.5)
		seal.Visible = false
		open.Visible = true
		edge.Transparency = 0.1
		if still then
			scale.Scale = 1
		else
			scale.Scale = 0.72
			tween(scale, cfg.popSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
			nameScale.Scale = 0.6
			task.delay(cfg.popSeconds * 0.45, function()
				if not gone then
					tween(nameScale, cfg.popSeconds, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
				end
			end)
		end
		-- The glow opens out behind it and stays, fainter.
		glow.ImageTransparency = 0.2
		tween(glow, 0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
			Size = UDim2.fromOffset(h * (1.5 + 0.25 * rank), h * (1.5 + 0.25 * rank)),
			ImageTransparency = 0.72 - 0.05 * rank,
		})
		if not still then
			-- A light across the card, once.
			local sweep = Kit.frame(card, "Sweep", Color3.new(1, 1, 1), 0)
			sweep.Size = UDim2.fromScale(1, 1)
			sweep.ZIndex = 5
			local g = Instance.new("UIGradient")
			g.Rotation = 20
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.78),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			g.Offset = Vector2.new(-1, 0)
			g.Parent = sweep
			tween(g, 0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, { Offset = Vector2.new(1, 0) }).Completed:Once(function()
				sweep:Destroy()
			end)
			-- Sparks out from the card, in the tier's mark colour.
			local rng = Random.new()
			for _ = 1, cfg.sparks[tier] or 0 do
				local s = math.floor(h * rng:NextNumber(0.018, 0.04))
				local dot = Kit.frame(hit, "Spark", color:Lerp(Color3.new(1, 1, 1), 0.4), 0)
				dot.AnchorPoint = Vector2.new(0.5, 0.5)
				dot.Size = UDim2.fromOffset(s, s)
				dot.Rotation = 45
				dot.Position = UDim2.fromScale(0.5, 0.5)
				local angle = rng:NextNumber(0, 2 * math.pi)
				local far = h * rng:NextNumber(0.55, 1.05)
				tween(dot, rng:NextNumber(0.45, 0.8), Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
					Position = UDim2.new(0.5, math.cos(angle) * far, 0.5, math.sin(angle) * far * 0.8),
					BackgroundTransparency = 1,
					Rotation = 45 + rng:NextNumber(-90, 90),
				}).Completed:Once(function()
					dot:Destroy()
				end)
			end
		end
		local cb = info.onOpen
		if cb then
			task.spawn(cb)
		end
		task.delay(hold + cfg.popSeconds, function()
			dismiss()
		end)
	end

	if button then
		button.Activated:Connect(function()
			if not opened then
				openCard()
			else
				dismiss()
			end
		end)
	end

	-- The charge: the dim, the glow building, the sealed card shaking.
	if dims then
		tween(hit, math.max(charge, 0.15), Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundTransparency = 1 - cfg.dim })
	end
	if charge <= 0 then
		openCard()
		return
	end
	scale.Scale = 0.8
	edge.Transparency = 0.5
	glow.ImageTransparency = 0.75
	tween(glow, charge, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Size = UDim2.fromOffset(h * 1.1, h * 1.1), ImageTransparency = 0.35 })
	tween(scale, charge, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.9 })
	local px = if still then 0 else (cfg.tremblePx[tier] or 0)
	if px > 0 then
		local t0 = os.clock()
		local rng = Random.new()
		trembling = RunService.RenderStepped:Connect(function()
			-- Harder as the charge runs out.
			local a = math.clamp((os.clock() - t0) / charge, 0, 1)
			local r = px * (0.3 + 0.7 * a)
			card.Position = UDim2.new(0.5, rng:NextNumber(-r, r), 0.5, rng:NextNumber(-r, r))
		end)
	end
	task.delay(charge, openCard)
end

-- For an item id: its tier, name and picture (`draw` paints the item on a
-- tile; the caller has the car's colours).
function Reveal.item(id: string, draw: (tile: Frame) -> (), more: { line: string?, onOpen: (() -> ())?, onDone: (() -> ())? }?)
	local item = CosmeticsConfig.find(id)
	Reveal.show({
		tier = Reveal.tierOf(id),
		name = if item then item.name else id,
		draw = draw,
		round = item ~= nil and ROUND[item.category :: string] == true,
		line = if more then more.line else nil,
		onOpen = if more then more.onOpen else nil,
		onDone = if more then more.onDone else nil,
	})
end

return Reveal
