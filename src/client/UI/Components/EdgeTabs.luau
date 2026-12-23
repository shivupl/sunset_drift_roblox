--!strict
-- Tabs standing out of a panel's edge, as a binder's do (the owner,
-- 2026-12-24, of the dealership's list: "some variant where some
-- filter/sorting can happen in side tabs ... near the top corner of this
-- edge"). Down a PC's panel's left edge, or along the head of a phone's rail.
-- The picked one stands further out than the others and touches the panel.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local EdgeTabs = {}

-- `colour`: its own (a class's), solid when picked and dusked when not;
-- without one it is the dark block, and the primary's when picked. `run`:
-- a metal over the colour. `picture`, or `big` (a short word), over the word.
export type Tab = { id: string, word: string, colour: Color3?, ink: Color3?, run: ColorSequence?, picture: string?, big: string? }
export type Props = {
	edge: "left" | "top",
	-- Where the first tab starts on the panel's edge, reference pixels in the parent.
	x: number, y: number,
	-- A tab's size at rest, and between two.
	w: number, h: number, gap: number,
	touch: boolean,
	-- Its word up the tab, as a book's spine.
	spine: boolean?,
	size: number,
	tabs: { Tab },
	onPick: (id: string) -> (),
}
export type Bar = { root: Frame, pick: (id: string, instant: boolean?) -> () }

-- How much further out the picked one stands, and one under the mouse.
local OUT = 10
local PEEK = 4
-- An unpicked class's colour, this far to the dusk.
local DUSK = 0.3

function EdgeTabs.new(parent: GuiObject, p: Props): Bar
	local left = p.edge == "left"
	local root = Make.frame(parent, "EdgeTabs")
	root.Size = UDim2.fromScale(1, 1)
	local radius = Theme.radius.md
	local shown: { [string]: (picked: boolean, over: boolean, instant: boolean?) -> () } = {}
	local current: string? = nil

	for i, tab in p.tabs do
		local step = (i - 1) * ((if left then p.h else p.w) + p.gap)
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. tab.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.AnchorPoint = if left then Vector2.new(1, 0) else Vector2.new(0, 1)
		b.Position = if left then UDim2.fromOffset(p.x, p.y + step) else UDim2.fromOffset(p.x + step, p.y)
		-- A thumb's height, up from the panel.
		b.Size = if left then UDim2.fromOffset(p.w + OUT, p.h) else UDim2.fromOffset(p.w, math.max(p.h + OUT, if p.touch then Theme.minTarget else 0))
		Make.solid(b)
		b.Parent = root

		-- Cut at the panel's edge, so only the outer corners are round.
		local cut = Make.frame(b, "Cut")
		cut.ClipsDescendants = true
		cut.AnchorPoint = Vector2.new(1, 1)
		cut.Position = UDim2.fromScale(1, 1)
		cut.Size = UDim2.fromOffset(if left then p.w + OUT else p.w, if left then p.h else p.h + OUT)
		local body = Make.frame(cut, "Body")
		body.Size = UDim2.fromOffset(if left then p.w + OUT + radius else p.w, if left then p.h else p.h + OUT + radius)
		local lip = Make.frame(body, "Lip", Theme.color.lip, 0)
		lip.Size = UDim2.fromScale(1, 1)
		Make.corner(lip, radius)
		local face = Make.frame(body, "Face", Theme.color.block, 0)
		face.Size = if left then UDim2.new(1, 0, 1, -3) else UDim2.fromScale(1, 1)
		Make.corner(face, radius)
		local fade = Instance.new("UIGradient")
		fade.Enabled = false
		fade.Parent = face
		local line = Make.stroke(face, Theme.color.line, Theme.stroke.hair, 0.2)

		-- Its words, in the part that shows at rest.
		local inside = Make.frame(body, "Inside")
		inside.Size = UDim2.fromOffset(p.w, if left then p.h - 3 else p.h)
		local word = Make.text(inside, "Word", tab.word, Theme.type.label)
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.TextTruncate = Enum.TextTruncate.None
		word.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = p.size
		cap.MinTextSize = 7
		cap.Parent = word
		local tall = if left then p.h - 3 else p.h
		local big: TextLabel? = nil
		local stacked = tab.picture ~= nil or tab.big ~= nil
		if p.spine then
			word.AnchorPoint = Vector2.new(0.5, 0.5)
			word.Position = UDim2.fromScale(0.5, 0.5)
			word.Rotation = -90
			word.Size = UDim2.fromOffset(tall - 10, p.w)
		elseif stacked then
			local wordH = p.size + 4
			word.AnchorPoint = Vector2.new(0, 1)
			word.Position = UDim2.new(0, 4, 1, -3)
			word.Size = UDim2.new(1, -8, 0, wordH)
			local over = tall - wordH - 6
			if tab.picture then
				local pic = Make.image(inside, "Picture", tab.picture)
				pic.ScaleType = Enum.ScaleType.Fit
				pic.Position = UDim2.fromOffset(5, 4)
				pic.Size = UDim2.new(1, -10, 0, over)
			else
				local t = Make.text(inside, "Big", tab.big or "", Theme.type.hero)
				t.TextXAlignment = Enum.TextXAlignment.Center
				t.TextSize = math.floor(over * 0.95)
				t.Position = UDim2.fromOffset(0, 3)
				t.Size = UDim2.new(1, 0, 0, over)
				big = t
			end
		else
			word.Position = UDim2.fromOffset(6, 0)
			word.Size = UDim2.new(1, -12, 1, 0)
		end

		local primary = Theme.raised.primary
		shown[tab.id] = function(picked: boolean, over: boolean, instant: boolean?)
			local out = if picked then OUT elseif over then PEEK else 0
			local goal = if left then UDim2.fromOffset(OUT - out, 0) else UDim2.fromOffset(0, OUT - out)
			if instant then
				body.Position = goal
			else
				Motion.play(body, Theme.motion.fade, { Position = goal })
			end
			local colour = tab.colour
			local ink = Theme.color.text
			fade.Enabled = false
			if colour then
				local shade = if picked then 0 elseif over then DUSK * 0.6 else DUSK
				local run = tab.run
				if run and picked then
					fade.Color = run
					fade.Rotation = 20
					fade.Enabled = true
					face.BackgroundColor3 = Color3.new(1, 1, 1)
				else
					face.BackgroundColor3 = colour:Lerp(Theme.color.ground, shade)
				end
				lip.BackgroundColor3 = colour:Lerp(Color3.new(0, 0, 0), 0.6)
				if picked then
					ink = tab.ink or ink
				end
			elseif picked then
				fade.Color = ColorSequence.new(primary.top, primary.foot)
				fade.Rotation = primary.turn
				fade.Enabled = true
				face.BackgroundColor3 = Color3.new(1, 1, 1)
				lip.BackgroundColor3 = primary.lip
				ink = primary.ink
			else
				face.BackgroundColor3 = if over then Theme.color.block:Lerp(Theme.color.text, 0.12) else Theme.color.block
				lip.BackgroundColor3 = Theme.color.lip
			end
			line.Enabled = not picked
			if not stacked then
				-- A lone word stays in the middle of what shows.
				local more = if picked then OUT else 0
				inside.Size = UDim2.fromOffset(p.w + (if left then more else 0), tall + (if left then 0 else more))
			end
			word.TextColor3 = ink
			if big then
				big.TextColor3 = ink
			end
		end
		shown[tab.id](false, false, true)
		Hover.watch(b, function(over: boolean)
			shown[tab.id](current == tab.id, over)
		end)
		b.Activated:Connect(function()
			p.onPick(tab.id)
		end)
	end

	return {
		root = root,
		pick = function(id: string, instant: boolean?)
			local was = current
			current = id
			if was and was ~= id and shown[was] then
				shown[was](false, false, instant)
			end
			if shown[id] then
				shown[id](true, false, instant)
			end
		end,
	}
end

return EdgeTabs
