--!strict
-- MODS, ON CAR: the car is the menu. The section's three words stand under
-- it and nothing else. In Body the panel under the pointer lights; a tap takes
-- it off or puts it back, and its other choices come up on the car's empty side.
-- Stance is its slider over the words; Extra's four are words in a line.
local UI = script.Parent.Parent
local Client = UI.Parent
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local Make = require(UI:WaitForChild("Make"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsCar = {}

-- Drawing pixels: the sections' words, the card by the car, Extra's words (a lone
-- switch's `wider`, for the switch), the stance's slider. `lift`, `near`: as ModsDock's.
-- `face`: the side the car comes in on, a shot's faceDeg.
local M = { tabs = 300, card = 236, chip = 40, wider = 40, slider = 400, lift = 0.05, near = 0.7, face = 35 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsCar.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local root = Make.frame(area.root, "ModsCar")
	root.Size = UDim2.fromScale(1, 1)
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local room = area.right - area.deck
	local middle = math.floor((area.deck + area.right) / 2)
	mods.room(((area.left + area.right) / 2 - area.room.X / 2) / area.room.X, M.lift, M.near)
	mods.park(M.face)

	local touch: ModsTouch.Touch
	local paint: () -> ()
	local paints: { () -> () } = {}
	local over: GuiObject? = nil -- the section's own line over the words

	----------------------------------------------------------------
	-- The card by the car.
	----------------------------------------------------------------
	type Card = { frame: Frame, item: ModsSet.Item, paint: () -> () }
	local card: Card? = nil
	local function close()
		local c = card
		card = nil
		if c then
			c.frame:Destroy()
		end
	end
	-- `at`: where, in drawing pixels. `up`: it stands on that point; else it is
	-- level with it at the far side, off the part that was just tapped.
	local function openCard(item: ModsSet.Item, at: Vector2, up: boolean)
		close()
		local frame = ModsForm.sheet(root, "Card")
		frame.ZIndex = 6
		local name = ModsForm.text(frame, "Label", item.name, true)
		name.Position = UDim2.fromOffset(S.pad, 8)
		name.Size = UDim2.fromOffset(M.card - 2 * S.pad, 24)
		local body = ModsForm.controls(frame, ctx, nil, item, M.card - 2 * S.pad, 1)
		body.root.Position = UDim2.fromOffset(S.pad, 38)
		local function place()
			body.paint()
			local h = 38 + body.height() + S.pad
			frame.Size = UDim2.fromOffset(M.card, h)
			local x = if up then at.X - M.card / 2 elseif at.X > (area.left + area.right) / 2 then area.left else area.right - M.card
			local y = if up then at.Y - h else at.Y - h / 2
			local foot = area.foot - S.tabs - S.pad
			frame.Position = UDim2.fromOffset(math.clamp(x, area.left, area.right - M.card), math.clamp(y, area.top, math.max(foot - h, area.top)))
		end
		place()
		card = { frame = frame, item = item, paint = place }
	end
	local function drawn(at: Vector2): Vector2
		local k = root.AbsoluteSize.X / area.room.X
		return (at - root.AbsolutePosition) / k
	end

	----------------------------------------------------------------
	-- The foot: the sections, and what the one showing has over them.
	----------------------------------------------------------------
	local footY = area.foot - S.tabs
	local tabsW = math.min(M.tabs, room - 72)
	local dock = ModsForm.sheet(root, "Foot")
	dock.Size = UDim2.fromOffset(tabsW + 8, S.tabs + 8)
	dock.Position = UDim2.fromOffset(middle - math.floor(tabsW / 2) - 4, footY - 4)

	local function fill()
		close()
		local old = over
		over = nil
		if old then
			old:Destroy()
		end
		paints = {}
		if now.def.cards then
			local w = math.min(M.slider, room)
			local sheet = ModsForm.sheet(root, "Slider")
			sheet.Size = UDim2.fromOffset(w, ModsForm.stanceH + 8)
			sheet.Position = UDim2.fromOffset(middle - math.floor(w / 2), footY - S.pad - ModsForm.stanceH - 8)
			local slider, by = ModsForm.stance(sheet, ctx, mods, w - 2 * S.pad)
			slider.Position = UDim2.fromOffset(S.pad, 4)
			over = sheet
			table.insert(paints, by)
			return
		elseif now.id == "body" then
			touch.hint()
			return
		end
		local n = #now.items
		local extra = 0
		for _, item in now.items do
			extra += if item.lead and item.lead.switch then M.wider else 0
		end
		local plain = math.min(math.floor((room - S.gap * (n - 1) - extra) / n), 120)
		local wide = n * plain + extra + (n - 1) * S.gap
		local line = Make.frame(root, "Items")
		line.Size = UDim2.fromOffset(wide, M.chip)
		line.Position = UDim2.fromOffset(middle - math.floor(wide / 2), footY - S.pad - M.chip)
		over = line
		local x = 0
		for _, item in now.items do
			local lead = item.lead
			local alone = lead ~= nil and lead.switch
			local b = ModsForm.button(line, "Item_" .. item.id)
			local each = if alone then plain + M.wider else plain
			b.Position = UDim2.fromOffset(x, 0)
			x += each + S.gap
			b.Size = UDim2.fromOffset(each, M.chip)
			Make.corner(b, S.inner)
			local label = ModsForm.text(b, "Label", item.name, true, S.small)
			label.Size = UDim2.new(1, if alone then -S.switchW - 26 else -12, 1, 0)
			label.Position = UDim2.fromOffset(if alone then 12 else 6, 0)
			label.TextXAlignment = if alone then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			local switch: ModsForm.Switch? = nil
			if alone then
				local made = ModsForm.switch(b)
				made.root.AnchorPoint = Vector2.new(1, 0.5)
				made.root.Position = UDim2.new(1, -8, 0.5, 0)
				switch = made
			end
			label.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = S.small
			cap.MinTextSize = 9
			cap.Parent = label
			local dot = ModsForm.dot(b)
			dot.Position = UDim2.new(1, -9, 0, 9)
			local hot = false
			local function tint()
				local c = card
				-- (Cream: its card is the one up.)
				local on = c ~= nil and c.item == item
				if switch and lead then
					switch.set(lead.on())
				end
				b.BackgroundColor3 = if on then C.ink elseif hot then C.sheet:Lerp(C.ink, 0.12) else C.sheet
				b.BackgroundTransparency = if on then 0 else A.sheet
				label.TextColor3 = if on then C.dark else C.ink
				dot.Visible = item.changed() and not alone
			end
			table.insert(paints, tint)
			ctx.tap(b, nil, function()
				if alone and lead then
					close()
					lead.flip()
				else
					local c = card
					if c and c.item == item then
						close()
					else
						openCard(item, Vector2.new(line.Position.X.Offset + b.Position.X.Offset + each / 2, line.Position.Y.Offset - S.gap), true)
					end
				end
				paint()
			end)
			Hover.watch(b, function(on: boolean)
				hot = on
				touch.show(if on then item.entry.panels else nil)
				tint()
			end)
		end
	end

	local tabs, paintTabs = ModsForm.tabs(dock, ctx, sections, tabsW, function(s)
		if s ~= now then
			now = s
			fill()
			-- (The stance is seen from the side; the rest from where you stand.)
			mods.shot(if s.def.cards then s.def.shot else GarageConfig.FULL)
			paint()
		end
	end)
	tabs.Position = UDim2.fromOffset(4, 4)
	local reset, paintReset = ModsForm.reset(root, ctx, function()
		close()
		mods.reset(now.slots, GarageConfig.FULL)
	end, true)
	reset.Position = UDim2.fromOffset(dock.Position.X.Offset + tabsW + 8 + S.gap, footY + 2)

	paint = function()
		paintTabs(now)
		paintReset(now)
		local c = card
		if c then
			c.paint()
		end
		for _, p in paints do
			p()
		end
	end

	touch = ModsTouch.new(ctx, mods, {
		idle = true,
		takes = function(panel)
			for _, id in now.def.panels do
				if id == panel.id then
					return true
				end
			end
			for _, item in now.items do
				if table.find(item.entry.panels, panel.id) then
					return true
				end
			end
			return false
		end,
		turned = function()
			close()
			paint()
		end,
		tap = function(panel, at)
			local item: ModsSet.Item? = nil
			if panel then
				local _, found = ModsSet.behind({ now }, now, panel.id)
				item = found
			end
			if not panel or not item then
				close()
				paint()
				return
			end
			local slot = panel.slots[1]
			local row = CarMods.row(mods.carId, slot)
			local option = CarMods.struck(panel, mods.choices())
			local lead = item.lead
			if lead and lead.switch then
				close()
				lead.flip()
			else
				if now.id == "body" and row and option and not CarMods.stopped(row, mods.choices()) then
					mods.set(row, option, GarageConfig.FULL)
				end
				openCard(item, drawn(at), false)
			end
			paint()
		end,
	})
	fill()
	paint()
	return {
		paint = paint,
		destroy = function()
			touch.destroy()
			root:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsCar
