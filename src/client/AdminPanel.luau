--!strict
-- The owner's admin panel (2026-12-19: "can u make me an admin pannel";
-- picked: give cash and items, only my account). An ADMIN button at the
-- left edge (and F2 on a keyboard) opens it, for players the server marks
-- with the attribute Admin (server AdminService, AdminConfig). Three tabs:
--   CASH   add or take set amounts, or add / set any amount typed in
--   CARS   give or take each car, or every car at once
--   ITEMS  give or take each paint, finish, rim and the rest, or all
-- FOR at the top picks whose profile: you, or anyone in this server. Every
-- change is the server's, in one durable write; what is owned is read off
-- the target's own attributes (Cash, Cars, Cosmetics), so the panel shows
-- what really landed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))

local AdminPanel = {}

local ATTRIBUTE = "Admin"
local SIZE = Vector2.new(640, 330) -- the panel in reference pixels, scaled down to fit
local ROW = 40 -- a list row; its buttons are 44 wide at least (Theme.minTarget)
local CASH_STEPS = { 10_000, 100_000, 1_000_000, 10_000_000, -10_000, -100_000 }
local KEY = Enum.KeyCode.F2

local player = Players.LocalPlayer

local function button(parent: Instance, name: string, text: string, primary: boolean?): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.FontFace = Theme.type.label.font
	b.TextSize = Theme.type.label.size
	b.TextColor3 = if primary then Theme.color.accentInk else Theme.color.text
	b.BackgroundColor3 = if primary then Theme.color.accent else Theme.color.panelHi
	b.BorderSizePixel = 0
	b.AutoButtonColor = true
	Make.corner(b, Theme.radius.sm)
	b.Parent = parent
	return b
end

local function split(s: any): { [string]: boolean }
	local out: { [string]: boolean } = {}
	if type(s) == "string" then
		for _, id in string.split(s, ",") do
			if id ~= "" then
				out[id] = true
			end
		end
	end
	return out
end

