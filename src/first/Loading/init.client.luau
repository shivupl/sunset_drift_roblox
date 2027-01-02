--!strict
-- The loading screen: the first thing a player sees, on a phone too.
--
-- There was none of ours until 2027-01-02. Roblox's own went as soon as the
-- place was here, and the old cover (client LoadCover) only stood while the
-- server was still building, so a player was dropped straight into a desert
-- that was still arriving. This one stands in ReplicatedFirst, which reaches
-- a player before anything else does, and needs nothing but itself to draw.
--
--   the painting  the whole screen, notch and all: the game's Kamri sliding
--                 on a desert highway at dusk, with one slow push towards
--                 it. Until it has come, the same dusk as plain colour.
--   the title     HAJWALA هجولة on the dark road, bottom left.
--   the marks     how far it is, and no bar: two tyre marks swinging from
--                 side to side across the road, laid from the left edge as
--                 the steps come in (Gate), and off the right one when
--                 everything is there.
--
-- Nothing sparkles, flashes or explains itself in small grey words (the
-- owner's rules). LoadingConfig has the numbers.
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Config = require(script:WaitForChild("LoadingConfig"))
local Gate = require(script:WaitForChild("Gate"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- The dusk of the painting, for the moment before it is here; the UI's cream,
-- sand gold and sodium orange (Shared.UI.Theme, which may not be here yet).
local DUSK = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#2A1B4A")),
	ColorSequenceKeypoint.new(0.38, Color3.fromHex("#8A3F63")),
	ColorSequenceKeypoint.new(0.54, Color3.fromHex("#D9774A")),
	ColorSequenceKeypoint.new(0.6, Color3.fromHex("#3A2730")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#140F18")),
})
local GROUND = Color3.fromHex("#140F18")
local CREAM = Color3.fromHex("#FFF4E8")
local GOLD = Color3.fromHex("#E8B86D")
local FAINT = Color3.fromHex("#3B2F3D")
local LAID = ColorSequence.new(Color3.fromHex("#B8431F"), Color3.fromHex("#FF8A4A"))
local FONT = "rbxasset://fonts/families/RobotoCondensed.json"

local gui = Instance.new("ScreenGui")
gui.Name = "HajwalaLoading"
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ClipToDeviceSafeArea = false
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- An empty one in the safe area, to read where a notch ends.
local safe = Instance.new("ScreenGui")
safe.Name = "HajwalaLoadingSafe"
safe.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
safe.ResetOnSpawn = false
safe.Parent = playerGui

-- A button, so no tap reaches what is being built underneath.
local back = Instance.new("TextButton")
back.Name = "Back"
back.AutoButtonColor = false
back.Text = ""
back.BorderSizePixel = 0
back.BackgroundColor3 = Color3.new(1, 1, 1)
back.ClipsDescendants = true
back.Size = UDim2.fromScale(1, 1)
local dusk = Instance.new("UIGradient")
dusk.Rotation = 90
dusk.Color = DUSK
dusk.Parent = back
back.Parent = gui

local picture = Instance.new("ImageLabel")
picture.Name = "Picture"
picture.BackgroundTransparency = 1
picture.Image = Config.picture
picture.ImageTransparency = 0.999 -- (at 1 the engine never fetches it)
picture.ScaleType = Enum.ScaleType.Stretch
picture.Parent = back

-- The road darkens towards the bottom, under the words and the marks.
local shade = Instance.new("Frame")
shade.Name = "Shade"
shade.BorderSizePixel = 0
shade.BackgroundColor3 = GROUND
shade.AnchorPoint = Vector2.new(0, 1)
shade.Position = UDim2.fromScale(0, 1)
shade.Size = UDim2.fromScale(1, 0.45)
shade.ZIndex = 2
local fall = Instance.new("UIGradient")
fall.Rotation = 90
fall.Transparency = NumberSequence.new(1, 0.1)
fall.Parent = shade
shade.Parent = back

local function word(name: string, text: string, weight: Enum.FontWeight, slant: Enum.FontStyle, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = Font.new(FONT, weight, slant)
	label.Text = text
	label.TextColor3 = color
	label.TextTransparency = 1
	label.AnchorPoint = Vector2.new(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Bottom
	label.ZIndex = 4
	label.Parent = back
	return label
end
local english = word("English", "HAJWALA", Enum.FontWeight.Heavy, Enum.FontStyle.Italic, CREAM)
local arabic = word("Arabic", "هجولة", Enum.FontWeight.Bold, Enum.FontStyle.Normal, GOLD)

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

local pushed, shown = 0, 0
local laidSize: Vector2? = nil
local function layOut(size: Vector2)
	if size ~= laidSize then
		laidSize = size
		-- Inside the notch's strips, and off the bottom edge.
		local left = math.max(size.X * 0.045, safe.AbsolutePosition.X - gui.AbsolutePosition.X + 16)
		local text = math.round(math.clamp(size.Y * 0.145, 40, 140))
		local base = math.round(size.Y * (marks.y - marks.swing) - size.Y * 0.03)
		english.TextSize = text
		english.Size = UDim2.fromOffset(0, text)
		english.Position = UDim2.fromOffset(left, base)
		arabic.TextSize = math.round(text * 0.74)
		arabic.Size = UDim2.fromOffset(0, text)
		arabic.Position = UDim2.fromOffset(left + english.TextBounds.X + text * 0.28, base)
		local thick = math.max(3, size.Y * marks.thick)
		for i = 1, 2 do
			faint[i].Thickness = thick
			laid[i].Thickness = thick
		end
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

gui.Parent = playerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()
-- Chat is Roblox's own and would lie over the painting.
local chatWas = true
pcall(function()
	chatWas = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
end)

local OUT = Enum.EasingDirection.Out
TweenService:Create(english, TweenInfo.new(0.5, Enum.EasingStyle.Quad, OUT), { TextTransparency = 0 }):Play()
TweenService:Create(arabic, TweenInfo.new(0.5, Enum.EasingStyle.Quad, OUT, 0, false, 0.12), { TextTransparency = 0 }):Play()

-- The painting has the connection to itself first, for two seconds at most.
task.spawn(function()
	while not picture.IsLoaded and Gate.seconds() < 2 do
		RunService.Heartbeat:Wait()
	end
	local labels: { Instance } = {}
	for _, image in Config.early do
		local label = Instance.new("ImageLabel")
		label.Image = image
		table.insert(labels, label)
	end
	ContentProvider:PreloadAsync(labels)
end)

-- The two steps that can be told from here; the client marks the others.
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	Gate.mark("game")
end)
task.spawn(function()
	-- (Set false before anything else the server does; see server init.)
	-- Read every frame, not waited for by its signal: on a server that was
	-- ready before this player came, the value arrives with the place and the
	-- signal need not fire, and the screen then stood for the whole of
	-- `longest` (40 s, seen 2027-01-02).
	while ReplicatedStorage:GetAttribute("WorldReady") ~= true do
		RunService.Heartbeat:Wait()
	end
	Gate.mark("world")
end)

local calm = GuiService.ReducedMotionEnabled
local come = false
local began = os.clock()
local stepping: RBXScriptConnection
local finishing = false
local frames, longest, seen, firstFrame = 0, 0, 0, 0
stepping = RunService.RenderStepped:Connect(function(dt: number)
	local now = os.clock() - began
	frames += 1
	if frames == 1 then
		firstFrame = Gate.seconds()
	end
	longest = math.max(longest, dt)
	dt = math.min(dt, Config.frame)
	seen += dt
	if not come and picture.IsLoaded then
		come = true
		TweenService:Create(picture, TweenInfo.new(0.5, Enum.EasingStyle.Quad, OUT), { ImageTransparency = 0 }):Play()
	end
	if not calm then
		-- Quick at first and ever slower, and it never stops dead.
		pushed = Config.push * (1 - math.exp(-now / Config.pushSeconds * 1.8))
	end
	if finishing then
		shown = math.min(1, shown + dt / Config.finishSeconds * 0.5)
	else
		-- Towards what is done, a little past it so it is never still, and
		-- never faster than would end at `least`.
		local share = Gate.share()
		local goal = math.min(0.94, share + 0.12 * (1 - share))
		local step = (goal - shown) * (1 - math.exp(-dt * 1.6))
		shown += math.clamp(step, 0, dt / Config.seen)
	end
	local size = gui.AbsoluteSize
	if size.X > 0 then
		-- (The title's width comes a frame late, with its font.)
		if arabic.Position.X.Offset < english.Position.X.Offset + english.TextBounds.X then
			laidSize = nil
		end
		layOut(size)
		if not Gate.isLifted() then
			for i = 1, 2 do
				draw(size, i, shown)
			end
		end
	end
end)

while Gate.seconds() < Config.least or (seen < Config.seen and Gate.seconds() < Config.seenBy) or not Gate.ready() do
	RunService.Heartbeat:Wait()
end
if RunService:IsStudio() then
	player:SetAttribute("LoadingLog", string.format("lifted at %.2f s, %d frames from %.1f s on, the longest %.2f s; in: %s; not in: %s", Gate.seconds(), frames, firstFrame, longest, Gate.log(), table.concat(Gate.undone(), " ")))
	-- To look at it: tick LoadingHold on ReplicatedStorage in Edit, before
	-- Play; it stays up until that is unticked.
	while ReplicatedStorage:GetAttribute("LoadingHold") == true do
		RunService.Heartbeat:Wait()
	end
end
finishing = true
while shown < 1 do
	RunService.Heartbeat:Wait()
end
-- What comes up first builds itself under the painting, then it goes.
Gate.lift()
task.wait(0.15)
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, chatWas)
end)
local away = TweenInfo.new(Config.liftSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
TweenService:Create(back, away, { BackgroundTransparency = 1 }):Play()
TweenService:Create(picture, away, { ImageTransparency = 1 }):Play()
TweenService:Create(shade, away, { BackgroundTransparency = 1 }):Play()
TweenService:Create(english, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
TweenService:Create(arabic, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
-- (A Path2D has no transparency: the marks run out to the right instead.)
for i = 1, 2 do
	faint[i].Visible = false
end
local out = os.clock()
while os.clock() - out < Config.liftSeconds do
	RunService.Heartbeat:Wait()
	local gone = math.min(1, (os.clock() - out) / (Config.liftSeconds * 0.7))
	gone = gone * gone
	for i = 1, 2 do
		local size = gui.AbsoluteSize
		laid[i].Visible = gone < 0.99
		if gone < 0.99 then
			curve(laid[i], size, i, gone, 1)
		end
	end
end
stepping:Disconnect()
gui:Destroy()
safe:Destroy()
