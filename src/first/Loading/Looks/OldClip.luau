--!strict
-- The old clip (2027-01-02, the owner: "implement 2 and 8 in game"): a tape
-- from a 2007 camcorder, filmed by hand from a dune. It finds a tiny white
-- car across the desert and zooms in, loses it out of focus, and has it again
-- sideways and close. The camera's own zoom bar, W to T, is how far it is.
--
-- The focus is pictures, not a blur (the engine has none for the UI): each
-- shot has a small soft copy, and they fade one over the other, far, far
-- soft, near soft, near.
local GuiService = game:GetService("GuiService")

local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Loading = require(script.Parent.Parent:WaitForChild("LoadingConfig"))

local Config = Loading.oldClip
local ART = Config.size
local WHITE = Color3.new(1, 1, 1)
local RED = Color3.fromHex("#FF4630")
local OSD = Font.new(Config.font, Enum.FontWeight.Bold)

return function(back: GuiObject): Kit.Look
	local far = Kit.image(back, "Far", Config.far, 1)
	local farSoft = Kit.image(back, "FarSoft", Config.farSoft, 2)
	local nearSoft = Kit.image(back, "NearSoft", Config.nearSoft, 3)
	local near = Kit.image(back, "Near", Config.near, 4)

	local words: { TextLabel } = {}
	local function osd(name: string, text: string, anchorX: number): TextLabel
		local label = Kit.text(back, name, text, OSD, WHITE, 6)
		label.AnchorPoint = Vector2.new(anchorX, 0.5)
		label.TextStrokeColor3 = Color3.new(0, 0, 0)
		table.insert(words, label)
		return label
	end
	local rec = osd("Rec", "REC", 0)
	local count = osd("Count", "0:42:10", 1)
	local clock = osd("Clock", "PM 6:42", 0)
	local date = osd("Date", "JAN. 2 2007", 0)
	local wide = osd("W", "W", 1)
	local tele = osd("T", "T", 0)
	local title = osd("Title", "HAJWALA", 1)

	local function block(name: string, color: Color3, z: number): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.BorderSizePixel = 0
		f.BackgroundColor3 = color
		f.BackgroundTransparency = 1
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.ZIndex = z
		f.Parent = back
		return f
	end
	local dot = block("Dot", RED, 6)
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = dot
	local track = block("Track", WHITE, 6)
	local knob = block("Knob", WHITE, 7)

	-- A shot over the whole screen, `zoom` times closer, with `focus` (on the
	-- picture) as near the middle as its edges allow.
	local function place(label: ImageLabel, size: Vector2, focus: Vector2, zoom: number, shake: Vector2)
		local k = math.max(size.X / ART.X, size.Y / ART.Y) * zoom
		local w, h = ART.X * k, ART.Y * k
		local x = math.clamp(size.X / 2 - focus.X * k + shake.X, size.X - w, 0)
		local y = math.clamp(size.Y * Config.middle - focus.Y * k + shake.Y, size.Y - h, 0)
		label.Position = UDim2.fromOffset(x, y)
		label.Size = UDim2.fromOffset(w, h)
	end

	local calm = GuiService.ReducedMotionEnabled
	local came, close = 0, 0
	local alphas: { [ImageLabel]: number } = {}
	local function alpha(label: ImageLabel, a: number)
		alphas[label] = if label.IsLoaded then a else 0
		Kit.show(label, alphas[label])
	end
	return {
		finish = 1.5,
		pace = Config.pace,
		come = function()
			return far.IsLoaded
		end,
		loaded = function()
			return far.IsLoaded and farSoft.IsLoaded and nearSoft.IsLoaded and near.IsLoaded
		end,
		step = function(size, shown, now, dt, left, right)
			if far.IsLoaded then
				came = math.min(1, came + dt / 0.35)
			end
			-- A hand that steadies as it finds the car.
			local u = size.Y / 636
			local hand = if calm then 0 else Config.hand * u * (1 - 0.5 * shown)
			local shake = Vector2.new(math.sin(now * 1.9) + 0.4 * math.sin(now * 4.3), 0.8 * math.cos(now * 1.5) + 0.4 * math.sin(now * 3.7)) * hand
			local farZoom = if calm then 1.03 else math.max(1.03, Config.farZoom ^ Kit.ease(0.06, 0.7, shown))
			local nearZoom = if calm then 1.03 else 1.03 + 0.1 * Kit.ease(0.48, 1, shown)
			place(far, size, Config.farFocus, farZoom, shake)
			place(farSoft, size, Config.farFocus, farZoom, shake)
			place(nearSoft, size, Config.nearFocus, nearZoom, shake)
			place(near, size, Config.nearFocus, nearZoom, shake)
			alpha(far, came)
			alpha(farSoft, came * Kit.ease(0.24, 0.37, shown))
			alpha(nearSoft, came * Kit.ease(0.48, 0.6, shown))
			alpha(near, came * Kit.ease(0.58, 0.8, shown))
			close = alphas[near]

			-- What the camera writes on it.
			local text = math.round(math.clamp(28 * u, 14, 44))
			local x0, x1 = math.max(size.X * 0.05, left + 16), size.X - math.max(size.X * 0.05, right + 16)
			local top, foot = math.round(size.Y * 0.1), math.round(size.Y * 0.9)
			local there = Kit.ease(0, 0.25, now)
			for _, label in words do
				label.TextSize = text
				label.Size = UDim2.fromOffset(0, text)
				label.TextTransparency = 1 - there
				label.TextStrokeTransparency = 1 - 0.5 * there
			end
			dot.Size = UDim2.fromOffset(text * 0.72, text * 0.72)
			dot.Position = UDim2.fromOffset(x0 + text * 0.4, top)
			dot.BackgroundTransparency = if now % 1.2 < 0.75 then 1 - there else 1
			rec.Position = UDim2.fromOffset(x0 + text * 1.1, top)
			count.Position = UDim2.fromOffset(x1, top)
			count.Text = string.format("0:42:%02d", 10 + math.floor(now) % 50)
			clock.Position = UDim2.fromOffset(x0, foot - text * 1.25)
			date.Position = UDim2.fromOffset(x0, foot)
			local half = math.round(math.min(size.X * 0.1, 126 * u))
			wide.Position = UDim2.fromOffset(size.X / 2 - half - text * 0.5, top)
			tele.Position = UDim2.fromOffset(size.X / 2 + half + text * 0.5, top)
			track.Position = UDim2.fromOffset(size.X / 2, top)
			track.Size = UDim2.fromOffset(half * 2, math.max(2, math.round(3.5 * u)))
			track.BackgroundTransparency = 1 - there
			local thick = math.max(5, math.round(12 * u))
			knob.Size = UDim2.fromOffset(thick, text)
			knob.Position = UDim2.fromOffset(size.X / 2 + (half - thick / 2) * (2 * shown - 1), top)
			knob.BackgroundTransparency = 1 - there
			-- And its title, as they did them.
			local named = Kit.ease(0.84, 0.94, shown)
			title.TextSize = math.round(text * 2)
			title.Size = UDim2.fromOffset(0, text * 2)
			title.Position = UDim2.fromOffset(x1, foot - text * 0.4)
			title.TextTransparency = 1 - named
			title.TextStrokeTransparency = 1 - 0.5 * named
		end,
		lift = function(_, gone)
			-- The near shot covers the others, so it alone fades.
			for label, a in alphas do
				Kit.show(label, if close >= 1 and label ~= near then 0 else a * (1 - gone))
			end
			local off = math.min(1, gone * 2.4)
			for _, label in words do
				label.TextTransparency = math.max(label.TextTransparency, off)
				label.TextStrokeTransparency = math.max(label.TextStrokeTransparency, off)
			end
			for _, f in { dot, track, knob } do
				f.BackgroundTransparency = math.max(f.BackgroundTransparency, off)
			end
		end,
	}
end
