--!strict
-- The desktop's key guide (desktop-ui, 2026-10-14; the owner: "put a small
-- guide on which keys are for what"): the driving keys with a word each,
-- bottom left, in the form the desk layout asks for (Desk.guide). It is a
-- still legend: a held key does not light (ui-final, 2026-12-16; the owner:
-- "remove the tactile response from the keys guide"). The keys that sit on
-- the top row's tabs (M, F, V, U) are not repeated here.
--
-- The owner, of the first cut (a line of dark keycaps on a blot): "the
-- controls on the bottom should be faint and lighter opacity and more
-- simple". So the guide is faint: no blot, white a quarter to a half
-- there, in one of three forms (the canvas "Hajwala desktop HUD", the
-- A1–A3 boards):
--
--   ghost   outlined keycaps, nothing behind them (DASH)
--   thin    the letters alone, no keycaps (DASH THIN)
--   fade    the outlined keycaps on a fade up from the screen's bottom
--           edge, under the dial too (DASH FADE)
--
-- Pixel sizes, a desktop's: the keycap 22 tall, its letter 11, the word
-- 12; 4 between keycaps, 6 before the word, 24 between pairs. The keycap
-- is also the top row's (TopBar draws a tab's key with KeyGuide.cap, in
-- the `tab` tones), so one keycap means one thing everywhere. The letter
-- is centred in a cap sized to it (the owner, of the tabs' keys: "off
-- center and too dark"; the letter was drawn in a box of its own width
-- set at the cap's left, so F sat 3 px left of centre).
--
-- The guide's row is drawn at ROW_SCALE of those sizes (ui-final,
-- 2026-12-16; the owner: "make the controls on the bottom slightly smaller
-- and add a hide button+hotkey"): the keycap 19, its letter 10, the word
-- 10; 3 between keycaps, 5 before the word, 20 between pairs. The tabs'
-- keycaps keep theirs (TopBar passes its own `h`). The row starts with a
-- pair of its own, J HIDE: a click on it or J folds the row to J KEYS in
-- the same spot, and back. The choice is the LocalPlayer's PcKeysHidden,
-- so it outlives a HUD rebuild.
--
-- The row is laid out in whole pixels (ui-final, 2026-12-16; the owner:
-- "center the letters in the keys better ... make sure everything is
-- dynamically aligned well so that if u reshape the pc window size it
-- doesnt break"). It used to shrink on a narrow window through a UIScale
-- (0.8 at 800 px), which put every cap's edges on fractions of a pixel:
-- Roblox rounded each edge on its own, so caps meant to be alike came out
-- 15, 16 and 17 px wide and their letters up to a pixel off centre. Now a
-- narrow window picks a smaller factor and every size, gap and text size is
-- rounded to a whole pixel from it, each letter measured at the size it is
-- drawn, on its own label (which fills its cap, centred both ways, and
-- leaves an even number of pixels around its line: see evenFit), and
-- measured again whenever its font changes the measure (a font that loads
-- late).
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Hover = require(Client:WaitForChild("Hover"))

local KeyGuide = {}

-- The keycap: never narrower than it is tall.
local CAP_H = 22
local CAP_PAD = 5
local CAP_FONT = 11
local CAP_RADIUS = 4
-- THIN's letters, a size up: a bare cap this tall carries a 12 px letter.
local THIN_H = 24

local WHITE = Color3.new(1, 1, 1)

-- A keycap's colours: the face (its fill), the edge (a 1 px stroke) and
-- the ink (the letter), each with how see-through it is.
export type Tone = { face: Color3, faceAlpha: number, edge: Color3, edgeAlpha: number, ink: Color3, inkAlpha: number }

KeyGuide.TONES = {
	-- A tab's key: a light face on the dark glass, the letter white.
	tab = { face = WHITE, faceAlpha = 0.84, edge = WHITE, edgeAlpha = 0.66, ink = WHITE, inkAlpha = 0 } :: Tone,
	-- GARAGE's key while its word is green: the key in the green too.
	tabGreen = { face = Kit.C.green, faceAlpha = 0.86, edge = Kit.C.green, edgeAlpha = 0.45, ink = Kit.C.green, inkAlpha = 0 } :: Tone,
	-- A tab's key on the lit (solid green) tab: the dark ink its word takes.
	tabOn = { face = Kit.C.inUseInk, faceAlpha = 0.84, edge = Kit.C.inUseInk, edgeAlpha = 0.6, ink = Kit.C.inUseInk, inkAlpha = 0 } :: Tone,
	-- The guide's: an outline, a whisper of a face, the letter three
	-- quarters there.
	ghost = { face = WHITE, faceAlpha = 0.94, edge = WHITE, edgeAlpha = 0.66, ink = WHITE, inkAlpha = 0.28 } :: Tone,
	-- No cap at all, the letter alone.
	bare = { face = WHITE, faceAlpha = 1, edge = WHITE, edgeAlpha = 1, ink = WHITE, inkAlpha = 0.28 } :: Tone,
	-- The guide's HIDE/KEYS key under the mouse: a step up from ghost, as
	-- every pressable lifts on a PC (Hover): the face and edge brighter,
	-- the letter nearly whole.
	ghostHover = { face = WHITE, faceAlpha = 0.88, edge = WHITE, edgeAlpha = 0.45, ink = WHITE, inkAlpha = 0.1 } :: Tone,
	-- The same with no cap: the letter alone, nearly whole.
	bareHover = { face = WHITE, faceAlpha = 1, edge = WHITE, edgeAlpha = 1, ink = WHITE, inkAlpha = 0.1 } :: Tone,
}

-- The word after the keys: white, half there.
local WORD_FONT = 12
local WORD_ALPHA = 0.5
local THIN_WORD_ALPHA = 0.55
local KEY_GAP = 4
local THIN_KEY_GAP = 3
local WORD_GAP = 6
local THIN_WORD_GAP = 8
local PAIR_GAP = 24
local THIN_PAIR_GAP = 28
-- In from the screen's bottom left corner.
local EDGE_X, EDGE_Y = 16, 16 -- the tiles' faces' left (TopBar) and the dial's foot (PcDials EDGE): one margin round the HUD (24 and 28 until 2026-12-17)

-- The guide's row at 85% of the sizes above, every part in proportion (the
-- owner, 2026-12-16: "slightly smaller"). Smaller still reads as hard to
-- spot behind a moving car; larger and the change is not seen.
local ROW_SCALE = 0.85
local function row(px: number): number
	return math.max(1, math.floor(px * ROW_SCALE + 0.5))
end
local ROW_CAP_H = row(CAP_H) -- 19
local ROW_THIN_H = row(THIN_H) -- 20
local ROW_RADIUS = row(CAP_RADIUS) -- 3
local ROW_WORD_FONT = row(WORD_FONT) -- 10
local ROW_KEY_GAP = row(KEY_GAP) -- 3
local ROW_THIN_KEY_GAP = row(THIN_KEY_GAP) -- 3
local ROW_WORD_GAP = row(WORD_GAP) -- 5
local ROW_THIN_WORD_GAP = row(THIN_WORD_GAP) -- 7
local ROW_PAIR_GAP = row(PAIR_GAP) -- 20
local ROW_THIN_PAIR_GAP = row(THIN_PAIR_GAP) -- 24
-- The row never reaches past this share of the screen's width: the
-- speedometer's round dial holds the bottom right, so on a narrow window
-- the row shrinks to fit rather than run into the right third. A 1024 px
-- window fits the whole row at full size (about 580 px).
local ROW_MAX_SHARE = 0.6
-- The least that fit may shrink it: below this the letters stop reading.
local ROW_MIN_FIT = 0.7
-- How finely fit steps down when whole-pixel rounding leaves the row a
-- pixel or two past its share.
local FIT_STEP = 0.01
-- No row text smaller than this, however narrow the window.
local ROW_MIN_TEXT = 8
-- Every letter and word is centred by Roblox in a label exactly as tall as
-- its cap, and the room left over (the cap's height less the text's line,
-- which is its TextSize in this face) is kept an even number of pixels, so
-- the line lands on a whole pixel and nothing is rounded on any screen.
-- (2026-12-16, the owner: "the key guide at the bottom as u can see is
-- still misaligned, figure out core of issue". The row was tuned on a 2x
-- Retina render: each label reached 1 px below its cap to cancel a 0.33 to
-- 0.5 px rise measured there, which put the line on a half pixel. A 1x
-- screen rounds that half pixel, and the owner's capture showed every
-- letter and word 1.6 px low in a 19 px cap. Cap-height letters in this
-- face sit about 0.4 px above true centre at 11 px, which reads as
-- centred; a whole-pixel push would put them as far low.)
local function evenFit(text: number, h: number): number
	if (h - text) % 2 == 0 then
		return text
	end
	return if text - 1 >= ROW_MIN_TEXT then text - 1 else text + 1
end

-- The hide pair: J (no other script binds it; K is the desk layout's, I
-- and O zoom Roblox's camera), the word for what a press does.
local HIDE_KEY = Enum.KeyCode.J
local HIDE_CAP = "J"
local HIDE_WORD = "HIDE"
local SHOW_WORD = "KEYS"
-- The LocalPlayer attribute holding the choice.
local HIDDEN_ATTRIBUTE = "PcKeysHidden"
-- The word under the mouse: as near whole as the hovered letter.
local WORD_HOVER_ALPHA = 0.2

-- FADE: black fading up from the screen's bottom edge, 130 tall, 0.58
-- there at the edge.
local FADE_H = 130
local FADE_ALPHA = 0.42

type Pair = { caps: { string }, word: string }
local PAIRS: { Pair } = {
	{ caps = { "W", "A", "S", "D" }, word = "DRIVE" },
	{ caps = { "SPACE" }, word = "HAND" },
	{ caps = { "Q", "E" }, word = "NATL" },
	{ caps = { "R" }, word = "RESET" },
	{ caps = { "H" }, word = "HORN" },
	{ caps = { "G" }, word = "LIGHTS" },
	{ caps = { "TAB" }, word = "PLAYERS" }, -- PlayerBoard
}

local function fontFor(size: number): number
	return math.max(8, math.floor(size * CAP_FONT / CAP_H + 0.5))
end

-- Measures a letter as the caps draw it: a hidden label in the PlayerGui
-- (TextBounds needs the label in a screen).
local scratch: TextLabel? = nil
local function scratchLabel(): TextLabel
	local t = scratch
	if t then
		return t
	end
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaKeyScratch"
	g.ResetOnSpawn = false
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local l = Kit.text(g, "Scratch", "", CAP_FONT, Enum.FontWeight.ExtraBold, false)
	l.AutomaticSize = Enum.AutomaticSize.XY
	l.Visible = false
	scratch = l
	return l
end
local function measure(letter: string, font: number): number
	local t = scratchLabel()
	t.TextSize = font
	t.Text = letter
	local w = t.TextBounds.X
	return if w > 0 then w else #letter * font * 0.75
end

-- What a keycap measures: its letter and padding, never narrower than it
-- is tall; a bare one the letter alone.
function KeyGuide.width(letter: string, h: number?, bare: boolean?): number
	local size = h or CAP_H
	local w = measure(letter, fontFor(size))
	if bare then
		return math.ceil(w)
	end
	local pad = math.floor(size * CAP_PAD / CAP_H + 0.5)
	return math.max(size, math.ceil(w + 2 * pad))
end

export type Cap = {
	root: Frame,
	letter: TextLabel, -- fills the cap, the letter centred both ways
	setTone: (tone: Tone, fade: number?) -> (), -- the cap's own colours; `fade` washes them out that much more (a shaded tab)
}

export type CapOpts = {
	h: number?, -- the guide's 22; a tab's is sized to the tab
	w: number?, -- the cap's width, if not KeyGuide.width's
	radius: number?, -- the corner, CAP_RADIUS unless said
	tone: Tone?, -- ghost unless said
	bare: boolean?, -- no face, no edge, no padding: the letter alone
}

-- A keycap with `letter` on it, centred.
function KeyGuide.cap(parent: Instance, letter: string, opts: CapOpts?): Cap
	local o: CapOpts = opts or {}
	local size = o.h or CAP_H
	local bare = o.bare == true
	local base: Tone = o.tone or (if bare then KeyGuide.TONES.bare else KeyGuide.TONES.ghost)
	local root = Kit.frame(parent, "Key_" .. letter, base.face, base.faceAlpha)
	root.Size = UDim2.fromOffset(o.w or KeyGuide.width(letter, size, bare), size)
	local edge: UIStroke? = nil
	if not bare then
		Kit.corner(root, o.radius or CAP_RADIUS)
		edge = Kit.stroke(root, base.edge, 1, base.edgeAlpha)
	end
	local t = Kit.text(root, "Letter", letter, fontFor(size), Enum.FontWeight.ExtraBold, false, base.ink)
	t.Size = UDim2.fromScale(1, 1)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.TextTruncate = Enum.TextTruncate.None
	t.TextTransparency = base.inkAlpha
	t.ZIndex = root.ZIndex + 1
	return {
		root = root,
		letter = t,
		setTone = function(tone: Tone, fade: number?)
			local f = fade or 0
			local function washed(alpha: number): number
				return 1 - (1 - alpha) * (1 - f)
			end
			root.BackgroundColor3 = tone.face
			root.BackgroundTransparency = washed(tone.faceAlpha)
			local e = edge
			if e then
				e.Color = tone.edge
				e.Transparency = washed(tone.edgeAlpha)
			end
			t.TextColor3 = tone.ink
			t.TextTransparency = washed(tone.inkAlpha)
		end,
	}
end

export type Guide = {
	root: Frame,
	-- Called by the HUDs every frame; the still legend has nothing to do
	-- in it (a held key no longer lights).
	update: (dt: number) -> (),
	destroy: () -> (),
}

-- A row keycap and its corner (none when bare).
type RowKey = { cap: Cap, corner: UICorner? }
-- One pair of the row: its keys, then its word, in a frame sized by layout.
type RowPair = { holder: GuiObject, list: UIListLayout, keys: { RowKey }, word: TextLabel }

-- One pair's look in `holder`: its keys in a row and the word after them.
-- Sizes are placeholders until layout sets them.
local function fill(holder: GuiObject, caps: { string }, word: string, thin: boolean): RowPair
	local h = if thin then ROW_THIN_H else ROW_CAP_H
	-- Top-aligned: the caps and the word share a top edge and a height, so
	-- the word's line is level with the letters'.
	local list = Kit.list(holder, false, if thin then ROW_THIN_KEY_GAP else ROW_KEY_GAP, Enum.VerticalAlignment.Top)
	local keys: { RowKey } = {}
	for i, letter in caps do
		local c = KeyGuide.cap(holder, letter, { h = h, w = h, radius = ROW_RADIUS, bare = thin })
		c.root.LayoutOrder = i
		table.insert(keys, { cap = c, corner = c.root:FindFirstChildOfClass("UICorner") })
	end
	-- The word sits at its label's right edge; the label's width carries the
	-- gap before it.
	local w = Kit.text(holder, "Word", word, ROW_WORD_FONT, Enum.FontWeight.SemiBold, false, WHITE)
	w.LayoutOrder = 10
	w.TextXAlignment = Enum.TextXAlignment.Right
	w.TextTruncate = Enum.TextTruncate.None
	w.TextTransparency = if thin then THIN_WORD_ALPHA else WORD_ALPHA
	return { holder = holder, list = list, keys = keys, word = w }
end

-- One pair: a frame in the row.
local function pair(parent: Instance, p: Pair, order: number, thin: boolean): RowPair
	local holder = Kit.frame(parent, "Pair_" .. p.word)
	holder.LayoutOrder = order
	return fill(holder, p.caps, p.word, thin)
end

-- The hide pair: a button in the pairs' own look, J HIDE (J KEYS once
-- hidden), first in the row so it stays put when the rest folds away.
local function hidePair(parent: Instance, thin: boolean): (TextButton, RowPair)
	local b = Instance.new("TextButton")
	b.Name = "HideKeys"
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.LayoutOrder = 0
	b.Parent = parent
	return b, fill(b, { HIDE_CAP }, HIDE_WORD, thin)
end

-- A row size at fit `k`, in whole pixels.
local function px(n: number, k: number): number
	return math.max(1, math.floor(n * k + 0.5))
end

-- The guide in `form` ("ghost", "thin" or "fade"), in the HUD's root (the
-- screen), bottom left.
function KeyGuide.build(parent: Instance, form: string): Guide
	local player = Players.LocalPlayer
	local thin = form == "thin"
	local fade: Frame? = nil
	if form == "fade" then
		local f = Kit.frame(parent, "KeyFade", Color3.new(0, 0, 0), 0)
		f.AnchorPoint = Vector2.new(0, 1)
		f.Position = UDim2.fromScale(0, 1)
		f.Size = UDim2.new(1, 0, 0, FADE_H)
		f.ZIndex = 0 -- under the dial and everything else in the HUD
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, FADE_ALPHA) })
		g.Parent = f
		fade = f
	end
	-- Anchored by its bottom left corner, EDGE_X/EDGE_Y in from the screen's.
	local root = Kit.frame(parent, "KeyGuide")
	root.AnchorPoint = Vector2.new(0, 1)
	root.Position = UDim2.new(0, EDGE_X, 1, -EDGE_Y)
	root.ZIndex = 3
	local rootList = Kit.list(root, false, if thin then ROW_THIN_PAIR_GAP else ROW_PAIR_GAP, Enum.VerticalAlignment.Center)
	local button, hide = hidePair(root, thin)
	local rows: { RowPair } = {}
	for i, p in PAIRS do
		table.insert(rows, pair(root, p, i, thin))
	end
	local all: { RowPair } = { hide }
	for _, r in rows do
		table.insert(all, r)
	end
	-- Every zindex above the HUD's glow and shade.
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = math.max(d.ZIndex, 3)
		end
	end

	local conns: { RBXScriptConnection } = {}
	local alive = true
	local hidden = false

	-- What each label measured at its final size in the last layout: a
	-- later change (its font loading) lays the row out again.
	local measured: { [TextLabel]: number } = {}

	-- Sizes every part of the row at fit `k`, all in whole pixels, and
	-- returns the whole row's width (hidden pairs too, so folding the row
	-- never changes its fit).
	local function size(k: number): number
		local h = px(if thin then ROW_THIN_H else ROW_CAP_H, k)
		-- The letter in proportion to its cap, as fontFor, in the kit's type
		-- scale (Kit.text's TYPE_SCALE: the condensed face reads small).
		local letter = evenFit(math.max(ROW_MIN_TEXT, math.floor(h * CAP_FONT / CAP_H * Kit.TYPE_SCALE + 0.5)), h)
		local pad = if thin then 0 else math.floor(h * CAP_PAD / CAP_H + 0.5)
		local word = evenFit(math.max(ROW_MIN_TEXT, px(ROW_WORD_FONT * Kit.TYPE_SCALE, k)), h)
		local keyGap = px(if thin then ROW_THIN_KEY_GAP else ROW_KEY_GAP, k)
		local wordGap = px(if thin then ROW_THIN_WORD_GAP else ROW_WORD_GAP, k)
		local pairGap = px(if thin then ROW_THIN_PAIR_GAP else ROW_PAIR_GAP, k)
		local radius = px(ROW_RADIUS, k)
		rootList.Padding = UDim.new(0, pairGap)
		local total, shown = 0, 0
		for i, r in all do
			r.list.Padding = UDim.new(0, keyGap)
			local w = 0
			for _, key in r.keys do
				local t = key.cap.letter
				t.TextSize = letter
				-- The cap measured on its own label at the size it is drawn:
				-- a word (SPACE) gets its padding whole on both sides.
				local tw = math.ceil(t.TextBounds.X)
				measured[t] = t.TextBounds.X
				local cw = if thin then tw else math.max(h, tw + 2 * pad)
				key.cap.root.Size = UDim2.fromOffset(cw, h)
				local c = key.corner
				if c then
					c.CornerRadius = UDim.new(0, radius)
				end
				w += cw + keyGap
			end
			r.word.TextSize = word
			measured[r.word] = r.word.TextBounds.X
			local ww = wordGap + math.ceil(r.word.TextBounds.X)
			r.word.Size = UDim2.fromOffset(ww, h)
			w += ww
			r.holder.Size = UDim2.fromOffset(w, h)
			total += w + (if i > 1 then pairGap else 0)
			if i == 1 or not hidden then
				shown += w + (if i > 1 then pairGap else 0)
			end
		end
		root.Size = UDim2.fromOffset(shown, h)
		return total
	end

	-- The screen's width: the HUD's root fills it; the camera's viewport if
	-- the guide is given anything else.
	local screen: GuiBase2d? = if parent:IsA("GuiBase2d") then parent :: GuiBase2d else nil
	local function screenWidth(): number
		local s = screen
		if s and s.AbsoluteSize.X > 0 then
			return s.AbsoluteSize.X
		end
		local cam = workspace.CurrentCamera
		return if cam then cam.ViewportSize.X else 0
	end

	-- Fit: the largest k (never past 1, never under ROW_MIN_FIT) whose row,
	-- rounded to whole pixels, stays inside ROW_MAX_SHARE of the screen.
	local function layout()
		if not alive then
			return
		end
		local avail = screenWidth() * ROW_MAX_SHARE - EDGE_X
		local total = size(1)
		if avail <= 0 or total <= avail then
			return
		end
		local k = math.max(ROW_MIN_FIT, avail / total)
		total = size(k)
		while total > avail and k > ROW_MIN_FIT do
			k = math.max(ROW_MIN_FIT, k - FIT_STEP)
			total = size(k)
		end
	end
	local queued = false
	local function relayout()
		if queued then
			return
		end
		queued = true
		task.defer(function()
			queued = false
			layout()
		end)
	end

	-- The window resized: the HUD's root (the screen) and the camera's
	-- viewport, whichever says first; one layout for both.
	local s0 = screen
	if s0 then
		table.insert(conns, s0:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout))
	end
	local camConn: RBXScriptConnection? = nil
	local function watchCamera()
		local old = camConn
		if old then
			old:Disconnect()
		end
		local cam = workspace.CurrentCamera
		camConn = if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(relayout) else nil
		relayout()
	end
	watchCamera()
	table.insert(conns, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera))
	-- A label whose measure moved since the last layout (its font loaded).
	for _, r in all do
		local labels: { TextLabel } = { r.word }
		for _, key in r.keys do
			table.insert(labels, key.cap.letter)
		end
		for _, t in labels do
			table.insert(conns, t:GetPropertyChangedSignal("TextBounds"):Connect(function()
				if measured[t] ~= t.TextBounds.X then
					relayout()
				end
			end))
		end
	end

	-- Hide and show. Under a mouse the pair lifts a step (Hover; a desktop
	-- only); a press does not light it.
	local hideCap = hide.keys[1].cap
	local hideWord = hide.word
	local function paint(over: boolean)
		local rest = if thin then KeyGuide.TONES.bare else KeyGuide.TONES.ghost
		local lift = if thin then KeyGuide.TONES.bareHover else KeyGuide.TONES.ghostHover
		hideCap.setTone(if over then lift else rest)
		hideWord.TextTransparency = if over then WORD_HOVER_ALPHA elseif thin then THIN_WORD_ALPHA else WORD_ALPHA
	end
	local function apply()
		hidden = player:GetAttribute(HIDDEN_ATTRIBUTE) == true
		hideWord.Text = if hidden then SHOW_WORD else HIDE_WORD
		for _, r in rows do
			r.holder.Visible = not hidden
		end
		local f = fade
		if f then
			f.Visible = not hidden
		end
		layout()
	end
	local function flip()
		player:SetAttribute(HIDDEN_ATTRIBUTE, not hidden)
	end
	table.insert(conns, player:GetAttributeChangedSignal(HIDDEN_ATTRIBUTE):Connect(apply))
	table.insert(conns, button.Activated:Connect(flip))
	table.insert(conns, UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		-- Not while typing, and not while the garage is up (its GarageOpen):
		-- the row would change unseen behind it.
		if processed or io.KeyCode ~= HIDE_KEY or player:GetAttribute("GarageOpen") == true then
			return
		end
		flip()
	end))
	Hover.watch(button, paint)
	apply()

	return {
		root = root,
		update = function(_dt: number) end,
		destroy = function()
			alive = false
			for _, c in conns do
				c:Disconnect()
			end
			local cc = camConn
			if cc then
				cc:Disconnect()
			end
			root:Destroy()
			local f = fade
			if f then
				f:Destroy()
			end
		end,
	}
end

return KeyGuide
