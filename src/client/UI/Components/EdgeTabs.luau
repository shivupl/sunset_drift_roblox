--!strict
-- A strip of marks on a panel's edge, one coloured piece sliding between
-- them (the owner, 2026-12-24, of the dealership's list: "some variant where
-- some filter/sorting can happen in side tabs ... near the top corner of this
-- edge", then "way smaller and sleaker", then, of the one they picked: "a more
-- polished and refined version of number 1"). It was a separate box to each
-- mark. Down a PC's panel's left edge, or along the head of a phone's rail.
-- The piece carries the picked one's word, out over the room on a PC and on
-- along the strip on a phone; on a PC the one under the mouse says its own.
-- The strip's ground is the caller's (DealerMenu).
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
-- `colour`: the piece's while this is picked (the cream without one), `ink`
-- what stands on it, `run` a metal over it. `shut`: picked, only its mark.
-- `off`: there is nothing behind it: its mark is dim and it cannot be picked.
export type Tab = { id: string, word: string, mark: Mark, colour: Color3?, ink: Color3?, run: ColorSequence?, shut: boolean?, off: boolean? }
export type Props = {
	edge: "left" | "top",
	-- The first mark's place, reference pixels in the parent, its cell's size,
	-- and the mark's height.
	x: number, y: number, w: number, h: number, mark: number,
	-- How far over a phone's cells (left of them, down an edge) a thumb still
	-- finds them.
	reach: number,
	-- The word's size, and real pixels to a reference one (words are measured).
	size: number, scale: number,
	tabs: { Tab },
	onPick: (id: string) -> (),
}
-- `long`: how far it runs with the longest word open.
export type Bar = { long: number, pick: (id: string, instant: boolean?) -> () }

-- From the word to its piece's end.
local PAD = 9
local WHITE = Color3.new(1, 1, 1)

type Piece = { root: Frame, word: TextLabel, fade: UIGradient }

function EdgeTabs.new(parent: GuiObject, p: Props): Bar
	local left = p.edge == "left"
	local root = Make.frame(parent, "EdgeTabs")
	root.Size = UDim2.fromScale(1, 1)

	local function piece(name: string, z: number): Piece
		local f = Make.frame(root, name, Theme.color.block, 0)
		f.AnchorPoint = Vector2.new(if left then 1 else 0, 0)
		f.ClipsDescendants = true
		f.ZIndex = z
		Make.corner(f, Theme.radius.sm)
		local fade = Instance.new("UIGradient")
		fade.Rotation = 20
		fade.Enabled = false
		fade.Parent = f
		local word = Make.text(f, "Word", "", Theme.type.label, Theme.color.text)
		word.TextSize = p.size
		word.TextTruncate = Enum.TextTruncate.None
		word.TextXAlignment = Enum.TextXAlignment.Left
		return { root = f, word = word, fade = fade }
	end
	local over = piece("Over", 2)
	over.root.Visible = false
	local picked = piece("Picked", 3)

	-- Every word's width, reference pixels.
	local widths: { [string]: number } = {}
	local longest = 0
	picked.word.Size = UDim2.fromOffset(300, p.h)
	for _, tab in p.tabs do
		picked.word.Text = tab.word
		widths[tab.id] = math.ceil(picked.word.TextBounds.X / p.scale) + 1
		if not tab.shut then
			longest = math.max(longest, widths[tab.id] + PAD)
		end
	end

	local current: string? = nil
	local hovered: string? = nil
	type Cell = { box: Frame, hit: TextButton, ink: (Color3?) -> () }
	local cells: { [string]: Cell } = {}

	-- Puts `on` behind the mark at `along`, open to its word or not.
	local function stand(on: Piece, tab: Tab, along: number, open: boolean, instant: boolean)
		local textW = widths[tab.id]
		on.word.Text = tab.word
		on.word.Size = UDim2.fromOffset(textW, p.h)
		on.word.Position = if left then UDim2.new(1, -(p.w + textW - 2), 0, 0) else UDim2.fromOffset(p.w - 3, 0)
		local goal = {
			Position = if left then UDim2.fromOffset(p.x + p.w, p.y + along) else UDim2.fromOffset(p.x + along, p.y),
			Size = UDim2.fromOffset(p.w + (if open then textW + PAD else 0), p.h),
		}
		if instant then
			on.root.Position = goal.Position
			on.root.Size = goal.Size
			on.word.TextTransparency = if open then 0 else 1
		else
			on.word.TextTransparency = 1
			Motion.play(on.root, Theme.motion.panel, goal)
			Motion.play(on.word, Theme.motion.panel, { TextTransparency = if open then 0 else 1 })
		end
	end

	local starts: { [string]: number } = {}
	local function place(instant: boolean)
		local along = 0
		for _, tab in p.tabs do
			local on = tab.id == current
			local c = cells[tab.id]
			starts[tab.id] = along
			local at = if left then UDim2.fromOffset(p.x, p.y + along) else UDim2.fromOffset(p.x + along, p.y)
			local open = on and not tab.shut
			local long = p.w + (if open and not left then widths[tab.id] + PAD else 0)
			c.hit.Position = at - (if left then UDim2.fromOffset(p.reach, 0) else UDim2.fromOffset(0, p.reach))
			c.hit.Size = if left then UDim2.fromOffset(p.w + p.reach, p.h) else UDim2.fromOffset(long, p.h + p.reach)
			if instant or left then
				c.box.Position = at
			else
				Motion.play(c.box, Theme.motion.panel, { Position = at })
			end
			local ink = if tab.colour then tab.ink or Theme.color.text else Theme.raised.light.ink
			c.ink(if on then ink elseif tab.off then Theme.color.line else nil)
			if on then
				stand(picked, tab, along, open, instant)
				local colour = tab.colour or Theme.raised.light.foot
				picked.word.TextColor3 = ink
				picked.fade.Enabled = tab.run ~= nil
				if tab.run then
					picked.fade.Color = tab.run
				end
				local flat = if tab.run then WHITE else colour
				if instant or tab.run then
					picked.root.BackgroundColor3 = flat
				else
					Motion.play(picked.root, Theme.motion.panel, { BackgroundColor3 = flat })
				end
			end
			along += if left then p.h else long
		end
	end
	local function hoverNow()
		local id = hovered
		local show = id ~= nil and id ~= current
		over.root.Visible = show
		if show then
			for _, tab in p.tabs do
				if tab.id == id then
					over.root.BackgroundColor3 = Theme.color.block:Lerp(Theme.color.text, 0.14)
					stand(over, tab, starts[tab.id], true, true)
				end
			end
		end
	end

	for _, tab in p.tabs do
		local box = Make.frame(root, "Mark_" .. tab.id)
		box.Size = UDim2.fromOffset(p.w, p.h)
		box.ZIndex = 4
		local hit = Instance.new("TextButton")
		hit.Name = "Tab_" .. tab.id
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.ZIndex = 5
		Make.solid(hit)
		hit.Parent = root
		cells[tab.id] = { box = box, hit = hit, ink = tab.mark(box, p.mark) }
		Hover.watch(hit, function(on: boolean)
			if on then
				hovered = tab.id
			elseif hovered == tab.id then
				hovered = nil
			end
			hoverNow()
		end)
		hit.Activated:Connect(function()
			if tab.id ~= current and not tab.off then
				p.onPick(tab.id)
			end
		end)
	end

	return {
		long = if left then #p.tabs * p.h else #p.tabs * p.w + longest,
		pick = function(id: string, instant: boolean?)
			local first = current == nil
			current = id
			place(instant == true or first)
			hoverNow()
		end,
	}
end

return EdgeTabs