function AdminPanel.start()
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AdminAction") :: RemoteFunction

	local screen = Instance.new("ScreenGui")
	screen.Name = "AdminPanel"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 90 -- over the menus
	screen.Enabled = false

	-- The opener: a small block at the left edge, below the middle.
	local open = button(screen, "Open", "ADMIN")
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, 8, 0.62, 0)
	open.Size = UDim2.fromOffset(72, Theme.minTarget)
	open.BackgroundColor3 = Theme.color.block
	open.BackgroundTransparency = Theme.alpha.block
	Make.stroke(open, Theme.color.line, Theme.stroke.hair)
	-- Higher while the dealership is open: on a phone it lay on the menu's
	-- first tab (DealerMenus).
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local function place()
		open.Position = UDim2.new(0, 8, if pg:FindFirstChild("Dealer") then 0.5 else 0.62, 0)
	end
	for _, signal in { pg.ChildAdded, pg.ChildRemoved } do
		signal:Connect(function(child: Instance)
			if child.Name == "Dealer" then
				place()
			end
		end)
	end
	place()

	-- Solid: at the panel's usual 85% the menu behind read through it.
	local panel = Make.frame(screen, "Panel", Theme.color.panel, 0)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.55)
	panel.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	panel.Visible = false
	panel.Active = true
	Make.corner(panel, Theme.radius.lg)
	Make.stroke(panel, Theme.color.line, Theme.stroke.hair)
	Make.pad(panel, 12, 12, 12, 12)
	local scale = Make.scale(panel)
	local function fit()
		local view = (workspace.CurrentCamera :: Camera).ViewportSize
		scale.Scale = math.min(1, (view.X - 24) / SIZE.X, (view.Y - 70) / SIZE.Y)
	end
	fit()
	;(workspace.CurrentCamera :: Camera):GetPropertyChangedSignal("ViewportSize"):Connect(fit)

	-- Header: title, whose profile, their cash, close.
	local title = Make.text(panel, "Title", "ADMIN", Theme.type.title)
	title.Size = UDim2.fromOffset(90, 32)
	local who = button(panel, "For", "FOR: YOU")
	who.Position = UDim2.fromOffset(96, 0)
	who.Size = UDim2.fromOffset(200, 32)
	local cash = Make.text(panel, "Cash", "", Theme.type.number, Theme.color.gold)
	cash.Position = UDim2.fromOffset(306, 0)
	cash.Size = UDim2.fromOffset(200, 32)
	local close = button(panel, "Close", "X") -- the display face has no ✕
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 0, 0, 0)
	close.Size = UDim2.fromOffset(Theme.minTarget, 32)

	-- Tabs.
	local tabs: { [string]: TextButton } = {}
	local pages: { [string]: Frame } = {}
	local order = { "CASH", "CARS", "ITEMS" }
	for i, name in order do
		local t = button(panel, name .. "Tab", name)
		t.Position = UDim2.fromOffset((i - 1) * 108, 40)
		t.Size = UDim2.fromOffset(100, 32)
		tabs[name] = t
		local page = Make.frame(panel, name, Color3.new(), 1)
		page.Position = UDim2.fromOffset(0, 80)
		page.Size = UDim2.new(1, 0, 1, -110)
		page.Visible = false
		pages[name] = page
	end
	local status = Make.text(panel, "Status", "", Theme.type.body, Theme.color.textDim)
	status.AnchorPoint = Vector2.new(0, 1)
	status.Position = UDim2.new(0, 0, 1, 0)
	status.Size = UDim2.new(1, 0, 0, 24)

	-- Whose profile: nil is you.
	local target: Player? = nil
	local function who_(): Player
		local t = target
		return if t and t.Parent then t else player
	end

	local busy = false
	local refresh: () -> () = function() end
	local function send(action: { [string]: any }, said: string)
		if busy then
			return
		end
		busy = true
		status.Text = "..."
		local t = who_()
		local ok, res = pcall(function()
			return remote:InvokeServer(action, if t ~= player then t.UserId else nil)
		end)
		busy = false
		local s = if ok and type(res) == "table" then res.status else "error"
		status.Text = if s == "ok" then `{said}: {t.DisplayName}`
			elseif s == "refused" then "Nothing to change"
			elseif s == "denied" then "Not an admin"
			elseif s == "gone" then "That player left"
			else "Failed: not saved"
		status.TextColor3 = if s == "ok" then Theme.color.owned elseif s == "refused" then Theme.color.textDim else Theme.color.error
		task.defer(refresh)
	end

	-- CASH.
	do
		local page = pages.CASH
		for i, n in CASH_STEPS do
			local col, row = (i - 1) % 4, (i - 1) // 4
			local b = button(page, "Step" .. i, (if n > 0 then "+" else "−") .. Make.money(math.abs(n)), n > 0 and i == 1)
			b.Position = UDim2.fromOffset(col * 154, row * 54)
			b.Size = UDim2.fromOffset(146, Theme.minTarget)
			b.Activated:Connect(function()
				send({ kind = "addCash", amount = n }, (if n > 0 then "Added " else "Took ") .. Make.money(math.abs(n)))
			end)
		end
		local box = Instance.new("TextBox")
		box.Name = "Amount"
		box.PlaceholderText = "AMOUNT"
		box.Text = ""
		box.ClearTextOnFocus = false
		box.FontFace = Theme.type.number.font
		box.TextSize = Theme.type.number.size
		box.TextColor3 = Theme.color.text
		box.PlaceholderColor3 = Theme.color.textOff
		box.BackgroundColor3 = Theme.color.ground
		box.BorderSizePixel = 0
		box.Position = UDim2.fromOffset(0, 116)
		box.Size = UDim2.fromOffset(300, Theme.minTarget)
		Make.corner(box, Theme.radius.sm)
		Make.stroke(box, Theme.color.line, Theme.stroke.hair)
		box.Parent = page
		local function amount(): number?
			local n = tonumber((string.gsub(box.Text, "[,%s]", "")))
			return if n and n == n then n else nil
		end
		local add = button(page, "Add", "ADD")
		add.Position = UDim2.fromOffset(308, 116)
		add.Size = UDim2.fromOffset(146, Theme.minTarget)
		add.Activated:Connect(function()
			local n = amount()
			if n then
				send({ kind = "addCash", amount = n }, "Added " .. Make.money(n))
			end
		end)
		local set = button(page, "Set", "SET TO")
		set.Position = UDim2.fromOffset(462, 116)
		set.Size = UDim2.fromOffset(146, Theme.minTarget)
		set.Activated:Connect(function()
			local n = amount()
			if n then
				send({ kind = "setCash", amount = n }, "Cash set to " .. Make.money(n))
			end
		end)
	end

	-- A scrolling list of rows: name, and GIVE or TAKE by whether owned.
	type Row = { id: string, name: string, owned: () -> boolean, fixed: string? }
	local function list(page: Frame, top: number): ScrollingFrame
		local sc = Instance.new("ScrollingFrame")
		sc.Name = "List"
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.Position = UDim2.fromOffset(0, top)
		sc.Size = UDim2.new(1, 0, 1, -top)
		sc.ScrollBarThickness = 4
		sc.ScrollBarImageColor3 = Theme.color.line
		sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sc.CanvasSize = UDim2.new()
		Make.list(sc, true, 4)
		sc.Parent = page
		return sc
	end
	local function fill(sc: ScrollingFrame, rows: { Row }, kind: string)
		for _, c in sc:GetChildren() do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
		for i, r in rows do
			local f = Make.frame(sc, r.id, Theme.color.panelHi, 0)
			f.LayoutOrder = i
			f.Size = UDim2.new(1, -8, 0, ROW)
			Make.corner(f, Theme.radius.sm)
			local name = Make.text(f, "Name", r.name, Theme.type.body)
			name.Position = UDim2.fromOffset(12, 0)
			name.Size = UDim2.new(1, -140, 1, 0)
			if r.fixed then
				local tag = Make.text(f, "Fixed", r.fixed, Theme.type.label, Theme.color.textDim)
				tag.AnchorPoint = Vector2.new(1, 0)
				tag.Position = UDim2.new(1, -12, 0, 0)
				tag.Size = UDim2.new(0, 110, 1, 0)
				tag.TextXAlignment = Enum.TextXAlignment.Right
				continue
			end
			local owned = r.owned()
			-- Not orange: GIVE ALL is the page's one primary action.
			local b = button(f, "Toggle", if owned then "TAKE" else "GIVE")
			b.BackgroundColor3 = Theme.color.block
			b.TextColor3 = if owned then Theme.color.error else Theme.color.text
			Make.stroke(b, if owned then Theme.color.error else Theme.color.line, Theme.stroke.hair)
			b.AnchorPoint = Vector2.new(1, 0.5)
			b.Position = UDim2.new(1, -4, 0.5, 0)
			b.Size = UDim2.fromOffset(110, ROW - 6)
			b.Activated:Connect(function()
				send({ kind = kind, id = r.id, on = not owned }, (if owned then "Took " else "Gave ") .. r.name)
			end)
		end
	end

	-- CARS.
	local carList: ScrollingFrame
	do
		local page = pages.CARS
		local all = button(page, "All", "GIVE ALL CARS", true)
		all.Size = UDim2.fromOffset(200, 36)
		all.Activated:Connect(function()
			send({ kind = "allCars" }, "Gave every car")
		end)
		carList = list(page, 44)
	end
	local function carRows(): { Row }
		local owned = split(who_():GetAttribute("Cars"))
		local rows: { Row } = {}
		for id, entry in ConfigLoader.catalog().cars do
			local starter = table.find(ShopConfig.starters, id) ~= nil
			table.insert(rows, {
				id = id,
				name = (entry :: any).displayName or id,
				owned = function()
					return owned[id] == true
				end,
				fixed = if starter then "STARTER" else nil,
			})
		end
		table.sort(rows, function(a, b)
			return a.name < b.name
		end)
		return rows
	end

	-- ITEMS: a chip per category, then that category's items.
	local itemList: ScrollingFrame
	local category = CosmeticsConfig.CATEGORIES[1]
	local chips: { [string]: TextButton } = {}
	do
		local page = pages.ITEMS
		local bar = Instance.new("ScrollingFrame")
		bar.Name = "Categories"
		bar.BackgroundTransparency = 1
		bar.BorderSizePixel = 0
		bar.Size = UDim2.new(1, -168, 0, 36)
		bar.ScrollBarThickness = 0
		bar.ScrollingDirection = Enum.ScrollingDirection.X
		bar.AutomaticCanvasSize = Enum.AutomaticSize.X
		bar.CanvasSize = UDim2.new()
		Make.list(bar, false, 4)
		bar.Parent = page
		for i, cat in CosmeticsConfig.CATEGORIES do
			local c = button(bar, cat, string.upper(cat))
			c.LayoutOrder = i
			c.Size = UDim2.fromOffset(84, 36)
			chips[cat] = c
			c.Activated:Connect(function()
				category = cat
				refresh()
			end)
		end
		local all = button(page, "All", "GIVE ALL ITEMS", true)
		all.AnchorPoint = Vector2.new(1, 0)
		all.Position = UDim2.new(1, 0, 0, 0)
		all.Size = UDim2.fromOffset(160, 36)
		all.Activated:Connect(function()
			send({ kind = "allItems" }, "Gave every item")
		end)
		itemList = list(page, 44)
	end
	local function itemRows(): { Row }
		local owned = split(who_():GetAttribute("Cosmetics"))
		local rows: { Row } = {}
		for _, item in CosmeticsConfig.items do
			if item.category == category then
				local stock = CosmeticsConfig.isStock(item.id)
				table.insert(rows, {
					id = item.id,
					name = item.name,
					owned = function()
						return owned[item.id] == true
					end,
					fixed = if stock then "EVERYONE'S" else nil,
				})
			end
		end
		return rows
	end

	local page = "CASH"
	refresh = function()
		local t = who_()
		who.Text = if t == player then "FOR: YOU" else `FOR: {string.upper(t.DisplayName)}`
		local c = t:GetAttribute("Cash")
		cash.Text = if type(c) == "number" then Make.money(c) else ""
		for name, p in pages do
			p.Visible = name == page
			tabs[name].BackgroundColor3 = if name == page then Theme.color.text else Theme.color.panelHi
			tabs[name].TextColor3 = if name == page then Theme.color.ink else Theme.color.text
		end
		for cat, c2 in chips do
			c2.BackgroundColor3 = if cat == category then Theme.color.text else Theme.color.panelHi
			c2.TextColor3 = if cat == category then Theme.color.ink else Theme.color.text
		end
		if page == "CARS" then
			fill(carList, carRows(), "car")
		elseif page == "ITEMS" then
			fill(itemList, itemRows(), "item")
		end
	end
	for name, t in tabs do
		t.Activated:Connect(function()
			page = name
			refresh()
		end)
	end

	-- FOR cycles through you and everyone else in the server.
	who.Activated:Connect(function()
		local everyone = Players:GetPlayers()
		table.sort(everyone, function(a, b)
			return if a == player then true elseif b == player then false else a.DisplayName < b.DisplayName
		end)
		local at = table.find(everyone, who_()) or 1
		local nextOne = everyone[at % #everyone + 1]
		target = if nextOne == player then nil else nextOne
		status.Text = ""
		refresh()
	end)

	-- What is owned changes under the panel: follow the target's attributes.
	local watching: RBXScriptConnection? = nil
	local watched: Player? = nil
	local function watch()
		local t = who_()
		if t == watched then
			return
		end
		if watching then
			watching:Disconnect()
		end
		watched = t
		watching = t.AttributeChanged:Connect(function(name: string)
			if panel.Visible and (name == "Cash" or name == "Cars" or name == "Cosmetics") then
				refresh()
			end
		end)
	end

	local function toggle(show: boolean?)
		local want = if show == nil then not panel.Visible else show
		panel.Visible = want
		if want then
			watch()
			refresh()
		end
	end
	open.Activated:Connect(function()
		toggle()
	end)
	close.Activated:Connect(function()
		toggle(false)
	end)
	who.Activated:Connect(watch)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == KEY and screen.Enabled then
			toggle()
		end
	end)

	local function allowed()
		screen.Enabled = player:GetAttribute(ATTRIBUTE) == true
		if not screen.Enabled then
			panel.Visible = false
		end
	end
	player:GetAttributeChangedSignal(ATTRIBUTE):Connect(allowed)
	-- (Not over the packs' showroom, whose list runs down that side.)
	player:GetAttributeChangedSignal("PackShowOpen"):Connect(function()
		open.Visible = player:GetAttribute("PackShowOpen") ~= true
	end)
	allowed()
	screen.Parent = player:WaitForChild("PlayerGui")
end

return AdminPanel
