--!strict
-- The Pearl finish on screen (Shared.Pearl; CosmeticsConfig.render.pearl).
-- CarCosmetics marks each pearl-painted piece with the tag below, the
-- paint's colour and the way the piece looks out of the body; this repaints
-- every marked piece in the world for where the camera is, a few times a
-- second. Marks are an attribute and a tag so a copy of the piece keeps
-- them: the kit car wears clones of our car's body (client KitCar), and they
-- pearl with no word from here. A piece outside the world (a ViewportFrame's
-- car) is left at the paint's own colour: its camera is not ours.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Pearl = require(Shared:WaitForChild("Pearl"))

local PearlPaint = {}

PearlPaint.TAG = "PearlPaint"
PearlPaint.BASE = "PearlBase" -- Color3: the paint's colour, face-on
PearlPaint.NORMAL = "PearlNormal" -- Vector3: the way the piece looks, in its own space

local cfg = CosmeticsConfig.render.pearl

-- The step last drawn on each piece: a piece is repainted only when its
-- step changes.
local drawn: { [BasePart]: number } = {}

-- Marks a piece as pearl-painted in `base`, looking out along `normal`
-- (world space, now), and paints it face-on until the next look.
function PearlPaint.mark(part: BasePart, base: Color3, normal: Vector3)
	part:SetAttribute(PearlPaint.BASE, base)
	part:SetAttribute(PearlPaint.NORMAL, part.CFrame:VectorToObjectSpace(normal))
	drawn[part] = nil
	CollectionService:AddTag(part, PearlPaint.TAG)
end

-- The piece is no longer pearl-painted. Its colour is the caller's to set.
function PearlPaint.clear(part: BasePart)
	if CollectionService:HasTag(part, PearlPaint.TAG) then
		CollectionService:RemoveTag(part, PearlPaint.TAG)
		part:SetAttribute(PearlPaint.BASE, nil)
		part:SetAttribute(PearlPaint.NORMAL, nil)
	end
	drawn[part] = nil
end

CollectionService:GetInstanceRemovedSignal(PearlPaint.TAG):Connect(function(inst: Instance)
	drawn[inst :: BasePart] = nil
end)

local function look()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	for _, inst in CollectionService:GetTagged(PearlPaint.TAG) do
		if not inst:IsA("BasePart") or not inst:IsDescendantOf(workspace) then
			continue
		end
		local base = inst:GetAttribute(PearlPaint.BASE)
		local normal = inst:GetAttribute(PearlPaint.NORMAL)
		if typeof(base) ~= "Color3" or typeof(normal) ~= "Vector3" then
			continue
		end
		local to = eye - inst.Position
		if to.Magnitude < 1e-3 then
			continue
		end
		local facing = math.abs(inst.CFrame:VectorToWorldSpace(normal):Dot(to.Unit))
		local step = math.floor(facing * cfg.steps + 0.5)
		if drawn[inst] ~= step then
			drawn[inst] = step
			inst.Color = Pearl.flop(base, step / cfg.steps, cfg)
		end
	end
end

local waited = 0
RunService.RenderStepped:Connect(function(dt: number)
	waited += dt
	if waited >= cfg.interval then
		waited = 0
		look()
	end
end)

return PearlPaint
