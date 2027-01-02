--!strict
-- The loading screen's first look (2027-01-02), kept beside the two the owner
-- picked after it: TODAY's painting, the game's Kamri sliding on a desert
-- highway at dusk, with one slow push towards it; HAJWALA هجولة on the dark
-- road, bottom left; and how far it is as two tyre marks swinging from side
-- to side across the road, laid from the left edge as the steps come in, and
-- off the right one when everything is there.
local GuiService = game:GetService("GuiService")

local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Loading = require(script.Parent.Parent:WaitForChild("LoadingConfig"))

local Config = Loading.painting
local FAINT = Color3.fromHex("#3B2F3D")
local LAID = ColorSequence.new(Color3.fromHex("#B8431F"), Color3.fromHex("#FF8A4A"))

return function(back: GuiObject): Kit.Look
	local picture = Kit.image(back, "Picture", Config.picture, 1)
	-- The road darkens towards the bottom, under the words and the marks.
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.BorderSizePixel = 0
	shade.BackgroundColor3 = Kit.GROUND
	shade.AnchorPoint = Vector2.new(0, 1)
	shade.Position = UDim2.fromScale(0, 1)
	shade.Size = UDim2.fromScale(1, 0.45)
	shade.ZIndex = 2
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new(1, 0.1)
	fall.Parent = shade
	shade.Parent = back

	local english, arabic = Kit.title(back, 4)
	for _, label in { english, arabic } do
		label.AnchorPoint = Vector2.new(0, 1)
		label.TextYAlignment = Enum.TextYAlignment.Bottom
	end

	local function path(name: string, z: number, color: Color3): Path2D
		local p = Instance.new("Path2D")
		p.Name = name
		p.Color3 = color
		p.ZIndex = z
		p.Parent = back
		return p
	end
	-- What is laid of the way, and the rest of it, faint. They share no stretch:
	-- of two paths on one line the faint one was drawn on top, whatever their
	-- ZIndex.
	local faint = { path("Way1", 3, FAINT), path("Way2", 3, FAINT) }
	local laid = { path("Mark1", 4, Color3.new(1, 1, 1)), path("Mark2", 4, Color3.new(1, 1, 1)) }
	for _, p in laid do
		local g = Instance.new("UIGradient")
		g.Color = LAID
		g.Parent = p
	end


	-- Where a tyre's line is at `u` (0 the left edge, 1 the right), in pixels.
	-- The swings open up from nearly straight, as a run of them does.
	local marks = Config.marks
	local function at(size: Vector2, tyre: number, u: number): UDim2
		local open = 0.25 + 0.75 * math.min(1, u * 1.6)
		local turn = (u * marks.swings - (tyre - 1) * marks.lag) * 2 * math.pi
		return UDim2.fromOffset((u * 1.06 - 0.03) * size.X, (marks.y + marks.swing * open * math.sin(turn)) * size.Y)
	end
	-- One line from u = `from` to `upTo`. The points between stand where they
	-- always do, close together: the engine draws all but straight from one to the
	-- next, so points that moved as the line grew would make it crawl.
	local function curve(p: Path2D, size: Vector2, tyre: number, from: number, upTo: number)
		local points = { Path2DControlPoint.new(at(size, tyre, from)) }
		for i = math.floor(from * marks.points) + 1, math.ceil(upTo * marks.points) - 1 do
			table.insert(points, Path2DControlPoint.new(at(size, tyre, i / marks.points)))
		end
		table.insert(points, Path2DControlPoint.new(at(size, tyre, upTo)))
		p:SetControlPoints(points)
	end
	local function draw(size: Vector2, tyre: number, upTo: number)
		laid[tyre].Visible = upTo > 0.004
		if laid[tyre].Visible then
			curve(laid[tyre], size, tyre, 0, upTo)
		end
		faint[tyre].Visible = upTo < 0.996
		if faint[tyre].Visible then
			curve(faint[tyre], size, tyre, upTo, 1)
		end
	end

	local calm = GuiService.ReducedMotionEnabled
	local came, pushed = 0, 0
	local function layOut(size: Vector2, left: number)
		-- Inside the notch's strips, and off the bottom edge.
		local x0 = math.max(size.X * 0.045, left + 16)
		local text = math.round(math.clamp(size.Y * 0.145, 40, 140))
		local base = math.round(size.Y * (marks.y - marks.swing) - size.Y * 0.03)
		english.TextSize = text
		english.Size = UDim2.fromOffset(0, text)
		english.Position = UDim2.fromOffset(x0, base)
		arabic.TextSize = math.round(text * 0.74)
		arabic.Size = UDim2.fromOffset(0, text)
		arabic.Position = UDim2.fromOffset(x0 + english.TextBounds.X + text * 0.28, base)
		local thick = math.max(3, size.Y * marks.thick)
		for i = 1, 2 do
			faint[i].Thickness = thick
			laid[i].Thickness = thick
		end
		-- The painting covers the screen, the car kept where it is wanted.
		local art = Config.pictureSize
		local k = math.max(size.X / art.X, size.Y / art.Y) * (1 + pushed)
		local w, h = art.X * k, art.Y * k
		local x = math.clamp(size.X * Config.subjectAt - w * Config.subject.X, size.X - w, 0)
		local y = math.clamp((size.Y - h) * Config.subject.Y, size.Y - h, 0)
		picture.Position = UDim2.fromOffset(x, y)
		picture.Size = UDim2.fromOffset(w, h)
	end

	return {
		finish = 0.7,
		come = function()
			return picture.IsLoaded
		end,
		loaded = function()
			return picture.IsLoaded
		end,
		step = function(size, shown, now, dt, left)
			if picture.IsLoaded then
				came = math.min(1, came + dt / 0.5)
				Kit.show(picture, came)
			end
			if not calm then
				-- Quick at first and ever slower, and it never stops dead.
				pushed = Config.push * (1 - math.exp(-now / Config.pushSeconds * 1.8))
			end
			english.TextTransparency = 1 - Kit.ease(0, 0.5, now)
			arabic.TextTransparency = 1 - Kit.ease(0.12, 0.62, now)
			layOut(size, left)
			for i = 1, 2 do
				draw(size, i, shown)
			end
		end,
		lift = function(size, gone)
			Kit.show(picture, came * (1 - gone))
			shade.BackgroundTransparency = gone
			english.TextTransparency = math.min(1, gone * 2.4)
			arabic.TextTransparency = english.TextTransparency
			-- (A Path2D has no transparency: the marks run out to the right.)
			local run = math.min(1, gone / 0.7) ^ 2
			for i = 1, 2 do
				faint[i].Visible = false
				laid[i].Visible = run < 0.99
				if run < 0.99 then
					curve(laid[i], size, i, run, 1)
				end
			end
		end,
	}
end
