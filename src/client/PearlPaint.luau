--!strict
-- The Pearl finish on screen (Shared.Pearl; CosmeticsConfig.render.pearl).
-- CarCosmetics marks each pearl-painted piece with the tag below, the
-- paint's colour, the body's middle and the car's length; this repaints
-- every marked piece in the world for where the camera is, a few times a
-- second. Every piece of a car carries the same middle and length, so they
-- all take the same colour: the body shifts as a whole (the owner,
-- 2026-12-18: "make sure it applies to car body as a whole and not just
-- individual panels"). The marks are a tag and attributes, held in the
-- piece's own space, so a copy of the piece keeps them wherever it is put:
-- the kit car wears clones of our car's body (client KitCar), and they pearl
-- with no word from here. A piece outside the world (a ViewportFrame's car)
-- is left at the paint's own colour: its camera is not ours.
local CollectionService = game:GetService("CollectionService")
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
PearlPaint.SHELL = "PearlShell" -- the sheen shells' name, and their tag

-- The numbers in use: the main pearl, or the side variant the owner is
-- looking at (CosmeticsConfig.render.pearlLooks; the LocalPlayer attribute
-- PearlLook, cycled in Studio with N).
local looks = CosmeticsConfig.render.pearlLooks
local cfg: Pearl.Config = Pearl.look(CosmeticsConfig.render.pearl, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))

-- The step last drawn on each piece: a piece is repainted only when its
-- step changes.
local drawn: { [BasePart]: number } = {}

-- Marks a piece as pearl-painted in `base`, on a body whose middle is at
-- `middle` and whose length runs `along` (world space, now).
function PearlPaint.mark(part: BasePart, base: Color3, middle: Vector3, along: Vector3)
	part:SetAttribute(PearlPaint.BASE, base)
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
	end
	drawn[part] = nil
end

-- The sheen shell over one painted piece: the piece's own shape, a hair
-- larger, in ForceField, which the engine draws brighter toward a surface's
-- edges. It rides on the piece and sits beside it in the body, so whatever
-- copies the body's pieces (KitCar) copies it too.
function PearlPaint.shell(part: BasePart, base: Color3): BasePart
	local shell = part:Clone()
	for _, child in shell:GetChildren() do
		child:Destroy()
	end
	for name in shell:GetAttributes() do
		shell:SetAttribute(name, nil)
	end
	for _, tag in CollectionService:GetTags(shell) do
		CollectionService:RemoveTag(shell, tag)
	end
	shell.Name = PearlPaint.SHELL
	shell:SetAttribute(PearlPaint.BASE, base) -- for a change of look
	CollectionService:AddTag(shell, PearlPaint.SHELL)
	shell.Material = Enum.Material.ForceField
	if shell:IsA("MeshPart") then
		shell.TextureID = "" -- a texture would be drawn as the field's pattern
	end
	shell.Color = Pearl.rim(base, cfg)
	shell.Transparency = cfg.rimTransparency
	shell.Reflectance = 0
	shell.Size = part.Size * cfg.rimScale
	shell.CFrame = part.CFrame
	shell.Anchored = false
	shell.Massless = true
	shell.CanCollide = false
	shell.CanQuery = false
	shell.CanTouch = false
	shell.CastShadow = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part
	weld.Part1 = shell
	weld.Parent = shell
	shell.Parent = part.Parent
	return shell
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
		local middle = inst:GetAttribute(PearlPaint.MIDDLE)
		local along = inst:GetAttribute(PearlPaint.ALONG)
		if typeof(base) ~= "Color3" or typeof(middle) ~= "Vector3" or typeof(along) ~= "Vector3" then
			continue
		end
		local frame = inst.CFrame
		local facing = Pearl.facing(eye - frame:PointToWorldSpace(middle), frame:VectorToWorldSpace(along))
		local step = math.floor(facing * cfg.steps + 0.5)
		if drawn[inst] ~= step then
			drawn[inst] = step
			inst.Color = Pearl.flop(base, step / cfg.steps, cfg)
		end
	end
end

-- A change of look: every body is drawn again and every shell re-dressed,
-- the kit car's copies with them.
Players.LocalPlayer:GetAttributeChangedSignal(Pearl.ATTRIBUTE):Connect(function()
	cfg = Pearl.look(CosmeticsConfig.render.pearl, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))
	table.clear(drawn)
	for _, shell in CollectionService:GetTagged(PearlPaint.SHELL) do
		local base = shell:GetAttribute(PearlPaint.BASE)
		if shell:IsA("BasePart") and typeof(base) == "Color3" then
			shell.Color = Pearl.rim(base, cfg)
			shell.Transparency = cfg.rimTransparency
		end
	end
end)

-- The owner's chooser (client PearlChip's button; N in Studio): the next
-- look, and what the button reads.
function PearlPaint.next()
	local player = Players.LocalPlayer
	player:SetAttribute(Pearl.ATTRIBUTE, Pearl.after(looks.order, player:GetAttribute(Pearl.ATTRIBUTE)))
end

function PearlPaint.label(): string
	return Pearl.label(looks.order, looks.looks, Players.LocalPlayer:GetAttribute(Pearl.ATTRIBUTE))
end

function PearlPaint.changed(f: () -> ()): RBXScriptConnection
	return Players.LocalPlayer:GetAttributeChangedSignal(Pearl.ATTRIBUTE):Connect(f)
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
