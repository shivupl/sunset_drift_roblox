--!strict
-- The desktop's key guide (desktop-ui, 2026-10-14; the owner: "put a small
-- guide on which keys are for what"): the driving keys with a word each,
-- bottom left, in the form the desk layout asks for (Desk.guide). A key
-- lights sodium while it is held, so the guide also shows what the car is
-- being told. The keys that sit on the top row's tabs (M, F, V, U) are not
-- repeated here.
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
local SODIUM = Color3.fromHex("#FFBA5C")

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
	-- Held: sodium, the lamp's lens for an edge, the ink dark.
	lit = { face = SODIUM, faceAlpha = 0, edge = Color3.fromHex("#FFD592"), edgeAlpha = 0, ink = Color3.fromHex("#2B1903"), inkAlpha = 0 } :: Tone,
	-- Held with no cap: the letter itself goes sodium.
	litBare = { face = SODIUM, faceAlpha = 1, edge = SODIUM, edgeAlpha = 1, ink = SODIUM, inkAlpha = 0 } :: Tone,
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
local EDGE_X, EDGE_Y = 24, 28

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

type Pair = { keys: { Enum.KeyCode }, caps: { string }, word: string }
local PAIRS: { Pair } = {
	{ keys = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }, caps = { "W", "A", "S", "D" }, word = "DRIVE" },
	{ keys = { Enum.KeyCode.Space }, caps = { "SPACE" }, word = "HAND" },
	{ keys = { Enum.KeyCode.Q, Enum.KeyCode.E }, caps = { "Q", "E" }, word = "NATL" },
	{ keys = { Enum.KeyCode.R }, caps = { "R" }, word = "RESET" },
	{ keys = { Enum.KeyCode.H }, caps = { "H" }, word = "HORN" },
	{ keys = { Enum.KeyCode.G }, caps = { "G" }, word = "LIGHTS" },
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
	setTone: (tone: Tone, fade: number?) -> (), -- the cap's own colours; `fade` washes them out that much more (a shaded tab)
	setLit: (on: boolean) -> (),
}

export type CapOpts = {
	h: number?, -- the guide's 22; a tab's is sized to the tab
	w: number?, -- the cap's width, if not KeyGuide.width's
	radius: number?, -- the corner, CAP_RADIUS unless said
	tone: Tone?, -- ghost unless said
	lit: Tone?, -- lit (litBare if bare) unless said
	bare: boolean?, -- no face, no edge, no padding: the letter alone
}

-- A keycap with `letter` on it, centred.
function KeyGuide.cap(parent: Instance, letter: string, opts: CapOpts?): Cap
	local o: CapOpts = opts or {}
	local size = o.h or CAP_H
	local bare = o.bare == true
	local base: Tone = o.tone or (if bare then KeyGuide.TONES.bare else KeyGuide.TONES.ghost)
	local litTone: Tone = o.lit or (if bare then KeyGuide.TONES.litBare else KeyGuide.TONES.lit)
	local baseFade = 0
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
	t.TextTruncate = Enum.TextTruncate.None
	t.TextTransparency = base.inkAlpha
	t.ZIndex = root.ZIndex + 1
	local function apply(tone: Tone, fade: number)
		local function washed(alpha: number): number
			return 1 - (1 - alpha) * (1 - fade)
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
	end
	local lit = false
	return {
		root = root,
		setTone = function(tone: Tone, fade: number?)
			base = tone
			baseFade = fade or 0
			if not lit then
				apply(base, baseFade)
			end
		end,
		setLit = function(on: boolean)
			if on == lit then
				return
			end
			lit = on
			if on then
				apply(litTone, 0)
			else
				apply(base, baseFade)
			end
		end,
	}
end

export type Guide = {
	root: Frame,
	update: (dt: number) -> (),
	destroy: () -> (),
}

type Lit = { keys: { Enum.KeyCode }, caps: { Cap } }

-- A row keycap's width: its letter measured at the size it is drawn.
-- Kit.text scales every size by TYPE_SCALE and KeyGuide.width leaves that
-- out (the tabs are sized by it), so SPACE had 2 px a side, not its pad.
local function rowWidth(letter: string, h: number, bare: boolean): number
	local w = measure(letter, math.floor(fontFor(h) * Kit.TYPE_SCALE + 0.5))
	if bare then
		return math.ceil(w)
	end
	local pad = math.floor(h * CAP_PAD / CAP_H + 0.5)
	return math.max(h, math.ceil(w + 2 * pad))
end

-- One pair's look in `holder`: its keys in a row and the word after them.
local function fill(holder: GuiObject, caps: { string }, word: string, thin: boolean): ({ Cap }, TextLabel)
	local h = if thin then ROW_THIN_H else ROW_CAP_H
	Kit.list(holder, false, if thin then ROW_THIN_KEY_GAP else ROW_KEY_GAP, Enum.VerticalAlignment.Center)
	local out: { Cap } = {}
	for i, letter in caps do
		local c = KeyGuide.cap(holder, letter, { h = h, w = rowWidth(letter, h, thin), radius = ROW_RADIUS, bare = thin })
		c.root.LayoutOrder = i
		table.insert(out, c)
	end
	local w = Kit.text(holder, "Word", word, ROW_WORD_FONT, Enum.FontWeight.SemiBold, false, WHITE)
	w.LayoutOrder = 10
	w.AutomaticSize = Enum.AutomaticSize.X
	w.Size = UDim2.fromOffset(0, h)
	w.TextTruncate = Enum.TextTruncate.None
	w.TextTransparency = if thin then THIN_WORD_ALPHA else WORD_ALPHA
	Kit.pad(w, 0, 0, 0, if thin then ROW_THIN_WORD_GAP else ROW_WORD_GAP)
	return out, w
