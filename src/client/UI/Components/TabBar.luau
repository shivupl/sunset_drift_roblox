--!strict
-- A row or a column of tabs. The picked tab is a light block with dark
-- words that slides to wherever the pick goes (docs/ui-direction.md pattern
-- E, selection by inversion); the rest are quiet words. Vertical it is the
-- garage's category rail, horizontal a screen's sub-tabs or bottom
-- navigation. A tab may carry a second word (its Arabic), shown beside the
-- picked one only. `slant` (a screen's main tabs, the store's: the owner's
-- pick of 2026-11-12, concept store_passes_A) gives every tab its own
-- slanted dark block, the picked one the light block in the same shape; a
-- negative `gap` then nests the leaning edges.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local TabBar = {}

export type Tab = { id: string, label: string, sub: string? }
export type Props = {
	vertical: boolean,
	-- Each tab's size, reference pixels (all the same, so the block slides
	-- cleanly).
	width: number,
	height: number,
	gap: number?,
	style: Theme.TextStyle?,
	rtl: boolean?,
	-- Each tab a slanted block (horizontal only).
	slant: boolean?,
	-- Those blocks with rounder corners (Make.shape).
	round: boolean?,
	-- Those blocks raised, solid over a darker lip, every tab's word light
	-- (Make.raise: the store's). Not slanted, rounded blocks the same way
	-- (Make.raiseBox: the garage's sub-tabs).
	raised: boolean?,
	-- The straight raised blocks in these colours, their words in its ink
	-- (the garage's sub-tabs, GarageColors).
	tone: Theme.Raised?,
	-- The picked one's block in these colours (straight raised only).
	pick: Theme.Raised?,
	-- Slanted tabs only, each tab's in turn (the top row's looks of
	-- 2026-11-22, TopBar.tabColors): a line of colour along each block's
	-- foot, or each block painted with its two colours (the picked tab is
	-- the light block either way).
	feet: { Color3 }?,
	washes: { { Color3 } }?,
	onPick: (id: string) -> (),
}
export type Bar = {
	root: Frame,
	set: (tabs: { Tab }) -> (),
	pick: (id: string, instant: boolean?) -> (),
}

function TabBar.new(parent: Instance?, props: Props): Bar
	local gap = props.gap or 4
	local style = props.style or Theme.type.label
	local root = Make.frame(parent, "TabBar")
	local slant = props.slant == true and not props.vertical
	-- Raised and straight (the garage's sub-tabs in its straight panel,
	-- dressed as the store, 2026-12-09): rounded blocks over their lips.
	local boxed = props.raised == true and not slant and not props.vertical
	local thumb: GuiObject
	if boxed then
		local t = Make.frame(root, "Thumb")
		t.ZIndex = 2
		local p = props.pick
		local face = Make.raiseBox(t, Theme.color.text, if p then p.lip else Theme.raised.light.lip, Theme.radius.sm)
		if p then
			face.BackgroundColor3 = Color3.new(1, 1, 1)
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(p.top, p.foot)
			g.Rotation = p.turn
			g.Parent = face
		end
		thumb = t
	elseif slant and props.raised then
		local t = Make.frame(root, "Thumb")
		t.ZIndex = 2
		Make.raise(t, props.height, Theme.color.text, Theme.raised.light.lip)
		thumb = t
	elseif slant then
		thumb = Make.slant(root, "Thumb", props.height, Theme.color.text, 0, props.round)
		-- Over the tabs' own blocks, under their words.
		thumb.ZIndex = 2
	else
		local t = Make.frame(root, "Thumb", Theme.color.text, 0)
		Make.corner(t, Theme.radius.sm)
		thumb = t
	end
	thumb.Size = UDim2.fromOffset(props.width, props.height)
	thumb.Visible = false
	if props.vertical then
		-- A sunset bar down the block's leading edge marks the rail.
		local bar = Make.frame(thumb, "Mark", Theme.color.accent, 0)
		bar.AnchorPoint = Vector2.new(if props.rtl then 1 else 0, 0)
		bar.Position = UDim2.fromScale(if props.rtl then 1 else 0, 0)
		bar.Size = UDim2.new(0, 4, 1, 0)
	end

	type Row = { id: string, button: TextButton, label: TextLabel, sub: TextLabel?, back: GuiObject?, foot: Frame?, washed: boolean }
	local rows: { Row } = {}
	local picked: string? = nil

	local function place(i: number): UDim2
		local step = (if props.vertical then props.height else props.width) + gap
		local at = (i - 1) * step
		if props.vertical then
			return UDim2.fromOffset(0, at)
		end
		-- A row runs from the right in a right-to-left language.
		local total = #rows * props.width + math.max(#rows - 1, 0) * gap
		return UDim2.fromOffset(if props.rtl then total - at - props.width else at, 0)
	end

	local function paint()
		for _, r in rows do
			local on = r.id == picked
			-- On a painted block the words are the light ones, not the dim.
			local tone = props.tone
			local picked = props.pick
			r.label.TextColor3 = if on and picked then picked.ink elseif on then Theme.color.ink elseif tone then tone.ink elseif r.washed then Theme.color.text else Theme.color.textDim
			local sub = r.sub
			if sub then
				sub.Visible = on
			end
		end
	end

	local function pick(id: string, instant: boolean?)
		picked = id
		for i, r in rows do
			if r.id == id then
				thumb.Visible = true
				if instant then
					thumb.Position = place(i)
				else
					Motion.play(thumb, Theme.motion.pick, { Position = place(i) })
				end
			end
		end
		paint()
	end

	local function set(tabs: { Tab })
		for _, r in rows do
			r.button:Destroy()
			local back = r.back
			if back then
				back:Destroy()
			end
			local foot = r.foot
			if foot then
				foot:Destroy()
			end
		end
		table.clear(rows)
		for i, t in tabs do
			local b = Instance.new("TextButton")
			b.Name = "Tab_" .. t.id
			b.Text = ""
			b.AutoButtonColor = false
			b.BackgroundTransparency = 1
			b.Size = UDim2.fromOffset(props.width, props.height)
			b.ZIndex = if slant or boxed then 3 else 2
			b.Parent = root
			local back: GuiObject? = nil
			local foot: Frame? = nil
			local wash = if slant and props.washes then props.washes[(i - 1) % #props.washes + 1] else nil
			if slant and wash then
				-- Painted: its two colours along it, no glass finish (one
				-- gradient to an image).
				local k = Make.image(root, "Back_" .. t.id, Make.art.slant, Color3.new(1, 1, 1), 0)
				k.ScaleType = Enum.ScaleType.Slice
				k.SliceCenter = Make.art.slantSlice
				k.SliceScale = props.height / Make.art.slantHeight
				k.Size = UDim2.fromOffset(props.width, props.height)
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new(wash[1], wash[2])
				g.Parent = k
				back = k
			elseif boxed then
				local k = Make.frame(root, "Back_" .. t.id)
				k.Size = UDim2.fromOffset(props.width, props.height)
				local tone = props.tone
				Make.raiseBox(k, if tone then tone.top else Theme.color.block, if tone then tone.lip else Theme.color.lip, Theme.radius.sm)
				back = k
			elseif slant and props.raised then
				local k = Make.frame(root, "Back_" .. t.id)
				k.Size = UDim2.fromOffset(props.width, props.height)
				Make.raise(k, props.height, Theme.color.block, Theme.color.lip)
				back = k
			elseif slant then
				local k = Make.slant(root, "Back_" .. t.id, props.height, Theme.color.block, Theme.alpha.block, props.round)
				k.Size = UDim2.fromOffset(props.width, props.height)
				back = k
			end
			if slant and props.feet then
				-- Over the picked tab's light block too (the thumb is 2).
				local f = Make.frame(root, "Foot_" .. t.id, props.feet[(i - 1) % #props.feet + 1], 0)
				f.Size = UDim2.fromOffset(props.width - Make.lean(props.height) - 9, 2)
				f.ZIndex = 3
				foot = f
			end
			local padX = if props.vertical then 14 elseif slant then Make.lean(props.height) + 4 else 6
			local label = Make.text(b, "Label", t.label, style, Theme.color.textDim)
			label.ZIndex = if slant or boxed then 3 else 2
			local sub: TextLabel? = nil
			if t.sub and t.sub ~= "" and props.vertical then
				-- The word, then its Arabic beside it on the picked tab.
				label.AutomaticSize = Enum.AutomaticSize.X
				label.Size = UDim2.fromScale(0, 1)
				label.TextTruncate = Enum.TextTruncate.None
				label.AnchorPoint = Vector2.new(if props.rtl then 1 else 0, 0)
				label.Position = UDim2.new(if props.rtl then 1 else 0, if props.rtl then -padX else padX, 0, 0)
				local s = Make.text(b, "Sub", t.sub, Theme.type.arabic, Theme.color.ink)
				s.ZIndex = 2
				s.TextTransparency = 0.35
				s.AutomaticSize = Enum.AutomaticSize.X
				s.Size = UDim2.fromScale(0, 1)
				s.TextTruncate = Enum.TextTruncate.None
				s.AnchorPoint = Vector2.new(if props.rtl then 0 else 1, 0)
				s.Position = UDim2.new(if props.rtl then 0 else 1, if props.rtl then padX else -padX, 0, 0)
				sub = s
			else
				label.Position = UDim2.fromOffset(padX, 0)
				label.Size = UDim2.new(1, -2 * padX, 1, 0)
				label.TextXAlignment = if props.vertical then (if props.rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left) else Enum.TextXAlignment.Center
				label.TextScaled = not props.vertical
				if not props.vertical then
					local cap = Instance.new("UITextSizeConstraint")
					cap.MaxTextSize = style.size
					cap.MinTextSize = 8
					cap.Parent = label
				end
			end
			local row: Row = { id = t.id, button = b, label = label, sub = sub, back = back, foot = foot, washed = wash ~= nil or props.raised == true }
			table.insert(rows, row)
			b.Activated:Connect(function()
				Sound.play("tab")
				props.onPick(t.id)
			end)
			Hover.watch(b, function(over: boolean)
				if row.id ~= picked and not row.washed then
					label.TextColor3 = if over then Theme.color.text else Theme.color.textDim
				end
			end)
			b.Position = place(i)
		end
		-- Laid out once every row exists (a row's place depends on the count
		-- when it runs from the right).
		for i, r in rows do
			r.button.Position = place(i)
			local back = r.back
			if back then
				back.Position = place(i)
			end
			-- The line along the block's foot, which is the slant's near end:
			-- it stops short of the lean.
			local foot = r.foot
			if foot then
				foot.Position = place(i) + UDim2.fromOffset(5, props.height - 4)
			end
		end
		local n = #rows
		local along = n * (if props.vertical then props.height else props.width) + math.max(n - 1, 0) * gap
		root.Size = if props.vertical then UDim2.fromOffset(props.width, along) else UDim2.fromOffset(along, props.height)
		thumb.Visible = false
		local p = picked
		if p then
			pick(p, true)
		end
	end

	return { root = root, set = set, pick = pick }
end

return TabBar
