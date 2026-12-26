--!strict
-- MODS, WALKAROUND (the owner, 2026-12-27: "swirl around the car and select
-- section by section what to remove etc? like 3d"): no panel. The car has the
-- whole room; every place on it that can change wears a tag, and the car is
-- turned with a finger or the arrows. A tag brings the camera there and the
-- place's own parts wear tags; a switch goes on or off at a tap of its tag,
-- anything else puts its choices along the foot.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local ModsFoot = require(script.Parent:WaitForChild("ModsFoot"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsWalk = {}

-- Drawing pixels. A tag is `tagH` high in a finger's `hit`, `out` from its
-- part (away from the car's middle), `gap` clear of the next, and follows the
-- car with the time constant `follow` (seconds). `lift`: the car up the screen
-- by this share of it, off the foot; `near`: closer than the panel's page has
-- it, the room being the car's alone.
local M = {
	tagH = 30, hit = 44, out = 50, gap = 4, follow = 0.07, dot = 8, line = 1.5,
	lift = 0.05, near = 0.76, start = ModsFoot.start,
}

type Tag = {
	button: TextButton, block: Frame, name: TextLabel, state: TextLabel, dot: Frame, line: Frame,
	spot: CarMods.Spot, at: Vector2?, tone: (picked: boolean, changed: boolean) -> (),
}

-- Whether a spot is on the side of the car the eye is on.
local function facing(spot: CarMods.Spot, deg: number): boolean
	if spot.near or math.abs(spot.box.z) < 0.6 then
		return true
	end
	return math.cos(math.rad(deg)) * math.sign(spot.box.z) > -0.1
end

function ModsWalk.build(area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods): ModsKit.Layer
	local root = Make.frame(area.root, "ModsWalk")
	root.Size = UDim2.fromScale(1, 1)
	local lines = Make.frame(root, "Lines")
	lines.Size = UDim2.fromScale(1, 1)
	local zones = CarMods.zones(mods.carId)
	local open: CarMods.Zone? = nil
	local part: string? = nil
	local tags: { Tag } = {}
	local paints: { () -> () } = {}
	local foot = ModsFoot.new(root, area, ctx, mods)
	local show: (zone: CarMods.Zone?) -> ()
	local pickPart: (slot: string) -> ()

	mods.room(ModsKit.offset(area, area.left, area.right), M.lift, M.near)
	mods.park(M.start)

	local function tag(id: string, text: string, spot: CarMods.Spot, onTap: () -> ()): Tag
		local b = ModsMenu.button(root, "Tag_" .. id)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.AutomaticSize = Enum.AutomaticSize.X
		b.Size = UDim2.fromOffset(0, M.hit)
		b.Visible = false
		b.ZIndex = 3
		local block = Make.frame(b, "Block", Theme.color.block, 0)
		block.AnchorPoint = Vector2.new(0, 0.5)
		block.Position = UDim2.fromScale(0, 0.5)
		block.AutomaticSize = Enum.AutomaticSize.X
		block.Size = UDim2.fromOffset(0, M.tagH)
		block.ZIndex = 3
		Make.corner(block, Theme.radius.sm)
		local edge = Make.stroke(block, Theme.color.line, 1, 0)
		Make.pad(block, 0, 10, 0, 10)
		Make.list(block, false, 7)
		local function word(name: string, order: number, color: Color3): TextLabel
			local l = Make.text(block, name, "", Theme.type.label, color)
			l.TextSize = area.letters - 2
			l.LayoutOrder = order
			l.AutomaticSize = Enum.AutomaticSize.X
			l.Size = UDim2.fromScale(0, 1)
			l.TextTruncate = Enum.TextTruncate.None
			l.ZIndex = 3
			return l
		end
		local name = word("Name", 1, Theme.color.text)
		name.Text = string.upper(text)
		local state = word("State", 2, Theme.color.gold)
		local line = Make.frame(lines, "Line_" .. id, Theme.color.text, 0.25)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Visible = false
		local dot = Make.frame(lines, "Dot_" .. id, Theme.color.text, 0)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Size = UDim2.fromOffset(M.dot, M.dot)
		dot.Visible = false
		Make.corner(dot, Theme.radius.pill)
		ctx.tap(b, nil, onTap, ModsMenu.press(b))
		local t: Tag = {
			button = b, block = block, name = name, state = state, dot = dot, line = line, spot = spot, at = nil,
			tone = function(picked: boolean, changed: boolean)
				block.BackgroundColor3 = if picked then Theme.color.text else Theme.color.block
				name.TextColor3 = if picked then Theme.color.ink else Theme.color.text
				state.TextColor3 = if picked then Theme.raised.primary.lip else Theme.color.gold
				state.Visible = state.Text ~= ""
				edge.Color = if changed then Theme.color.gold else Theme.color.line
				dot.BackgroundColor3 = if changed then Theme.color.gold else Theme.color.text
			end,
		}
		table.insert(tags, t)
		return t
	end

	local function openFoot(zone: CarMods.Zone, slot: string?)
		foot.place({
			name = ModsKit.name(zone),
			slots = if slot then { slot } else {},
			cards = zone.cards,
			back = function()
				show(nil)
			end,
		})
	end

	local function clear()
		for _, t in tags do
			t.button:Destroy()
			t.line:Destroy()
			t.dot:Destroy()
		end
		table.clear(tags)
		table.clear(paints)
	end

	local function paint()
		for _, p in paints do
			p()
		end
		foot.paint()
	end

	function pickPart(slot: string)
		local zone = open
		if zone then
			part = slot
			openFoot(zone, slot)
			paint()
		end
	end

	function show(zone: CarMods.Zone?)
		local was = open
		clear()
		open, part = zone, nil
		if not zone then
			for _, z in zones do
				local spot = z.at
				if spot then
					local t = tag(z.id, ModsKit.name(z), spot, function()
						show(z)
					end)
					table.insert(paints, function()
						local n = ModsKit.count(z, mods.choices())
						t.state.Text = if n > 0 then tostring(n) else ""
						t.tone(false, n > 0)
					end)
				end
			end
			foot.whole(function()
				show(zones[1])
			end)
			if was then
				-- Out again, on the side it was looked at from.
				local sh = GarageConfig.shots[was.shot]
				mods.shot(GarageConfig.FULL)
				mods.park(if sh then sh.faceDeg else nil)
			end
			paint()
			return
		end
		mods.shot(zone.shot)
		for _, slot in zone.slots do
			local row, spot = CarMods.row(mods.carId, slot), CarMods.spot(mods.carId, slot)
			if row and spot then
				local t = tag(slot, row.name, spot, function()
					pickPart(slot)
					local turn = row.switch
					local choices = mods.choices()
					if turn and not CarMods.stopped(row, choices) then
						mods.set(row, if choices[slot] == turn then CarMods.STOCK else turn)
					end
				end)
				table.insert(paints, function()
					local choices = mods.choices()
					local changed = choices[slot] ~= nil
					t.state.Text = if changed or row.switch then ModsKit.word(row, choices) else ""
					t.tone(part == slot, changed)
					t.name.TextTransparency = if CarMods.stopped(row, choices) then 0.5 else 0
				end)
			end
		end
		part = zone.slots[1]
		openFoot(zone, part)
		paint()
	end

	-- The tags after the car, every frame.
	local function lay(dt: number)
		local origin = root.AbsolutePosition
		local k = root.AbsoluteSize.X / math.max(area.room.X, 1)
		local mid, deg = mods.middle(), mods.facing()
		if k <= 0 or not mid or not deg then
			return
		end
		local centre = (mid - origin) / k
		local footY = area.foot - foot.height() - 6
		type Placed = { tag: Tag, to: Vector2, want: Vector2, half: number }
		local placed: { Placed } = {}
		for _, t in tags do
			local p = if facing(t.spot, deg) then mods.at(t.spot) else nil
			local to = if p then (p - origin) / k else nil
			local on = to ~= nil and to.X > area.left and to.X < area.right and to.Y > area.top and to.Y < footY
			t.button.Visible, t.line.Visible, t.dot.Visible = on, on, on
			if on and to then
				local away = to - centre
				-- (Up rather than down: the foot is there.)
				away = Vector2.new(away.X, away.Y - 30)
				local dir = if away.Magnitude > 1 then away.Unit else Vector2.new(0, -1)
				local half = t.button.AbsoluteSize.X / k / 2
				table.insert(placed, { tag = t, to = to, want = to + dir * M.out + Vector2.new(dir.X * half, 0), half = half })
			else
				t.at = nil
			end
		end
		local tall = M.tagH + M.gap
		for _ = 1, 4 do
			for i = 1, #placed do
				for j = i + 1, #placed do
					local a, b = placed[i], placed[j]
					local dy = b.want.Y - a.want.Y
					if math.abs(a.want.X - b.want.X) < a.half + b.half + M.gap and math.abs(dy) < tall then
						local push = (tall - math.abs(dy)) / 2 * (if dy >= 0 then 1 else -1)
						a.want -= Vector2.new(0, push)
						b.want += Vector2.new(0, push)
					end
				end
			end
			for _, p in placed do
				p.want = Vector2.new(
					math.clamp(p.want.X, area.left + p.half, math.max(area.right - p.half, area.left + p.half)),
					math.clamp(p.want.Y, area.top + 44, footY - M.tagH / 2)
				)
			end
		end
		local ease = 1 - math.exp(-dt / M.follow)
		for _, p in placed do
			local t = p.tag
			local at = if t.at then t.at:Lerp(p.want, ease) else p.want
			t.at = at
			t.button.Position = UDim2.fromOffset(at.X, at.Y)
			local run = p.to - at
			t.line.Position = UDim2.fromOffset((at.X + p.to.X) / 2, (at.Y + p.to.Y) / 2)
			t.line.Size = UDim2.fromOffset(run.Magnitude, M.line)
			t.line.Rotation = math.deg(math.atan2(run.Y, run.X))
			t.dot.Position = UDim2.fromOffset(p.to.X, p.to.Y)
		end
	end
	show(nil)
	local stepping = RunService.RenderStepped:Connect(lay)

	return {
		paint = paint,
		destroy = function()
			stepping:Disconnect()
			root:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsWalk
