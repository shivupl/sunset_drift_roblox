--!strict
-- The left menu's icons moving (the owner, 2026-12-08: "more lively yet
-- simple ... while keeping incons the same"): each has one small move of its
-- own and comes back to rest. TopBar says when. Nothing moves with Roblox's
-- reduced motion on.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

local TileMoves = {}

-- `by`: px at a 24 px icon; `turn`: degrees. Out, then back past rest a
-- little and home.
type Move = { by: Vector2, turn: number, out: number, back: number }
local MOVES: { [string]: Move } = {
	store = { by = Vector2.new(0, -3), turn = 0, out = 0.12, back = 0.26 }, -- a hop
	garage = { by = Vector2.new(0, -1), turn = -13, out = 0.16, back = 0.34 }, -- up on two wheels
	customize = { by = Vector2.zero, turn = 32, out = 0.16, back = 0.3 }, -- a turn of a bolt
	exit = { by = Vector2.new(3, 0), turn = 0, out = 0.12, back = 0.26 }, -- out of its door
	dealer = { by = Vector2.zero, turn = 24, out = 0.14, back = 0.28 }, -- a key turned
}
local ICON = 24
-- Coming up (TUNE and EXIT as you get in the car): the icon grows from this
-- share, the second a moment after the first.
local ARRIVE = { from = 0.7, time = 0.24, step = 0.06 }
-- Slower than this, studs/s, the car is parked.
local PARKED = 3

-- The icon's rest is kept from the first move, as another can start midway.
local rests: { [GuiObject]: { position: UDim2, size: UDim2 } } = setmetatable({}, { __mode = "k" }) :: any
local runs: { [GuiObject]: number } = setmetatable({}, { __mode = "k" }) :: any

local function restOf(icon: GuiObject): { position: UDim2, size: UDim2 }
	local r = rests[icon]
	if not r then
		r = { position = icon.Position, size = icon.Size }
		rests[icon] = r
	end
	return r
end

function TileMoves.play(id: string, icon: GuiObject)
	local m = MOVES[id]
	if not m or Motion.calm() then
		return
	end
	local rest = restOf(icon)
	local run = (runs[icon] or 0) + 1
	runs[icon] = run
	local drawn = icon:GetAttribute("Drawn") -- a raised button's, whose cell is bigger than its icon
	local k = (if type(drawn) == "number" then drawn else rest.size.X.Offset) / ICON
	local out = TweenService:Create(icon, TweenInfo.new(m.out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = rest.position + UDim2.fromOffset(math.round(m.by.X * k), math.round(m.by.Y * k)),
		Rotation = m.turn,
	})
	out:Play()
	task.delay(m.out, function()
		if runs[icon] == run and icon.Parent then
			TweenService:Create(icon, TweenInfo.new(m.back, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = rest.position, Rotation = 0 }):Play()
		end
	end)
end

-- The icon comes up, then makes its move. `nth`: from 0.
function TileMoves.arrive(id: string, icon: GuiObject, nth: number)
	if Motion.calm() then
		return
	end
	local size = restOf(icon).size
	icon.Size = UDim2.fromOffset(math.round(size.X.Offset * ARRIVE.from), math.round(size.Y.Offset * ARRIVE.from))
	task.delay(nth * ARRIVE.step, function()
		TweenService:Create(icon, TweenInfo.new(ARRIVE.time, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = size }):Play()
		task.wait(ARRIVE.time)
		TileMoves.play(id, icon)
	end)
end

-- Whether the player is on foot or in a parked car.
function TileMoves.still(): boolean
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	return seat == nil or seat.AssemblyLinearVelocity.Magnitude < PARKED
end

return TileMoves
