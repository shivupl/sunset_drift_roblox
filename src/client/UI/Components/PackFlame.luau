--!strict
-- The VIP car's blue flame, alive on the store's pictures (the owner,
-- 2026-12-22: "see if u can make the effect on the exhaust for the ghost
-- live on the store pages"). It is the game's own flame: recorded in Studio
-- out of the Shabah's two tips at the pose of its picture, cut to a sheet of
-- frames that loops (tools/concepts/packs4_cut.py), and played here over the
-- tips in the picture, with its light on the wet ground under it. It burns,
-- goes out a moment, and catches again. Under Reduce Motion one frame
-- stands.
local RunService = game:GetService("RunService")

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local PackFlame = {}

-- Where the sheet's frame lies on its picture, as shares of the picture.
export type Box = { x: number, y: number, w: number, h: number }
export type Flame = { root: Frame, set: (on: boolean) -> () }

-- The sheet: a frame's pixels, how many across, how many, and how many a
-- second (as they were recorded).
local SHEET = { cell = Vector2.new(341, 110), cols = 3, frames = 24, fps = 30 }
-- Seconds: burning, out, and how long it takes to catch and to die.
local BURN = { on = 3.4, off = 0.7, catch = 0.09, die = 0.22 }
-- Its image in the wet ground: how far under (of a frame's height), how
-- squat, how see-through.
local WET = { down = 0.8, tall = 0.8, clear = 0.72 }

local function strength(t: number): number
	local k = t % (BURN.on + BURN.off)
	if k > BURN.on + BURN.die then
		return 0
	elseif k > BURN.on then
		return 1 - (k - BURN.on) / BURN.die
	end
	return math.min(k / BURN.catch, 1)
end

function PackFlame.new(parent: Instance, box: Box, z: number): Flame
	local root = Make.frame(parent, "Flame")
	root.Position = UDim2.fromScale(box.x, box.y)
	root.Size = UDim2.fromScale(box.w, box.h)
	root.ZIndex = z
	root.Visible = false
	local wet = Make.image(root, "Wet", Make.art.packFlame)
	wet.Position = UDim2.fromScale(0, WET.down)
	wet.Size = UDim2.fromScale(1, WET.tall)
	local fire = Make.image(root, "Fire", Make.art.packFlame)
	fire.Size = UDim2.fromScale(1, 1)
	fire.ZIndex = 2
	local function draw(i: number, k: number)
		local at = Vector2.new((i % SHEET.cols) * SHEET.cell.X, (i // SHEET.cols) * SHEET.cell.Y)
		for _, image in { wet, fire } do
			image.ImageRectOffset = at
		end
		fire.ImageTransparency = 1 - k
		wet.ImageTransparency = 1 - k * (1 - WET.clear)
	end
	wet.ImageRectSize, fire.ImageRectSize = SHEET.cell, SHEET.cell
	draw(0, 1)

	local link: RBXScriptConnection? = nil
	local function stop()
		local l = link
		link = nil
		if l then
			l:Disconnect()
		end
	end
	root.Destroying:Connect(stop)
	return {
		root = root,
		set = function(on: boolean)
			root.Visible = on
			stop()
			if not on or Motion.calm() then
				return
			end
			local began = os.clock()
			link = RunService.Heartbeat:Connect(function()
				if not root:IsDescendantOf(game) then
					stop()
					return
				end
				-- (A page waiting at the side of the store's track rests.)
				local cam = workspace.CurrentCamera
				local x = root.AbsolutePosition.X
				if not cam or x + root.AbsoluteSize.X < 0 or x > cam.ViewportSize.X then
					return
				end
				local t = os.clock() - began
				draw(math.floor(t * SHEET.fps) % SHEET.frames, strength(t))
			end)
		end,
	}
end

return PackFlame
