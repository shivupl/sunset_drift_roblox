--!strict
-- MODS, BOARD: nothing opens and nothing is hidden. The page's four sections
-- as words along the top; under them the section's groups, each a name over
-- pictures of the car, one a thing, lit while it is on. One tap is one change.
local Client = script.Parent.Parent.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CarMods = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarMods"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsBoard = {}

-- Drawing pixels. `wide`: the sheet, where the car leaves the room (a phone
-- keeps the panel's). `head`: a group's name over its pictures; `picture`: a
-- picture with its name (DAMAGE's four rows are all in sight on a PC); `bar`: the mark that there is more under the sheet's
-- foot; `reset`: Reset, beside the tabs (on a phone, under the list).
local M = { wide = 336, pad = 10, tabs = 38, head = 24, picture = 77, pictureTouch = 78, between = 8, bar = 3, reset = 58, resetTouch = 32 }
local C, S = ModsForm.color, ModsForm.size

function ModsBoard.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = if ctx.touch then area.panel.w else M.wide
	local inner = w - 2 * M.pad
	local tall = if ctx.touch then M.pictureTouch else M.picture
	local now = mods.sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsBoard")
	sheet.Position = UDim2.fromOffset(area.panel.x + area.panel.w - w, area.panel.y)
	sheet.ClipsDescendants = true
	local listY = M.pad + M.tabs + M.pad - 2
	local footH = M.pad + (if ctx.touch then M.resetTouch + S.gap else 0)
	local list = Instance.new("ScrollingFrame")
	list.Name = "Items"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = M.bar
	list.ScrollBarImageColor3 = C.ink
	list.ScrollBarImageTransparency = 0.3
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	-- (Two pixels wider each way: a lit picture's ring. The bar is in the
	-- sheet's margin.)
	list.Position = UDim2.fromOffset(M.pad - 2, listY)
	list.Parent = sheet

	local paints: { () -> () } = {}
	local touch: ModsTouch.Touch
	local paint: () -> ()

	local function fill()
		for _, c in list:GetChildren() do
			c:Destroy()
		end
		list.CanvasPosition = Vector2.zero
		paints = {}
		touch.show(nil)
		local y = 2
		if now.slider then
			local ends = ModsForm.ends(list, ctx, { w = inner }, function()
				paint()
			end)
			ends.root.Position = UDim2.fromOffset(2, y)
			y += ends.h + M.between
			local sliders, by = ModsForm.stance(list, ctx, mods, inner, 1)
			sliders.Position = UDim2.fromOffset(2, y)
			y += sliders.Size.Y.Offset + M.between
			table.insert(paints, ends.paint :: any)
			table.insert(paints, by)
		end
		for _, group in now.groups do
			local named = ModsMenu.group(group)
			if named then
				local head = ModsForm.text(list, "Group_" .. group.id, named, true, S.small)
				head.Position = UDim2.fromOffset(4, y)
				head.Size = UDim2.fromOffset(inner - 4, M.head - 4)
				y += M.head
			end
			-- (Four are two rows of two: a car's own parts have the long names.)
			local n = #group.items
			local across = if n == 4 then 2 else 3
			local each = math.floor((inner - S.gap * (across - 1)) / across)
			for i, item in group.items do
				local b, by = ModsForm.face(list, ctx, list, mods, item, each, tall)
				b.Position = UDim2.fromOffset(2 + ((i - 1) % across) * (each + S.gap), y + ((i - 1) // across) * (tall + S.gap))
				table.insert(paints, by)
				Hover.watch(b, function(over: boolean)
					touch.show(if over then item.panels else nil)
				end)
			end
			y += math.ceil(n / across) * (tall + S.gap) - S.gap + M.between
		end
		y = y - M.between + 2
		list.CanvasSize = UDim2.fromOffset(0, y)
		local listH = math.min(y, area.panel.h - listY - footH)
		list.Size = UDim2.fromOffset(inner + 2 + M.pad - 2, listH)
		sheet.Size = UDim2.fromOffset(w, listY + listH + footH)
	end

	local function show(s: CarMods.Section)
		if s ~= now then
			now = s
			fill()
			mods.shot(s.shot)
			paint()
		end
	end
	local tabsW = if ctx.touch then inner else inner - M.reset - S.gap
	local tabs, paintTabs = ModsForm.tabs(sheet, ctx, mods.sections, { w = tabsW, h = M.tabs, text = if ctx.touch then S.small - 1 else S.small }, show)
	tabs.Position = UDim2.fromOffset(M.pad, M.pad)
	local reset, paintReset = ModsForm.reset(sheet, ctx, mods, function()
		mods.reset(now)
	end)
	if ctx.touch then
		reset.AnchorPoint = Vector2.new(0, 1)
		reset.Position = UDim2.new(0, M.pad, 1, -M.pad)
		reset.Size = UDim2.fromOffset(inner, M.resetTouch)
	else
		reset.Position = UDim2.fromOffset(w - M.pad - M.reset, M.pad)
		reset.Size = UDim2.fromOffset(M.reset, M.tabs)
	end

	paint = function()
		paintTabs(now)
		paintReset(now)
		for _, by in paints do
			by()
		end
	end

	touch = ModsTouch.new(ctx, mods, {
		tap = function(panel)
			local s, item = nil :: CarMods.Section?, nil :: CarMods.Item?
			if panel then
				s, item = CarMods.behind(mods.carId, now, panel.id)
			end
			if s then
				show(s)
				-- Its picture at the top of the board, the camera on it.
				local at = if item then list:FindFirstChild("Item_" .. item.id) else nil
				if item and at and at:IsA("GuiObject") then
					list.CanvasPosition = Vector2.new(0, at.Position.Y.Offset - 2)
					mods.shot(item.shot)
				end
			end
		end,
	})
	fill()
	paint()
	return {
		paint = paint,
		destroy = function()
			touch.destroy()
			sheet:Destroy()
		end,
	}
end

return ModsBoard
