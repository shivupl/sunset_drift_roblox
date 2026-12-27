--!strict
-- The two crossing arrows on MODS' Randomize (the owner, 2026-12-27: "make a
-- randomize button with like a randomize icon like this kind of", with a picture
-- of one). Drawn here in white, once, so it is no upload; tint it with
-- ImageColor3. Units are the drawing's: 748 by 509.
local AssetService = game:GetService("AssetService")

local ShuffleIcon = {}

local W, H = 748, 509
ShuffleIcon.aspect = W / H
-- Pixels across: about twice what it is shown at (a GUI has no mipmaps).
local PX = 128
local HALF = 35 -- of a band's width
local GAP = 18 -- between the band that goes over and the one under it
local TOP, FOOT = 103, H - 103 -- the bands' middles
local R = (FOOT - TOP) / 2
local BEND1, BEND2 = 190, 493 -- where the bends start and end
local HEAD, WING = 548, 115 -- an arrowhead's back, and half its height

-- How far a point is from the band that starts at the top and ends at the foot.
local function band(x: number, y: number): number
	local best = math.huge
	if x <= BEND1 then
		best = math.abs(y - TOP)
	elseif x >= BEND2 then
		best = math.abs(y - FOOT)
	end
	if x >= BEND1 and y <= TOP + R then
		best = math.min(best, math.abs(math.sqrt((x - BEND1) ^ 2 + (y - TOP - R) ^ 2) - R))
	end
	if x <= BEND2 and y >= TOP + R then
		best = math.min(best, math.abs(math.sqrt((x - BEND2) ^ 2 + (y - TOP - R) ^ 2) - R))
	end
	return best
end

-- How far outside an arrowhead with its middle at `at` (negative: inside).
local LONG = W - HEAD
local SLANT = math.sqrt(LONG ^ 2 + WING ^ 2)
local function head(x: number, y: number, at: number): number
	return math.max(HEAD - x, ((x - HEAD) * WING + math.abs(y - at) * LONG - WING * LONG) / SLANT)
end

local image: EditableImage? = nil
local function draw(): EditableImage?
	local w, h = PX, math.round(PX / ShuffleIcon.aspect)
	local made = AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
	if not made then
		return nil -- the device's budget for these is spent
	end
	local unit = W / w
	local pixels = buffer.create(w * h * 4)
	for j = 0, h - 1 do
		for i = 0, w - 1 do
			local x, y = (i + 0.5) * unit, (j + 0.5) * unit
			local over = band(x, y)
			local under = if x <= HEAD then math.max(band(x, H - y) - HALF, HALF + GAP - over) else math.huge
			local d = math.min(if x <= HEAD then over - HALF else math.huge, under, head(x, y, TOP), head(x, y, FOOT))
			local at = (j * w + i) * 4
			buffer.writeu32(pixels, at, 0xFFFFFF)
			buffer.writeu8(pixels, at + 3, math.round(math.clamp(0.5 - d / unit, 0, 1) * 255))
		end
	end
	made:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), pixels)
	return made
end

function ShuffleIcon.new(parent: Instance, height: number): ImageLabel
	local icon = Instance.new("ImageLabel")
	icon.Name = "Shuffle"
	icon.BackgroundTransparency = 1
	icon.BorderSizePixel = 0
	icon.Size = UDim2.fromOffset(math.round(height * ShuffleIcon.aspect), height)
	if not image then
		local ok, made = pcall(draw)
		image = if ok then made else nil
	end
	if image then
		icon.ImageContent = Content.fromObject(image)
	end
	icon.Parent = parent
	return icon
end

return ShuffleIcon
