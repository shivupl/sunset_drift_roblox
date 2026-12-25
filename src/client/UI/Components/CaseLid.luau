--!strict
-- The daily case on TODAY, alive (the owner, 2026-12-25, of three looks with
-- cards running over it: "the store preview of the case should not have that
-- wheel just the case like it was before but just make the animation etc
-- better"). The painted toolbox a finger open: the body stands still and the
-- lid breathes on its hinge, letting the gold light inside out and nearly
-- shutting on it again.
--
-- In layers drawn beforehand (tools/concepts/case_store_cut.py), each whole:
-- the body with the gold inside behind it, the lid, the light out of the gap.
-- (Cut in the game into 130 upright strips of one 512 px picture for a day:
-- "it looks really bad an pixelated now". The strips' steps showed along the
-- seam, the group turned them soft, and a GUI picture has no mipmaps, so one
-- shrunk more than about twice stair-steps: hence two sheets, by size.)
--
-- The light round it (Shine.halo) breathes on the same beat, so lid and light
-- read as one thing. Under Reduce Motion the lid stands still, half open.

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))

local CaseLid = {}

-- A sheet is 2 x 2 cells of the same view, clear pixels between them.
type Sheet = { image: string, cell: Vector2, step: Vector2 }
local CELL = { base = Vector2.new(0, 0), lid = Vector2.new(1, 0), bloom = Vector2.new(0, 1), shut = Vector2.new(1, 1) }
-- The widest box the small sheet is for, in the screen's own units (a phone
-- and a Mac draw two or three pixels to each).
local SMALL_TO = 300
-- Shares of a cell: the box in it, and the hinge the lid turns about (the
-- seam's end at the back).
local BOX = Rect.new(0.03, 0.0351, 0.9709, 0.9649)
local HINGE = Vector2.new(0.9632, 0.4161)
-- How far the lid stands open (degrees) at the breath's top and at its foot.
-- (More than the top and the gold behind it runs out: OPEN in the tool.)
CaseLid.OPEN = 3.2
CaseLid.SHUT = 0.3
-- How see-through the light out of the gap is, at the same two.
local BLOOM = { open = 0, shut = 0.6 }
-- Seconds a half breath: Shine.halo's own.
CaseLid.BEAT = 1.4

local function sheetFor(w: number): Sheet
	return if w <= SMALL_TO then Make.art.caseStoreSmall else Make.art.caseStoreLarge
end

-- One cell, `size` large.
local function piece(parent: GuiObject, name: string, sheet: Sheet, cell: Vector2, size: Vector2): ImageLabel
	local i = Make.image(parent, name, sheet.image)
	i.ImageRectOffset = cell * sheet.step
	i.ImageRectSize = sheet.cell
	i.Size = UDim2.fromOffset(size.X, size.Y)
	return i
end

-- Where a cell goes so that the box in it is `w` wide from the parent's left,
-- its top at the parent's. (Whole pixels, so the layers lie on each other.)
local function cellAt(w: number, sheet: Sheet): (Vector2, Vector2)
	local wide = math.floor(w / BOX.Width + 0.5)
	local size = Vector2.new(wide, math.floor(wide * sheet.cell.Y / sheet.cell.X + 0.5))
	return size, Vector2.new(-math.floor(size.X * BOX.Min.X + 0.5), -math.floor(size.Y * BOX.Min.Y + 0.5))
end

-- The box a finger open, breathing, `w` wide in `parent`.
function CaseLid.new(parent: GuiObject, w: number)
	local sheet = sheetFor(w)
	if sheet.image == "" then
		-- (Until the sheets are uploaded: the one picture whole, its lid still.)
		Make.image(parent, "Whole", Make.art.toolboxAjar).Size = UDim2.fromScale(1, 1)
		return
	end
	local size, at = cellAt(w, sheet)
	local hx, hy = math.floor(size.X * HINGE.X + 0.5), math.floor(size.Y * HINGE.Y + 0.5)

	local base = piece(parent, "Base", sheet, CELL.base, size)
	base.Position = UDim2.fromOffset(at.X, at.Y)
	base.ZIndex = 1
	local hinge = Shine.point(parent, "Hinge", at.X + hx, at.Y + hy)
	hinge.ZIndex = 2
	piece(hinge, "Lid", sheet, CELL.lid, size).Position = UDim2.fromOffset(-hx, -hy)
	local bloom = piece(parent, "Bloom", sheet, CELL.bloom, size)
	bloom.Position = base.Position
	bloom.ZIndex = 3

	-- (It starts at the top of the breath, as the halo does.)
	if Motion.calm() then
		hinge.Rotation = (CaseLid.OPEN + CaseLid.SHUT) / 2
		bloom.ImageTransparency = (BLOOM.open + BLOOM.shut) / 2
	else
		hinge.Rotation = CaseLid.OPEN
		bloom.ImageTransparency = BLOOM.open
	end
	Shine.sway(hinge, CaseLid.BEAT, { Rotation = CaseLid.SHUT })
	Shine.sway(bloom, CaseLid.BEAT, { ImageTransparency = BLOOM.shut })
end

-- The box shut, once today's is opened, its body where the open one's is.
function CaseLid.shut(parent: GuiObject, w: number): ImageLabel
	local sheet = sheetFor(w)
	if sheet.image == "" then
		local whole = Make.image(parent, "Shut", Make.art.toolbox)
		whole.Size = UDim2.fromScale(1, 1)
		return whole
	end
	local size, at = cellAt(w, sheet)
	local i = piece(parent, "Shut", sheet, CELL.shut, size)
	i.Position = UDim2.fromOffset(at.X, at.Y)
	return i
end

return CaseLid
