--!strict
-- A car's card in the car menu's strip as concept cars_C drew it (the
-- owner's earlier pick; the menu's card is Components/CarCard now, and this
-- one stays with UI/Screens/CarsStage behind CarsLook = "stage"): its name
-- along the top, a tick in the corner when it is yours, its picture, and in
-- the bottom corner its price in gold or IN USE. The picked card wears a
-- gold outline on a warmer ground, with a gold bar under it. It does not
-- listen for taps itself: the screen that owns the strip tracks the finger
-- (`press`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local CarCard = {}

-- What the bottom corner says: a cash price, IN USE (the car you are in),
-- or nothing (owned: the tick says it).
export type WordKind = "price" | "use" | "none"
export type State = {
	picked: boolean,
	word: string,
	wordKind: WordKind,
	owned: boolean,
	starred: boolean?,
}
export type Props = {
	width: number,
	height: number,
	name: string,
	-- Its photo; without one, a block of its paint.
	image: string?,
	paint: Color3?,
	rtl: boolean?,
}
export type Card = {
	root: Frame,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	pop: () -> (),
	focus: (on: boolean) -> (),
}

-- The card measured off the concept (cars_C: a card 250 x 170), as shares
-- of its height.
local K = {
	pad = 12 / 170,
	name = 27 / 170, -- the name's size
	tick = 26 / 170,
	photoY = 0.54, -- the photo's middle
	photoH = 0.56,
	word = 28 / 170, -- the price's size
	wordY = 142 / 170, -- its middle
}
-- The picked card's ground: the card's own, warmed a step toward the gold
-- of its outline (the concept's picked card is a brown-violet).
local PICKED_WARMTH = 0.14

function CarCard.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local rtl = props.rtl == true
	local near = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local far = if rtl then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
	local function px(share: number): number
		return math.floor(h * share + 0.5)
	end
	local pad = px(K.pad)

	local root = Make.frame(parent, "CarCard", Theme.color.panelHi, 0)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	Make.corner(root, Theme.radius.md)
	local edge = Make.stroke(root, Theme.color.line, Theme.stroke.hair, 0.2)
	local scale = Make.scale(root)

	local photoH = px(K.photoH)
	if props.image then
		local photo = Make.image(root, "Photo", props.image)
		photo.ScaleType = Enum.ScaleType.Fit
		photo.AnchorPoint = Vector2.new(0.5, 0.5)
		photo.Position = UDim2.new(0.5, 0, 0, px(K.photoY))
		photo.Size = UDim2.fromOffset(w - 2 * pad, photoH)
	else
		local block = Make.frame(root, "Paint", props.paint or Theme.color.line, 0)
		block.AnchorPoint = Vector2.new(0.5, 0.5)
		block.Position = UDim2.new(0.5, 0, 0, px(K.photoY))
		block.Size = UDim2.fromOffset(math.floor(w * 0.5), math.floor(photoH * 0.5))
		Make.corner(block, Theme.radius.sm)
	end

	local tickS = math.max(12, px(K.tick))
	local nameS = math.max(12, px(K.name))
	local name = Make.text(root, "Name", props.name, Theme.type.title)
	name.Position = UDim2.fromOffset(pad, pad - 3)
	name.TextXAlignment = near
	-- A long name (Krown Vik Fleet) shrinks to its room rather than being
	-- cut; the room is what the corner's marks leave (paint).
	name.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = nameS
	cap.MinTextSize = 9
	cap.Parent = name

	-- The corner: the tick when it is yours, the star when you starred it.
	local marks = Make.frame(root, "Marks")
	marks.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	marks.Position = UDim2.new(if rtl then 0 else 1, if rtl then pad - 2 else -(pad - 2), 0, pad - 4)
	marks.AutomaticSize = Enum.AutomaticSize.X
	marks.Size = UDim2.fromOffset(0, tickS + 4)
	local row = Make.list(marks, false, 2, not rtl)
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	local star = Make.text(marks, "Star", "★", Theme.type.title, Theme.color.gold)
	star.LayoutOrder = 1
	star.TextSize = math.floor(tickS * 0.85)
	star.Size = UDim2.fromOffset(tickS, tickS + 4)
	star.TextXAlignment = Enum.TextXAlignment.Center
	local tick = Make.text(marks, "Tick", "✓", Theme.type.title, Theme.color.owned)
	tick.LayoutOrder = 2
	tick.TextSize = tickS
	tick.Size = UDim2.fromOffset(tickS, tickS + 4)
	tick.TextXAlignment = Enum.TextXAlignment.Center

	local wordS = math.max(12, px(K.word))
	local word = Make.text(root, "Word", "", Theme.type.numberBig, Theme.color.gold)
	word.AnchorPoint = Vector2.new(0, 0.5)
	word.Position = UDim2.fromOffset(pad, px(K.wordY))
	word.Size = UDim2.fromOffset(w - 2 * pad, wordS + 4)
	word.TextXAlignment = far
	word.TextTruncate = Enum.TextTruncate.None

	-- The gold bar under the picked card (the strip leaves room for it).
	local mark = Make.frame(root, "Mark", Theme.color.gold, 0)
	mark.Position = UDim2.fromOffset(0, h + 5)
	mark.Size = UDim2.fromOffset(w, 3)
	Make.corner(mark, Theme.radius.pill)
	mark.Visible = false

	local focused = false
	local last: State? = nil
	local function paint()
		local s = last
		if not s then
			return
		end
		local picked = s.picked
		root.BackgroundColor3 = if picked then Theme.color.panelHi:Lerp(Theme.color.gold, PICKED_WARMTH) else Theme.color.panelHi
		edge.Color = if focused then Theme.color.text elseif picked then Theme.color.gold else Theme.color.line
		edge.Thickness = if picked or focused then Theme.stroke.picked else Theme.stroke.hair
		edge.Transparency = if picked or focused then 0 else 0.2
		mark.Visible = picked
		tick.Visible = s.owned
		star.Visible = s.starred == true
		local marksW = (if s.owned then tickS + 2 else 0) + (if s.starred then tickS + 2 else 0)
		name.Size = UDim2.fromOffset(w - 2 * pad - marksW, nameS + 4)
		name.Position = UDim2.fromOffset(if rtl then pad + marksW else pad, pad - 3)
		word.Visible = s.wordKind ~= "none"
		word.Text = s.word
		-- A price is the big gold numeral; IN USE is quieter, in the text's
		-- own colour.
		word.TextSize = if s.wordKind == "price" then wordS else math.max(11, math.floor(wordS * 0.78))
		word.TextColor3 = if s.wordKind == "price" then Theme.color.gold else Theme.color.text
	end

	return {
		root = root,
		set = function(s: State)
			last = s
			paint()
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			scale.Scale = Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return CarCard
