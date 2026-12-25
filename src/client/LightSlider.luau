--!strict
-- The LIGHT slider's bar (Shared.LightMix): a LIGHT button beside ADMIN, for
-- the same players and in Studio, puts it up and away. One line in the top
-- row, between its buttons and the cash (a panel under the row stood over the
-- horizon, which is what is being judged): NOW at one end, REAL at the other,
-- felt as it moves, its number, and a button to the other hour on the same
-- spot. It stays up while driving.
--
-- In the dealership the same button and bar move that room's own light
-- instead (Shared.DealerLight; the owner, 2026-12-25: "make a slider as well
-- for that"), each keeping its own number.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LightMix = require(Shared:WaitForChild("LightMix"))
local DealerLight = require(Shared:WaitForChild("DealerLight"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Panel = require(UI:WaitForChild("Components"):WaitForChild("Panel"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Sky = require(script.Parent:WaitForChild("Sky"))
local GarageView = require(script.Parent:WaitForChild("Garage"):WaitForChild("GarageView"))

local LightSlider = {}

-- Reference pixels. `middle`: the bar's middle, of the screen's width. A
-- screen narrower than `narrow` (a phone) has no room for it between the
-- row's buttons and the cash, so there it hangs `under` the row. In the
-- dealership its middle is `room`: between the title and the cash, over the
-- car's side of the screen and clear of the list (`roomNarrow` on a phone).
local S = { top = 8, under = 66, narrow = 1000, middle = 0.56, room = 0.42, roomNarrow = 0.36, height = 44, pad = 10, word = 34, rail = 6, track = 130, thumb = 20, value = 42, button = 78, press = 34, gap = 8, step = 0.01 }

local player = Players.LocalPlayer

function LightSlider.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "LightSlider"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 89 -- under ADMIN's
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.IgnoreGuiInset = true
	screen.Enabled = false

	-- The opener, on ADMIN's right.
	local open = Instance.new("TextButton")
	open.Name = "Open"
	open.Text = "LIGHT"
	open.FontFace = Theme.type.label.font
	open.TextSize = Theme.type.label.size
	open.TextColor3 = Theme.color.text
	open.BackgroundColor3 = Theme.color.block
	open.BackgroundTransparency = Theme.alpha.block
	open.BorderSizePixel = 0
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, 88, 0.62, 0)
	open.Size = UDim2.fromOffset(72, Theme.minTarget)
	Make.corner(open, Theme.radius.sm)
	Make.stroke(open, Theme.color.line, Theme.stroke.hair)
	open.Parent = screen

	local root = Make.frame(screen, "Root")
	local rootScale = Make.scale(root)
	local panel = Panel.new(root, "Panel")
	local inRoom = false -- the dealership has the screen
	local function attribute(): string
		return if inRoom then DealerLight.ATTRIBUTE else LightMix.ATTRIBUTE
	end
	local function fit()
		local camera = workspace.CurrentCamera
		local s = Theme.fit(Kit.isTouch(), if camera then camera.ViewportSize else Theme.ref.phone)
		rootScale.Scale = s
		root.Size = UDim2.fromScale(1 / s, 1 / s)
		local narrow = camera ~= nil and camera.ViewportSize.X < S.narrow
		panel.Position = UDim2.new(if not inRoom then S.middle elseif narrow then S.roomNarrow else S.room, 0, 0, if narrow then S.under else S.top)
	end
	fit()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Active = true
	panel.Visible = false

	local x = S.pad
	local function word(name: string, text: string, wide: number, color: Color3): TextLabel
		local t = Make.text(panel, name, text, Theme.type.label, color)
		t.Position = UDim2.fromOffset(x, 0)
		t.Size = UDim2.new(0, wide, 1, 0)
		t.TextXAlignment = Enum.TextXAlignment.Center
		x += wide + S.gap
		return t
	end
	word("Now", "NOW", S.word, Theme.color.text)
	-- (Half the knob clear of the words at either end.)
	local trackX = x + S.thumb / 2
	x += S.track + S.thumb + S.gap
	word("Real", "REAL", S.word, Theme.color.text)
	local value = word("Value", "0%", S.value, Theme.color.gold)

	local hit = Instance.new("TextButton")
	hit.Name = "Track"
	hit.AutoButtonColor = false
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.fromOffset(trackX, 0)
	hit.Size = UDim2.new(0, S.track, 1, 0)
	hit.Parent = panel
	local rail = Make.frame(hit, "Rail", Theme.color.ground, 0.2)
	rail.AnchorPoint = Vector2.new(0, 0.5)
	rail.Position = UDim2.fromScale(0, 0.5)
	rail.Size = UDim2.new(1, 0, 0, S.rail)
	Make.corner(rail, S.rail)
	Make.stroke(rail, Theme.color.line, Theme.stroke.hair)
	local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
	Make.corner(fill, S.rail)
	local warm = Instance.new("UIGradient")
	warm.Color = ColorSequence.new(Theme.color.accent, Theme.color.gold)
	warm.Parent = fill
	local thumb = Make.frame(hit, "Thumb", Theme.color.text, 0)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Size = UDim2.fromOffset(S.thumb, S.thumb)
	thumb.ZIndex = 3
	Make.corner(thumb, S.thumb)
	Make.stroke(thumb, Theme.color.ground, Theme.stroke.picked, 0.2)

	local other = Button.new(panel, { text = "NIGHT", kind = "quiet", round = true, width = S.button, height = S.press, style = Theme.type.label, onActivated = function()
		Sky.set(if Sky.current() == "night" then "sunset" else "night")
	end })
	other.root.AnchorPoint = Vector2.new(0, 0.5)
	other.root.Position = UDim2.new(0, x, 0.5, 0)
	local wide = x + S.button + S.pad

	local function draw()
		local at = math.clamp(tonumber(player:GetAttribute(attribute())) or 0, 0, 1)
		fill.Size = UDim2.fromScale(at, 1)
		thumb.Position = UDim2.fromScale(at, 0.5)
		value.Text = `{math.floor(at * 100 + 0.5)}%`
	end
	player:GetAttributeChangedSignal(LightMix.ATTRIBUTE):Connect(draw)
	player:GetAttributeChangedSignal(DealerLight.ATTRIBUTE):Connect(draw)
	local function hour()
		other.setText(if Sky.current() == "night" then "SUNSET" else "NIGHT")
	end
	hour()
	Sky.watch(hour)

	-- One finger (or the mouse) on the rail at a time.
	local held: InputObject? = nil
	local function follow(x: number)
		local at = math.clamp((x - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
		player:SetAttribute(attribute(), math.round(at / S.step) * S.step)
	end
	hit.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			held = io
			follow(io.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement)) then
			follow(io.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or io.UserInputType == h.UserInputType) then
			held = nil
		end
	end)

	open.Activated:Connect(function()
		panel.Visible = not panel.Visible
	end)
	-- For the players the server marks Admin and in Studio; away while a room
	-- without a slider has the view (the garage's, a pack's, the case's).
	local function allowed()
		local pack = player:GetAttribute("PackShowOpen") == true or player:GetAttribute("CameraHeld") == true
		local shown = player:GetAttribute("GarageOpen") == true
		inRoom = shown and not pack and GarageView.mode() == "dealer"
		local room = pack or (shown and not inRoom)
		-- (The room has one hour: no NIGHT there.)
		other.root.Visible = not inRoom
		panel.Size = UDim2.fromOffset(if inRoom then wide - S.button - S.gap else wide, S.height)
		held = nil
		-- Beside ADMIN, which stands higher in the dealership (AdminPanel).
		open.Position = UDim2.new(0, 88, if inRoom then 0.5 else 0.62, 0)
		fit()
		draw()
		screen.Enabled = (player:GetAttribute("Admin") == true or RunService:IsStudio()) and not room
	end
	for _, name in { "Admin", "GarageOpen", "PackShowOpen", "CameraHeld" } do
		player:GetAttributeChangedSignal(name):Connect(allowed)
	end
	allowed()
	screen.Parent = player:WaitForChild("PlayerGui")
end

return LightSlider
