--!strict
-- What the loading screen's looks share (Looks/): the colours, which are the
-- UI's (Shared.UI.Theme may not be here yet), the title's words, and the sums
-- for laying a picture over a screen of any shape.
local Kit = {}

Kit.CREAM = Color3.fromHex("#FFF4E8")
Kit.GOLD = Color3.fromHex("#E8B86D")
Kit.GROUND = Color3.fromHex("#140F18")
Kit.FONT = "rbxasset://fonts/families/RobotoCondensed.json"
-- An image at 1 is never fetched by the engine; this is as good as unseen.
Kit.UNSEEN = 0.999

-- What a look is, for Show.
export type Look = {
	-- Its first picture is here, so there is something to see.
	come: () -> boolean,
	-- All of its pictures are.
	loaded: () -> boolean,
	-- A frame: `shown` is how far it is (0 to 1), `now` the seconds it has been
	-- drawn, `left` and `right` how far a notch reaches in, in pixels.
	step: (size: Vector2, shown: number, now: number, dt: number, left: number, right: number) -> (),
	-- It goes: 0 all there, 1 gone.
	lift: (size: Vector2, gone: number) -> (),
	-- From nothing to all of it once everything is in, s.
	finish: number,
	-- It tells a story of its own length, s, and goes by that while the steps
	-- are behind it; nil goes by the steps alone.
	pace: number?,
}

-- 0 before `a`, 1 after `b`, soft at both ends.
function Kit.ease(a: number, b: number, x: number): number
	local u = math.clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

function Kit.image(parent: Instance, name: string, id: string, z: number): ImageLabel
	local label = Instance.new("ImageLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Image = id
	label.ImageTransparency = Kit.UNSEEN
	label.ScaleType = Enum.ScaleType.Stretch
	label.Size = UDim2.fromScale(1, 1)
	label.ZIndex = z
	label.Parent = parent
	return label
end

-- How much of a picture shows, 0 to 1.
function Kit.show(label: ImageLabel, a: number)
	label.ImageTransparency = math.min(Kit.UNSEEN, 1 - a)
end

function Kit.text(parent: Instance, name: string, text: string, font: Font, color: Color3, z: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = font
	label.Text = text
	label.TextColor3 = color
	label.TextTransparency = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.ZIndex = z
	label.Parent = parent
	return label
end

-- HAJWALA هجولة: the two words, unplaced.
function Kit.title(parent: Instance, z: number): (TextLabel, TextLabel)
	local english = Kit.text(parent, "English", "HAJWALA", Font.new(Kit.FONT, Enum.FontWeight.Heavy, Enum.FontStyle.Italic), Kit.CREAM, z)
	local arabic = Kit.text(parent, "Arabic", "هجولة", Font.new(Kit.FONT, Enum.FontWeight.Bold, Enum.FontStyle.Normal), Kit.GOLD, z)
	return english, arabic
end

return Kit
