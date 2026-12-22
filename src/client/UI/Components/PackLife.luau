--!strict
-- What moves on the packs' store pictures (the owner, 2026-12-22: "see if u
-- can make the effect on the exhaust for the ghost live on the store
-- pages", then "they both just need to look better and more alive"), laid
-- over the picture where Make.art.packScene says:
--   flame  the VIP's two tips: the game's own blue flame, recorded in Studio
--          (tools/concepts/packs4_cut.py), and its image in the wet ground.
--          It burns, goes out a moment, and catches again; its light and the
--          tail lamps answer it.
--   sand   off the Starter's rear tyre: grains in the light of the low sun
--          (packs5_cut.py), for as long as it is shown.
--   lamps  the headlights flash twice now and then, the sun breathes.
-- Under Reduce Motion it all stands still.
local RunService = game:GetService("RunService")

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local PackLife = {}

export type Life = { root: Frame, set: (on: boolean) -> () }

-- The sheets: a frame's pixels, how many across, how many, how many a second.
type Sheet = { image: string, cell: Vector2, cols: number, frames: number, fps: number }
local SHEETS: { [string]: Sheet } = {
	flame = { image = Make.art.packFlame, cell = Vector2.new(341, 110), cols = 3, frames = 24, fps = 30 },
	sand = { image = Make.art.packSand, cell = Vector2.new(204, 204), cols = 5, frames = 25, fps = 22 },
}
-- The flame's seconds: burning, out, how long it takes to catch and to die.
local BURN = { on = 3.4, off = 0.7, catch = 0.09, die = 0.22 }
-- Its image in the wet ground: how far under (of a frame's height), how
-- squat, how see-through.
local WET = { down = 0.8, tall = 0.8, clear = 0.72 }
-- The lamps' colours, and how strong each stands and peaks.
local LAMP: { [string]: { color: Color3, low: number, high: number } } = {
	sun = { color = Color3.fromRGB(255, 214, 130), low = 0.08, high = 0.26 },
	head = { color = Color3.fromRGB(255, 242, 214), low = 0.12, high = 0.85 },
	tail = { color = Color3.fromRGB(255, 34, 26), low = 0.12, high = 0.5 },
	tips = { color = Color3.fromRGB(96, 84, 255), low = 0, high = 0.34 },
}
-- The headlights' flash: every so many seconds, twice, each so long.
local FLASH = { every = 4.2, first = 1.1, apart = 0.26, long = 0.17 }

local function burning(t: number): number
	local k = t % (BURN.on + BURN.off)
	if k > BURN.on + BURN.die then
		return 0
	elseif k > BURN.on then
		return 1 - (k - BURN.on) / BURN.die
	end
	return math.min(k / BURN.catch, 1)
end

local function flash(t: number): number
	local k = t % FLASH.every - FLASH.first
	for i = 0, 1 do
		local at = (k - i * FLASH.apart) / FLASH.long
		if at > 0 and at < 1 then
			return math.sin(at * math.pi)
		end
	end
	return 0
end

-- `cut`: which of the pack's pictures ("banner", "panel", "card") `parent` is.
function PackLife.new(parent: Instance, id: string, cut: string, z: number): Life
	local scene = Make.art.packScene[id]
	local root = Make.frame(parent, "Life")
	root.Size = UDim2.fromScale(1, 1)
	root.ZIndex = z
	root.Visible = false
	local function place(o: GuiObject, name: string)
		local b = scene.at[name][cut]
		o.Position = UDim2.fromScale(b[1], b[2])
		o.Size = UDim2.fromScale(b[3], b[4])
	end

	type Lamp = { image: ImageLabel, kind: string }
	local lamps: { Lamp } = {}
	for name, kind in scene.lamps do
		local i = Make.image(root, name, Make.art.glow, LAMP[kind].color)
		place(i, name)
		table.insert(lamps, { image = i, kind = kind })
	end

	local sheet = SHEETS[scene.moves]
	local box = Make.frame(root, "Moves")
	place(box, scene.moves)
	box.ZIndex = 2
	local wet: ImageLabel? = nil
	if scene.moves == "flame" then
		local w = Make.image(box, "Wet", sheet.image)
		w.Position = UDim2.fromScale(0, WET.down)
		w.Size = UDim2.fromScale(1, WET.tall)
		w.ImageRectSize = sheet.cell
		wet = w
	end
	local main = Make.image(box, "Main", sheet.image)
	main.Size = UDim2.fromScale(1, 1)
	main.ZIndex = 2
	main.ImageRectSize = sheet.cell

	local function draw(t: number)
		local i = math.floor(t * sheet.fps) % sheet.frames
		local at = Vector2.new((i % sheet.cols) * sheet.cell.X, (i // sheet.cols) * sheet.cell.Y)
		local fire = burning(t)
		main.ImageRectOffset = at
		main.ImageTransparency = if wet then 1 - fire else 0
		if wet then
			wet.ImageRectOffset = at
			wet.ImageTransparency = 1 - fire * (1 - WET.clear)
		end
		for _, l in lamps do
			local k = 0
			if l.kind == "sun" then
				k = 0.5 + 0.5 * math.sin(t * 1.3)
			elseif l.kind == "head" then
				k = flash(t)
			elseif l.kind == "tail" then
				-- (He lifts off, he brakes.)
				k = 1 - fire
			else
				k = fire * (0.8 + 0.2 * math.sin(t * 41))
			end
			local s = LAMP[l.kind]
			l.image.ImageTransparency = 1 - (s.low + (s.high - s.low) * k)
		end
	end
	draw(1)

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
				if cam and x + root.AbsoluteSize.X > 0 and x < cam.ViewportSize.X then
					draw(os.clock() - began)
				end
			end)
		end,
	}
end

return PackLife
