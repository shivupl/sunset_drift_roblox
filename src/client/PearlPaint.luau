--!strict
-- The Pearl finish on screen (Shared.Pearl; CosmeticsConfig.render.pearl).
-- CarCosmetics marks each pearl-painted piece with the tag below, the
-- paint's colour, the body's middle and the car's length; this repaints
-- every marked piece in the world for where the camera is, a few times a
-- second. Every piece of a car carries the same middle and length, so they
-- all take the same colour, by the viewing angle and by where the sun is to
-- the eye: the body shifts as a whole (the owner,
-- 2026-12-18: "make sure it applies to car body as a whole and not just
-- individual panels"). The marks are a tag and attributes, held in the
-- piece's own space, so a copy of the piece keeps them wherever it is put:
-- the kit car wears clones of our car's body (client KitCar), and they pearl
-- with no word from here. A piece outside the world (a ViewportFrame's car)
-- is left at the paint's own colour: its camera is not ours.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Pearl = require(Shared:WaitForChild("Pearl"))

local PearlPaint = {}

PearlPaint.TAG = "PearlPaint"
PearlPaint.BASE = "PearlBase" -- Color3: the paint's colour
PearlPaint.MIDDLE = "PearlMiddle" -- Vector3: the body's middle, in the piece's space
PearlPaint.ALONG = "PearlAlong" -- Vector3: the car's length, in the piece's space
PearlPaint.CAR = "PearlCar" -- string: the car's catalog id (client PearlShell finds its shell by it)
PearlPaint.PAINT = "PearlPaintId" -- string: the paint item's id (a paint may have pearl looks of its own)

-- The numbers in use: the main pearl, or the side variant the owner is
-- looking at (CosmeticsConfig.render.pearlLooks; the LocalPlayer attribute
-- PearlLook, cycled in Studio with N).
local looks = CosmeticsConfig.render.pearlLooks
local cfg: Pearl.Config = Pearl.look(CosmeticsConfig.render.pearl, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))
-- A paint with pearl looks of its own (CosmeticsConfig.render.pearlPaints):
-- its numbers, made once per choice.
local paintSets = CosmeticsConfig.render.pearlPaints :: { [string]: Pearl.PaintSet }
local paintCfg: { [string]: Pearl.Config } = {}

-- The step last drawn on each piece: a piece is repainted only when its
-- step changes.
local drawn: { [BasePart]: number } = {}

-- Marks a piece as pearl-painted in `base`, on a body whose middle is at
-- `middle` and whose length runs `along` (world space, now).
function PearlPaint.mark(part: BasePart, base: Color3, middle: Vector3, along: Vector3, carId: string?, paintId: string?)
	part:SetAttribute(PearlPaint.BASE, base)
	part:SetAttribute(PearlPaint.PAINT, paintId)
	part:SetAttribute(PearlPaint.CAR, carId)
	part:SetAttribute(PearlPaint.MIDDLE, part.CFrame:PointToObjectSpace(middle))
	part:SetAttribute(PearlPaint.ALONG, part.CFrame:VectorToObjectSpace(along))
	drawn[part] = nil
	CollectionService:AddTag(part, PearlPaint.TAG)
end

-- The piece is no longer pearl-painted. Its colour is the caller's to set.
function PearlPaint.clear(part: BasePart)
	if CollectionService:HasTag(part, PearlPaint.TAG) then
		CollectionService:RemoveTag(part, PearlPaint.TAG)
		part:SetAttribute(PearlPaint.BASE, nil)
		part:SetAttribute(PearlPaint.MIDDLE, nil)
		part:SetAttribute(PearlPaint.ALONG, nil)
		part:SetAttribute(PearlPaint.CAR, nil)
		part:SetAttribute(PearlPaint.PAINT, nil)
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
	local sun = Lighting:GetSunDirection()
	for _, inst in CollectionService:GetTagged(PearlPaint.TAG) do
		if not inst:IsA("BasePart") or not inst:IsDescendantOf(workspace) then
			continue
		end
		local base = inst:GetAttribute(PearlPaint.BASE)
		local middle = inst:GetAttribute(PearlPaint.MIDDLE)
		local along = inst:GetAttribute(PearlPaint.ALONG)
		if typeof(base) ~= "Color3" or typeof(middle) ~= "Vector3" or typeof(along) ~= "Vector3" then
			continue
		end
		local frame = inst.CFrame
		local view = eye - frame:PointToWorldSpace(middle)
		local facing = Pearl.facing(view, frame:VectorToWorldSpace(along))
		local c = PearlPaint.config(inst:GetAttribute(PearlPaint.PAINT))
		local step = math.floor(facing * c.steps + 0.5)
		-- And where the sun is to the eye, in as many steps.
		local lit = math.floor(Pearl.glance(view, sun) * c.steps + 0.5)
		local key = step * 1000 + lit
		if drawn[inst] ~= key then
			drawn[inst] = key
			inst.Color = Pearl.flop(base, step / c.steps, c, lit / c.steps)
		end
	end
end

-- A change of look: every body is drawn again, the kit car's copies with
-- them.
Players.LocalPlayer.AttributeChanged:Connect(function(name: string)
	if string.sub(name, 1, #Pearl.ATTRIBUTE) == Pearl.ATTRIBUTE then
		cfg = Pearl.look(CosmeticsConfig.render.pearl, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))
		table.clear(paintCfg)
		table.clear(drawn)
	end
end)

-- The numbers in use now for a body in the paint `paintId` (client
-- PearlShell draws by them too): the paint's own look, or the main pearl's.
function PearlPaint.config(paintId: any): Pearl.Config
	local set = if type(paintId) == "string" then paintSets[paintId] else nil
	if not set then
		return cfg
	end
	local have = paintCfg[paintId]
	if not have then
		have = Pearl.paintLook(CosmeticsConfig.render.pearl, set, Players.LocalPlayer:GetAttribute(Pearl.paintAttribute(paintId)))
		paintCfg[paintId] = have
	end
	return have
end

-- The paint with looks of its own being worn in the world, if any: the
-- chooser cycles its looks then.
local function wornSet(): (string?, Pearl.PaintSet?)
	for _, inst in CollectionService:GetTagged(PearlPaint.TAG) do
		local id = inst:GetAttribute(PearlPaint.PAINT)
		if type(id) == "string" and paintSets[id] and inst:IsDescendantOf(workspace) then
			return id, paintSets[id]
		end
	end
	return nil, nil
end

-- The owner's chooser (client PearlChip's button; N in Studio): the next
-- look, and what the button reads.
function PearlPaint.next()
	local player = Players.LocalPlayer
	local id, set = wornSet()
	if id and set then
		local name = Pearl.paintAttribute(id)
		player:SetAttribute(name, Pearl.after(set.order, player:GetAttribute(name)))
		return
	end
	player:SetAttribute(Pearl.ATTRIBUTE, Pearl.after(looks.order, player:GetAttribute(Pearl.ATTRIBUTE)))
end

function PearlPaint.label(): string
	local id, set = wornSet()
	if id and set then
		return Pearl.label(set.order, set.looks, Players.LocalPlayer:GetAttribute(Pearl.paintAttribute(id)))
	end
	return Pearl.label(looks.order, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))
end

function PearlPaint.changed(f: () -> ()): RBXScriptConnection
	return Players.LocalPlayer.AttributeChanged:Connect(function(name: string)
		if string.sub(name, 1, #Pearl.ATTRIBUTE) == Pearl.ATTRIBUTE then
			f()
		end
	end)
end

-- Whether any pearl-painted piece is in the world: the chooser shows then.
function PearlPaint.worn(): boolean
	for _, inst in CollectionService:GetTagged(PearlPaint.TAG) do
		if inst:IsDescendantOf(workspace) then
			return true
		end
	end
	return false
end

if RunService:IsStudio() then
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.N then
			PearlPaint.next()
		end
	end)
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
