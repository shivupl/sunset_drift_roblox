--!strict
-- Small tabs on a panel's edge (the owner, 2026-12-24, of the dealership's
-- list: "some variant where some filter/sorting can happen in side tabs ...
-- near the top corner of this edge"; then, of the first ones, blocks of 96 x
-- 40 with their words always out: "the tabs - make way smaller and sleaker
-- and smarter design"). Down a PC's panel's left edge, or along the head of a
-- phone's rail. Each is only its mark; the picked one, and on a PC the one
-- under the mouse, opens to say its word.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local EdgeTabs = {}

-- Draws a mark in the middle of `box`, `n` high; answers with what paints it:
-- in `ink` while its tab is picked, in its own colour (nil) while not.
export type Mark = (box: Frame, n: number) -> (ink: Color3?) -> ()
-- `colour`: the tab's own when picked (a class's; the cream without one), and
-- `ink` what stands on it. `run`: a metal over the colour.
export type Tab = { id: string, word: string, mark: Mark, colour: Color3?, ink: Color3?, run: ColorSequence? }
export type Props = {
	edge: "left" | "top",
	-- Where the first tab starts on the panel's edge, reference pixels in the parent.
	x: number, y: number,
	-- A closed tab's size, between two, and its mark's height.
	w: number, h: number, gap: number, mark: number,
	touch: boolean,
	-- The word's size, and real pixels to a reference one (words are measured).
	size: number, scale: number,
	tabs: { Tab },
	onPick: (id: string) -> (),
}
-- `long`: how far they run along the edge with the longest word open.
export type Bar = { root: Frame, long: number, pick: (id: string, instant: boolean?) -> () }

-- From the word to its tab's end.
local PAD = 8

function EdgeTabs.new(parent: GuiObject, p: Props): Bar
	local left = p.edge == "left"
	local root = Make.frame(parent, "EdgeTabs")
	root.Size = UDim2.fromScale(1, 1)
	local radius = Theme.radius.sm
	type Drawn = { b: TextButton, word: TextLabel, wide: number, paint: (picked: boolean, over: boolean) -> () }
	local drawn: { [string]: Drawn } = {}
	local current: string? = nil
	local hovered: string? = nil
	-- A thumb's height, up from the panel.
	local reach = if left then p.h else math.max(p.h, if p.touch then Theme.minTarget else 0)

	-- Every tab where it stands now, open or closed.
	local function place(instant: boolean?)
		local along = 0
		for i, tab in p.tabs do
			local d = drawn[tab.id]
			local open = tab.id == current or tab.id == hovered
			local w = if open then d.wide else p.w
			local goal = {
				Position = if left then UDim2.fromOffset(p.x, p.y + (i - 1) * (p.h + p.gap)) else UDim2.fromOffset(p.x + along, p.y),
				Size = UDim2.fromOffset(w, reach),
			}
			if instant then
				d.b.Position = goal.Position
				d.b.Size = goal.Size
				d.word.TextTransparency = if open then 0 else 1
			else
				Motion.play(d.b, Theme.motion.panel, goal)
				Motion.play(d.word, Theme.motion.panel, { TextTransparency = if open then 0 else 1 })
			end
			along += w + p.gap
			d.paint(tab.id == current, tab.id == hovered)
		end
	end

	local closed, longest = 0, 0
	for _, tab in p.tabs do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. tab.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.AnchorPoint = if left then Vector2.new(1, 0) else Vector2.new(0, 1)
		Make.solid(b)
		b.Parent = root

		-- Cut at the panel's edge, so only the outer corners are round, and
		-- where it is closed, so its word is out of sight.
		local cut = Make.frame(b, "Cut")
		cut.ClipsDescendants = true
		cut.AnchorPoint = Vector2.new(0, 1)
		cut.Position = UDim2.fromScale(0, 1)
		cut.Size = UDim2.new(1, 0, 0, p.h)
		local face = Make.frame(cut, "Face", Theme.color.block, 0)
		face.Size = if left then UDim2.new(1, radius, 1, 0) else UDim2.new(1, 0, 1, radius)
		Make.corner(face, radius)
		local fade = Instance.new("UIGradient")
		fade.Enabled = false
		fade.Rotation = 20
		if tab.run then
			fade.Color = tab.run
		end
		fade.Parent = face

		-- The mark stays where it is as the tab opens: by a PC's panel, at a
		-- phone's tab's start.
		local box = Make.frame(cut, "Mark")
		box.AnchorPoint = Vector2.new(if left then 1 else 0, 0)
		box.Position = UDim2.fromScale(if left then 1 else 0, 0)
		box.Size = UDim2.fromOffset(p.w, p.h)
		local ink = tab.mark(box, p.mark)

		local word = Make.text(cut, "Word", tab.word, Theme.type.label, Theme.color.text)
		word.TextSize = p.size
		word.TextTruncate = Enum.TextTruncate.None
		word.Size = UDim2.fromOffset(200, p.h)
		local textW = math.ceil(word.TextBounds.X / p.scale) + 1
		local wide = p.w + textW + PAD
		word.Size = UDim2.fromOffset(textW, p.h)
		word.Position = if left then UDim2.new(1, -(p.w + textW), 0, 0) else UDim2.fromOffset(p.w - 2, 0)

		drawn[tab.id] = {
			b = b,
			word = word, -- faded out closed: a phone's showed a sliver of its first letter
			wide = wide,
			paint = function(picked: boolean, over: boolean)
				local colour = tab.colour or Theme.raised.light.foot
				local on = if tab.colour then tab.ink or Theme.color.text else Theme.raised.light.ink
				fade.Enabled = picked and tab.run ~= nil
				face.BackgroundColor3 = if picked then (if tab.run then Color3.new(1, 1, 1) else colour) elseif over then Theme.color.block:Lerp(Theme.color.text, 0.12) else Theme.color.block
				word.TextColor3 = if picked then on else Theme.color.text
				ink(if picked then on else nil)
			end,
		}
		closed += p.w + p.gap
		longest = math.max(longest, wide - p.w)
		Hover.watch(b, function(over: boolean)
			if over then
				hovered = tab.id
			elseif hovered == tab.id then
				hovered = nil
			end
			place()
		end)
		b.Activated:Connect(function()
			p.onPick(tab.id)
		end)
	end
	place(true)

	return {
		root = root,
		long = if left then #p.tabs * (p.h + p.gap) - p.gap else closed - p.gap + longest,
		pick = function(id: string, instant: boolean?)
			current = id
			place(instant)
		end,
	}
end

return EdgeTabs