end

-- One pair: a frame in the row.
local function pair(parent: Instance, p: Pair, order: number, thin: boolean, out: { Lit }): Frame
	local holder = Kit.frame(parent, "Pair_" .. p.word)
	holder.LayoutOrder = order
	holder.AutomaticSize = Enum.AutomaticSize.XY
	local caps = fill(holder, p.caps, p.word, thin)
	table.insert(out, { keys = p.keys, caps = caps })
	return holder
end

-- The hide pair: a button in the pairs' own look, J HIDE (J KEYS once
-- hidden), first in the row so it stays put when the rest folds away.
local function hidePair(parent: Instance, thin: boolean): (TextButton, Cap, TextLabel)
	local b = Instance.new("TextButton")
	b.Name = "HideKeys"
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.AutomaticSize = Enum.AutomaticSize.XY
	b.Size = UDim2.fromOffset(0, 0)
	b.LayoutOrder = 0
	b.Parent = parent
	local caps, word = fill(b, { HIDE_CAP }, HIDE_WORD, thin)
	return b, caps[1], word
end

-- The guide in `form` ("ghost", "thin" or "fade"), in the HUD's root (the
-- screen), bottom left.
function KeyGuide.build(parent: Instance, form: string): Guide
	local player = Players.LocalPlayer
	local lit: { Lit } = {}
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
	local root = Kit.frame(parent, "KeyGuide")
	root.AnchorPoint = Vector2.new(0, 1)
	root.AutomaticSize = Enum.AutomaticSize.XY
	root.Position = UDim2.new(0, EDGE_X, 1, -EDGE_Y)
	root.ZIndex = 3
	Kit.list(root, false, if thin then ROW_THIN_PAIR_GAP else ROW_PAIR_GAP, Enum.VerticalAlignment.Center)
	local button, hideCap, hideWord = hidePair(root, thin)
	local rows: { Frame } = {}
	for i, p in PAIRS do
		table.insert(rows, pair(root, p, i, thin, lit))
	end
	-- Every zindex above the HUD's glow and shade.
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = math.max(d.ZIndex, 3)
		end
	end

	local conns: { RBXScriptConnection } = {}

	-- Fit: shrink the whole row if it would reach past ROW_MAX_SHARE of the
	-- screen's width (never below ROW_MIN_FIT, where the letters still read).
	local scale = Instance.new("UIScale")
	scale.Parent = root
	local screen: GuiBase2d? = if parent:IsA("GuiBase2d") then parent :: GuiBase2d else nil
	local function fit()
		local s = screen
		local width = if s then s.AbsoluteSize.X else workspace.CurrentCamera.ViewportSize.X
		local natural = root.AbsoluteSize.X / math.max(scale.Scale, 0.01)
		if width <= 0 or natural <= 0 then
			return
		end
		local want = math.clamp((width * ROW_MAX_SHARE - EDGE_X) / natural, ROW_MIN_FIT, 1)
		if math.abs(want - scale.Scale) > 0.005 then
			scale.Scale = want
		end
	end
	table.insert(conns, root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	local s0 = screen
	if s0 then
		table.insert(conns, s0:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	end

	-- Hide and show.
	local hidden = false
	local over = false
	local pressing = false
	local function paint()
		local rest = if thin then KeyGuide.TONES.bare else KeyGuide.TONES.ghost
		local lift = if thin then KeyGuide.TONES.bareHover else KeyGuide.TONES.ghostHover
		hideCap.setTone(if over then lift else rest)
		hideWord.TextTransparency = if over then WORD_HOVER_ALPHA elseif thin then THIN_WORD_ALPHA else WORD_ALPHA
	end
	local function apply()
		hidden = player:GetAttribute(HIDDEN_ATTRIBUTE) == true
		hideWord.Text = if hidden then SHOW_WORD else HIDE_WORD
		for _, r in rows do
			r.Visible = not hidden
		end
		local f = fade
		if f then
			f.Visible = not hidden
		end
	end
	local function flip()
		player:SetAttribute(HIDDEN_ATTRIBUTE, not hidden)
	end
	apply()
	table.insert(conns, player:GetAttributeChangedSignal(HIDDEN_ATTRIBUTE):Connect(apply))
	table.insert(conns, button.Activated:Connect(flip))
	table.insert(conns, button.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			pressing = true
		end
	end))
	table.insert(conns, button.InputEnded:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.MouseButton1 then
			pressing = false
		end
	end))
	table.insert(conns, UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		-- Not while typing, and not while the garage is up (its GarageOpen):
		-- the row would change unseen behind it.
		if processed or io.KeyCode ~= HIDE_KEY or player:GetAttribute("GarageOpen") == true then
			return
		end
		flip()
	end))
	-- Under a mouse the pair lifts a step (Hover; a desktop only).
	Hover.watch(button, function(on: boolean)
		over = on
		if not on then
			pressing = false
		end
		paint()
	end)
	fit()

	return {
		root = root,
		update = function(_dt: number)
			-- A key lights sodium while it is held; the hide key also while
			-- the mouse holds it down.
			hideCap.setLit(pressing or UserInputService:IsKeyDown(HIDE_KEY))
			if hidden then
				return
			end
			for _, l in lit do
				for i, key in l.keys do
					local c = l.caps[if #l.caps == 1 then 1 else i]
					if c then
						c.setLit(UserInputService:IsKeyDown(key))
					end
				end
			end
		end,
		destroy = function()
			for _, c in conns do
				c:Disconnect()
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
