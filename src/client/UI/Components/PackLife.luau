--!strict
-- What moves on the packs' store pictures (the owner, 2026-12-22: "see if u
-- can make the effect on the exhaust for the ghost live on the store
-- pages", then "they both just need to look better and more alive"), laid
-- over the picture where Make.art.packScene says:
--   flame  the VIP's two tips: the game's own blue flame, recorded in Studio
--          (tools/concepts/packs4_cut.py), and its image in the wet ground.
--          It burns, goes out a moment, and catches again; its light and the
--          tail lamps answer it.
--   lit    the Starter's own lamps: the same photograph taken with them on
--          (packs6_cut.py) comes up over the one with them off, so the light
--          on the road, the paint and the seats is the picture's.
--   drift  fine sand the wind takes over the road in front of it, faint.
-- (The Starter first had grains off a tyre, flashing headlights and a sun
-- that breathed: "shouldnt look so tacky". Nothing is drawn on it now that
-- the photograph could not hold.)
-- Under Reduce Motion it all stands still, the lamps on.
local RunService = game:GetService("RunService")

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local PackLife = {}

export type Life = { root: Frame, set: (on: boolean) -> () }

-- The flame's sheet: a frame's pixels, how many across, how many, how many a
-- second.
local FLAME = { cell = Vector2.new(341, 110), cols = 3, frames = 24, fps = 30 }
-- The flame's seconds: burning, out, how long it takes to catch and to die.
local BURN = { on = 3.4, off = 0.7, catch = 0.09, die = 0.22 }
-- Its image in the wet ground: how far under (of a frame's height), how
-- squat, how see-through.
local WET = { down = 0.8, tall = 0.8, clear = 0.72 }
-- The lamps' colours, and how strong each stands and peaks.
local LAMP: { [string]: { color: Color3, low: number, high: number } } = {
	tail = { color = Color3.fromRGB(255, 34, 26), low = 0.12, high = 0.5 },
	tips = { color = Color3.fromRGB(96, 84, 255), low = 0, high = 0.34 },
}
-- The Starter's lamps, seconds: dark, coming up (quick at first, then to
-- full), on, going down. Off is short: the lit picture is the one to be seen.
local LIT = { dark = 0.8, up = 1.1, on = 7, down = 1.6 }
-- The sand on the wind: each strip's row in its image, how many of the box's
-- widths it goes a second (toward the car's tail), how strong; the box leans
-- as the road's far edge does, and the strip fades to nothing at both ends.
local STRIP = 512
local DRIFT = {
	{ row = 0, speed = 0.11, strong = 0.34 },
	{ row = 1, speed = 0.17, strong = 0.24 },
}
local ROAD_LEAN = -4
local ENDS = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.22, 0),
	NumberSequenceKeypoint.new(0.72, 0),
	NumberSequenceKeypoint.new(1, 1),
})

-- The moment shown where nothing may move: the flame burning, the lamps on.
local STILL = 3

local function burning(t: number): number
	local k = t % (BURN.on + BURN.off)
	if k > BURN.on + BURN.die then
		return 0
	elseif k > BURN.on then
		return 1 - (k - BURN.on) / BURN.die
	end
	return math.min(k / BURN.catch, 1)
end

local function lit(t: number): number
	local k = t % (LIT.dark + LIT.up + LIT.on + LIT.down) - LIT.dark
	if k < 0 then
		return 0
	elseif k < LIT.up then
		return 1 - (1 - k / LIT.up) ^ 3
	elseif k < LIT.up + LIT.on then
		return 1
	end
	local d = (k - LIT.up - LIT.on) / LIT.down
	return 1 - d * d * (3 - 2 * d)
end

-- `cut`: which of the pack's pictures ("banner", "panel", "card",
-- "tab") `parent` is.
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

	local fires: { ImageLabel } = {}
	if scene.at.flame then
		local box = Make.frame(root, "Flame")
		place(box, "flame")
		box.ZIndex = 2
		local main = Make.image(box, "Main", Make.art.packFlame)
		main.Size = UDim2.fromScale(1, 1)
		main.ZIndex = 2
		main.ImageRectSize = FLAME.cell
		fires = { main }
		-- (A button is cut at the car's feet: the image fell outside it.)
		if cut ~= "tab" then
			local wet = Make.image(box, "Wet", Make.art.packFlame)
			wet.Position = UDim2.fromScale(0, WET.down)
			wet.Size = UDim2.fromScale(1, WET.tall)
			wet.ImageRectSize = FLAME.cell
			table.insert(fires, wet)
		end
	end

	local lamplight: ImageLabel? = nil
	if scene.lit then
		local l = Make.image(root, "Lit", scene.lit[cut])
		l.Size = UDim2.fromScale(1, 1)
		lamplight = l
	end
	local strips: { ImageLabel } = {}
	if scene.at.drift then
		for i, d in DRIFT do
			local s = Make.image(root, "Drift" .. i, Make.art.packDrift, nil, 1 - d.strong)
			place(s, "drift")
			s.Rotation = ROAD_LEAN
			s.ZIndex = 2
			s.ImageRectSize = Vector2.new(STRIP, STRIP)
			local g = Instance.new("UIGradient")
			g.Transparency = ENDS
			g.Parent = s
			strips[i] = s
		end
	end

	-- (`dark`: seconds the lamps waited for their picture.)
	local function draw(t: number, dark: number)
		local fire = burning(t)
		if fires[1] then
			local i = math.floor(t * FLAME.fps) % FLAME.frames
			local at = Vector2.new((i % FLAME.cols) * FLAME.cell.X, (i // FLAME.cols) * FLAME.cell.Y)
			for n, f in fires do
				f.ImageRectOffset = at
				f.ImageTransparency = 1 - fire * (if n == 1 then 1 else 1 - WET.clear)
			end
		end
		if lamplight then
			-- (Never quite clear: a picture nobody sees is not fetched.)
			lamplight.ImageTransparency = math.min(1 - lit(t - dark), 0.99)
		end
		for i, s in strips do
			s.ImageRectOffset = Vector2.new((-t * DRIFT[i].speed % 1) * STRIP, DRIFT[i].row * STRIP)
		end
		for _, l in lamps do
			-- (Tail: he lifts off, he brakes. Tips: the flame's own light.)
			local k = if l.kind == "tail" then 1 - fire else fire * (0.8 + 0.2 * math.sin(t * 41))
			local s = LAMP[l.kind]
			l.image.ImageTransparency = 1 - (s.low + (s.high - s.low) * k)
		end
	end
	draw(STILL, 0)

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
			local dark = 0
			link = RunService.Heartbeat:Connect(function()
				if not root:IsDescendantOf(game) then
					stop()
					return
				end
				-- (A page waiting at the side of the store's track rests.)
				local cam = workspace.CurrentCamera
				local x = root.AbsolutePosition.X
				if cam and x + root.AbsoluteSize.X > 0 and x < cam.ViewportSize.X then
					local t = os.clock() - began
					if lamplight and not lamplight.IsLoaded then
						dark = t
					end
					draw(t, dark)
				end
			end)
		end,
	}
end

return PackLife
