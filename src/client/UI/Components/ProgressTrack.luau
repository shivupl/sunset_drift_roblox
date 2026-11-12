--!strict
-- A track of steps toward a prize (docs/ui-direction.md pattern F): a line
-- that fills, a node at each step, and bigger nodes where a medal waits
-- (the daily case's seventh day, a plate tier). Steps done are gold, the
-- one in reach is ringed, the rest are quiet. The fill moves to its new
-- length; it never jumps.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local ProgressTrack = {}

export type Props = {
	width: number,
	steps: number,
	-- Steps that carry a medal, and the colour of each (a tier's, a plate's).
	medals: { [number]: Color3 }?,
	rtl: boolean?,
}
export type Track = {
	root: Frame,
	-- `done` steps are behind the player; `next` is the one in reach (nil:
	-- none, the track is complete or today's is taken).
	set: (done: number, next: number?) -> (),
}

local NODE = 14
local MEDAL = 24
local LINE = 4

function ProgressTrack.new(parent: Instance?, props: Props): Track
	local root = Make.frame(parent, "Track")
	root.Size = UDim2.fromOffset(props.width, MEDAL + 16)
	local y = MEDAL / 2
	local inner = props.width - MEDAL
	local function xOf(step: number): number
		local a = if props.steps > 1 then (step - 1) / (props.steps - 1) else 0
		local x = MEDAL / 2 + inner * a
		return if props.rtl then props.width - x else x
	end

	local rail = Make.frame(root, "Rail", Theme.color.line, 0.2)
	rail.AnchorPoint = Vector2.new(0, 0.5)
	rail.Position = UDim2.fromOffset(MEDAL / 2, y)
	rail.Size = UDim2.fromOffset(inner, LINE)
	Make.corner(rail, Theme.radius.pill)
	local fill = Make.frame(rail, "Fill", Theme.color.gold, 0)
	fill.AnchorPoint = Vector2.new(if props.rtl then 1 else 0, 0)
	fill.Position = UDim2.fromScale(if props.rtl then 1 else 0, 0)
	fill.Size = UDim2.fromScale(0, 1)
	Make.corner(fill, Theme.radius.pill)

	type Node = { dot: Frame, ring: UIStroke, label: TextLabel, medal: Color3? }
	local nodes: { Node } = {}
	for i = 1, props.steps do
		local medal = if props.medals then props.medals[i] else nil
		local size = if medal then MEDAL else NODE
		local dot = Make.frame(root, `Step{i}`, Theme.color.panelHi, 0)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromOffset(xOf(i), y)
		dot.Size = UDim2.fromOffset(size, size)
		-- A medal is a square on its corner; a step is a disc.
		if medal then
			dot.Rotation = 45
			Make.corner(dot, 4)
		else
			Make.corner(dot, Theme.radius.pill)
		end
		local ring = Make.stroke(dot, Theme.color.line, Theme.stroke.picked, 0)
		local label = Make.text(root, `Label{i}`, tostring(i), Theme.type.small, Theme.color.textDim)
		label.AnchorPoint = Vector2.new(0.5, 0)
		label.Position = UDim2.fromOffset(xOf(i), MEDAL + 2)
		label.Size = UDim2.fromOffset(30, 14)
		label.TextXAlignment = Enum.TextXAlignment.Center
		nodes[i] = { dot = dot, ring = ring, label = label, medal = medal }
	end

	return {
		root = root,
		set = function(done: number, next: number?)
			local a = if props.steps > 1 then math.clamp((math.max(done, 1) - 1) / (props.steps - 1), 0, 1) else 0
			Motion.play(fill, Theme.motion.panel, { Size = UDim2.fromScale(if done > 0 then a else 0, 1) })
			for i, n in nodes do
				local isDone = i <= done
				local isNext = i == next
				local lit = n.medal or Theme.color.gold
				n.dot.BackgroundColor3 = if isDone then lit else Theme.color.panelHi
				n.ring.Color = if isNext then Theme.color.text elseif isDone or n.medal then lit else Theme.color.line
				n.label.TextColor3 = if isDone or isNext then Theme.color.text else Theme.color.textDim
			end
		end,
	}
end

return ProgressTrack
