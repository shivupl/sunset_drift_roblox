--!strict
-- Builds Riyadh's skyline on this player's machine, from the list server
-- Cityscape leaves on ReplicatedStorage (attribute "Riyadh"): the named
-- towers and the low city at their feet. The shapes are cut with
-- GeometryService and, like the far dunes, exist only where they were cut,
-- so the server cannot do it. The haze, the glow and the plain blocks behind
-- are still the server's.
--
-- They go in the server's own Cityscape folder, where the LIGHT slider finds
-- them by name (Shared.LightMix.kinds).
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Solid = require(script.Solid)
local Towers = require(script.Towers)

local ATTRIBUTE = "Riyadh"
local AT_ONCE = 6 -- towers being cut at a time

type Recipe = {
	mps: number,
	seed: number,
	palette: { [string]: { number } },
	marks: { Towers.Mark & { at: { number } } }, -- at: x, y, z in studs, then the yaw
	quarter: Towers.Mark,
	quarterShapes: number,
	quarters: { { number } }, -- x, y, z, yaw, which shape
}

local Riyadh = {}

local function frameOf(at: { number }): CFrame
	return CFrame.new(at[1], at[2], at[3]) * CFrame.Angles(0, at[4], 0)
end

function Riyadh.build(r: Recipe, parent: Instance)
	Solid.setScale(r.mps)
	local palette: Towers.Palette = {}
	for name, c in r.palette do
		palette[name] = Color3.new(c[1], c[2], c[3])
	end
	-- One tower that cannot be cut must not take the others with it.
	local function try(kind: string, site: Solid.Site, m: Towers.Mark, seed: number)
		local ok, err = pcall((Towers :: any)[kind], site, m, palette, Random.new(seed))
		if not ok then
			warn(`[Riyadh] could not build {kind}: {err}`)
		end
	end
	-- A few towers at a time: each is a string of waits on the geometry kernel,
	-- which cuts on its own threads, and behind the loading screen nobody is
	-- driving yet (one at a time until 2027-01-02).
	local jobs: { () -> () } = {}
	for i, m in r.marks do
		table.insert(jobs, function()
			local model = Instance.new("Model")
			model.Name = m.kind
			try(m.kind, { frame = frameOf(m.at), parent = model }, m, r.seed + i * 37)
			model.Parent = parent
		end)
	end
	-- The quarters: a few cut once, the rest copies.
	local shapes: { Model } = {}
	for i = 1, r.quarterShapes do
		table.insert(jobs, function()
			local model = Instance.new("Model")
			model.Name = "Quarter"
			try("quarter", { frame = CFrame.identity, parent = model }, r.quarter, r.seed + i * 911)
			shapes[i] = model
		end)
	end
	local nextJob, working = 1, AT_ONCE
	for _ = 1, AT_ONCE do
		task.spawn(function()
			while nextJob <= #jobs do
				local job = jobs[nextJob]
				nextJob += 1
				job()
				-- (So a frame is not all towers.)
				task.wait()
			end
			working -= 1
		end)
	end
	while working > 0 do
		task.wait()
	end
	for i, q in r.quarters do
		local model = shapes[q[5]]:Clone()
		local frame = frameOf(q)
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.CFrame = frame * part.CFrame
			end
		end
		model.Parent = parent
		if i % 8 == 0 then
			task.wait()
		end
	end
	for _, model in shapes do
		model:Destroy()
	end
end

function Riyadh.start()
	local json = ReplicatedStorage:GetAttribute(ATTRIBUTE)
	while typeof(json) ~= "string" do
		ReplicatedStorage:GetAttributeChangedSignal(ATTRIBUTE):Wait()
		json = ReplicatedStorage:GetAttribute(ATTRIBUTE)
	end
	local parent = Workspace:WaitForChild("World"):WaitForChild("Cityscape")
	Riyadh.build(HttpService:JSONDecode(json :: string) :: any, parent)
end

return Riyadh
