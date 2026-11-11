--!strict
-- The store's PASSES (docs/superpowers/specs/2026-11-11-store-design.md;
-- it was the 5 Nov STORE page's second sub-tab, beside cash packs that are
-- gone: Robux buys looks and passes directly, never cash). 2x Cash and
-- VIP, in the frame every screen shares.
--   * A pass is a card in the shelf's look (Menu/Shelf: washed in its
--     colour, a light across the VIP's); picked, the stage shows its Robux
--     and lists what it gives, each line from ShopConfig's own numbers.
--   * BUY opens Roblox's own purchase prompt, which is the confirm: Roblox
--     charges nothing without it. The pass lands when the server has seen
--     it (ShopService), on the PassDouble / PassVip attributes.
--   * A pass with no id yet (0) is not listed in a live game, and with
--     none listed the store has no PASSES tab (Passes.any). In Studio it
--     is listed and BUY toggles it through the server (ShopAction
--     testPass), so the flow is testable before the passes exist.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local Shelf = require(script.Parent:WaitForChild("Shelf"))
local Hover = require(Client:WaitForChild("Hover"))
local TweenService = game:GetService("TweenService")

local Passes = {}

-- A pass's card (the shelf's pieces: Menu/Shelf): its height, and how
-- far it grows when picked, a phone's and a PC's.
local CARD = {
	touch = { h = 104, gap = 8, inset = 7, radius = 14, name = 20, chipH = 20, chipText = 11, grow = 4 },
	pc = { h = 210, gap = 12, inset = 10, radius = 18, name = 34, chipH = 26, chipText = 14, grow = 7 },
}

local ORDER = { "double", "vip" }
local ATTRIBUTE: { [string]: string } = { double = "PassDouble", vip = "PassVip" }

local function robux(n: number): string
	return `R$ {n}`
end

-- A pass that can be bought now: created, or in Studio to try.
local function live(pass: ShopConfig.Pass): boolean
	return pass.passId ~= 0 or RunService:IsStudio()
end

-- The passes the store lists, in order.
local function listed(): { ShopConfig.Pass }
	local out: { ShopConfig.Pass } = {}
	for _, key in ORDER do
		local pass = ShopConfig.passes[key]
		if pass and live(pass) then
			table.insert(out, pass)
		end
	end
	return out
end

-- Whether the store has a PASSES tab at all.
function Passes.any(): boolean
	return #listed() > 0
end

-- What a pass gives, a line each, from the numbers the server uses.
local function perks(key: string): { string }
	if key == "double" then
		return { `{ShopConfig.doubleCashMultiplier}x cash from every slide` }
	end
	local vip = ShopConfig.vip
	local paint = CosmeticsConfig.find(vip.paint)
	return {
		`{vip.tag} tag in chat`,
		`{math.floor(vip.discount * 100 + 0.5)}% off cars and parts`,
		`+{Parts.money(vip.dailyCash)} cash with each daily case`,
		`{if paint then paint.name else "VIP"} paint`,
	}
end

function Passes.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local first = listed()[1]
	local selected = if first then first.id else ORDER[1]

	local function owns(key: string): boolean
		return player:GetAttribute(ATTRIBUTE[key]) == true
	end
	-- The cards drawn now, painted again on every refresh.
	local paintCards: (() -> ())? = nil

	local function picked(): ShopConfig.Pass?
		for _, pass in listed() do
			if pass.id == selected then
				return pass
			end
		end
		return listed()[1]
	end

	local function studioTry(pass: ShopConfig.Pass)
		local fn = remotes:FindFirstChild("ShopAction")
		if not fn or not fn:IsA("RemoteFunction") then
			return
		end
		local ok, reply = pcall(function()
			return fn:InvokeServer("testPass", pass.id)
		end)
		if ok and type(reply) == "table" and reply.status == "done" then
			shell.sound("buy")
			shell.toast(`Studio: {pass.name} switched (no Robux)`, "done")
		else
			shell.toast("Studio: the test purchase failed", "error")
		end
		shell.refresh()
	end

	local page: Page.Page
	page = {
		tab = { id = "passes", label = "PASSES", arabic = "بطاقات", icon = 0, sheet = Parts.COIN },
		blur = 16,
		dim = 0.5,
		views = function()
			return {}
		end,
		view = function()
			return ""
		end,
		setView = function() end,
		note = function()
			return nil
		end,
		entries = function()
			local out: { Types.Entry } = {}
			for _, pass in listed() do
				table.insert(out, {
					key = pass.id,
					slot = nil,
					name = string.upper(pass.name),
					price = 0,
					rare = pass.id == "vip",
					shape = "row",
					fades = false,
					draw = function(tile: Frame)
						tile.BackgroundColor3 = Color3.fromHex("#2A2418")
						local icon = Kit.image(tile, "Star", Art.star, Parts.C.sodium)
						icon.AnchorPoint = Vector2.new(0.5, 0.5)
						icon.Position = UDim2.fromScale(0.5, 0.5)
						icon.Size = UDim2.fromScale(0.6, 0.6)
						local square = Instance.new("UIAspectRatioConstraint")
						square.Parent = icon
					end,
				})
			end
			return out
		end,
		stateOf = function(e: Types.Entry): Types.EntryState
			local pass = ShopConfig.passes[e.key]
			local mine = owns(e.key)
			return {
				chosen = e.key == selected,
				disabled = false,
				word = if mine then "✓ OWNED" elseif pass then robux(pass.robux) else "",
				kind = if mine then "owned" else "robux",
			}
		end,
		tap = function(e: Types.Entry)
			if selected ~= e.key then
				selected = e.key
				shell.refresh()
			end
		end,
		foot = function(): Types.Foot
			local pass = picked()
			if not pass then
				return { name = "", rare = false, action = "none", price = 0 }
			end
			local name = string.upper(pass.name)
			if owns(pass.id) then
				return { name = name, rare = false, action = "oncar", price = 0, label = "✓ YOURS" }
			end
			return { name = name, rare = pass.id == "vip", action = "buy", price = 0, label = `BUY  {robux(pass.robux)}` }
		end,
		action = function()
			local pass = picked()
			if not pass or owns(pass.id) then
				return
			end
			if pass.passId == 0 then
				task.spawn(studioTry, pass)
				return
			end
			-- Roblox's prompt is the confirm; the grant is the server's.
			MarketplaceService:PromptGamePassPurchase(player, pass.passId)
		end,
		subject = function()
			local pass = picked()
			return if pass then string.upper(pass.name) else "PASSES", if pass then "PASS" else ""
		end,
		starred = function()
			return nil
		end,
		star = function() end,
		form = function()
			return function(parent: Frame, width: number): Types.Form
				local touch = shell.touch()
				local m = if touch then CARD.touch else CARD.pc
				local root = Kit.frame(parent, "Passes")
				root.Size = UDim2.fromOffset(width, 0)
				local list = listed()
				local n = math.max(#list, 1)
				local cw = math.floor((width - 2 * m.inset - m.gap * (n - 1)) / n)
				type Piece = { id: string, scale: UIScale, edge: UIStroke, tag: Shelf.Tag, over: boolean, down: boolean }
				local pieces: { Piece } = {}
				local grow = 2 * m.grow / cw
				local function scaleOf(p: Piece): number
					return if p.down then Shelf.DOWN elseif p.id == selected then 1 + grow elseif p.over then 1 + grow / 2 else 1
				end
				for i, pass in list do
					local vip = pass.id == "vip"
					local paint = CosmeticsConfig.find(ShopConfig.vip.paint)
					local color = if vip and paint and paint.color then paint.color else Parts.C.sodium
					local f = Kit.frame(root, "Card_" .. pass.id, Color3.new(1, 1, 1), 0)
					f.AnchorPoint = Vector2.new(0.5, 0.5)
					f.Position = UDim2.fromOffset(m.inset + (i - 1) * (cw + m.gap) + cw / 2, m.inset + m.h / 2)
					f.Size = UDim2.fromOffset(cw, m.h)
					Kit.corner(f, m.radius)
					Shelf.wash(f, color, 0.4)
					local edge = Kit.stroke(f, Color3.new(1, 1, 1), 1, 0.86)
					local scale = Instance.new("UIScale")
					scale.Parent = f
					if vip then
						Shelf.sweep(f, m.radius, 0.8)
					end
					-- A star, large and leaning, in a glow at the card's far end.
					local glow = Kit.image(f, "Glow", Art.spot, color, 0.4)
					glow.AnchorPoint = Vector2.new(0.5, 0.5)
					glow.Position = UDim2.new(1, -math.floor(m.h * 0.55), 0.5, 0)
					glow.Size = UDim2.fromOffset(m.h * 1.5, m.h * 1.5)
					glow.ZIndex = 1
					local star = Kit.image(f, "Star", Art.star, Parts.C.sodium)
					star.AnchorPoint = Vector2.new(0.5, 0.5)
					star.Position = UDim2.new(1, -math.floor(m.h * 0.55), 0.5, 0)
					star.Size = UDim2.fromOffset(math.floor(m.h * 0.5), math.floor(m.h * 0.5))
					star.Rotation = -12
					star.ZIndex = 2
					local pad = if touch then 10 else 18
					local name = Kit.text(f, "Name", string.upper(pass.name), m.name, Enum.FontWeight.Heavy, true)
					name.Position = UDim2.fromOffset(pad, pad - 2)
					name.Size = UDim2.new(1, -2 * pad, 0, m.name + 4)
					name.ZIndex = 3
					local tag = Shelf.tag(f, m.chipH, m.chipText)
					tag.root.AnchorPoint = Vector2.new(0, 1)
					tag.root.Position = UDim2.new(0, pad, 1, -pad)
					local piece: Piece = { id = pass.id, scale = scale, edge = edge, tag = tag, over = false, down = false }
					table.insert(pieces, piece)
					local function settle()
						TweenService:Create(scale, Shelf.POP, { Scale = scaleOf(piece) }):Play()
					end
					shell.tap(f, nil, function()
						if selected ~= pass.id then
							selected = pass.id
							shell.sound("tap")
							shell.refresh()
						end
					end, function(down: boolean)
						piece.down = down
						settle()
					end)
					Hover.watch(f, function(over: boolean)
						piece.over = over
						settle()
					end)
				end
				local function paintNow()
					if not root.Parent then
						return
					end
					for _, p in pieces do
						local on = p.id == selected
						p.edge.Color = if on then Kit.C.green else Color3.new(1, 1, 1)
						p.edge.Thickness = if on then 2 else 1
						p.edge.Transparency = if on then 0 elseif p.over then 0.6 else 0.86
						local to = scaleOf(p)
						if math.abs(p.scale.Scale - to) > 0.001 then
							TweenService:Create(p.scale, Shelf.POP, { Scale = to }):Play()
						end
						local pass = ShopConfig.passes[p.id]
						p.tag.set(if owns(p.id) then { text = "✓ YOURS", kind = "owned" } else { text = robux(if pass then pass.robux else 0), kind = "robux" })
					end
				end
				paintCards = paintNow
				paintNow()
				return { root = root, fills = true }
			end
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			-- The pass: its Robux, big, on a soft light, and what it gives
			-- under it, a line each.
			local holder = Kit.frame(frame, "Pass")
			holder.Size = UDim2.fromScale(1, 1)
			local spot = Kit.image(holder, "Spot", Art.spot, Kit.C.spot, 0.25)
			spot.AnchorPoint = Vector2.new(0.5, 0.5)
			spot.Position = UDim2.fromScale(0.5, 0.3)
			spot.Size = UDim2.fromScale(1, 0.8)
			local big = Kit.text(holder, "Big", "", if touch then 30 else 42, Enum.FontWeight.Heavy, true, Parts.C.sodium)
			big.FontFace = Parts.num(Enum.FontWeight.Bold)
			big.AnchorPoint = Vector2.new(0.5, 0.5)
			big.Position = UDim2.fromScale(0.5, 0.24)
			big.Size = UDim2.new(1, 0, 0, if touch then 36 else 50)
			big.TextXAlignment = Enum.TextXAlignment.Center
			local list = Kit.frame(holder, "Perks")
			list.AnchorPoint = Vector2.new(0.5, 0)
			list.Position = UDim2.new(0.5, 0, 0.24, if touch then 26 else 38)
			list.Size = UDim2.new(1, -(if touch then 20 else 32), 0, 0)
			list.AutomaticSize = Enum.AutomaticSize.Y
			Kit.list(list, true, if touch then 4 else 7)
			local drawn = ""
			return {
				refresh = function()
					local pass = picked()
					local sig = if pass then pass.id else ""
					if sig == drawn then
						return
					end
					drawn = sig
					big.Text = if pass then robux(pass.robux) else ""
					for _, c in list:GetChildren() do
						if c:IsA("GuiObject") then
							c:Destroy()
						end
					end
					if pass then
						for i, line in perks(pass.id) do
							local row = Kit.frame(list, `Perk{i}`)
							row.LayoutOrder = i
							row.Size = UDim2.new(1, 0, 0, if touch then 18 else 22)
							local tick = Kit.text(row, "Tick", "✓", if touch then 13 else 16, Enum.FontWeight.Heavy, false, Kit.C.green)
							tick.Size = UDim2.new(0, if touch then 18 else 22, 1, 0)
							local words = Kit.text(row, "Words", line, if touch then 12 else 15, Enum.FontWeight.SemiBold, false, Kit.C.text)
							words.Position = UDim2.fromOffset(if touch then 18 else 22, 0)
							words.Size = UDim2.new(1, -(if touch then 18 else 22), 1, 0)
						end
					end
					Parts.settle(big, Parts.LIFT)
				end,
				destroy = function()
					holder:Destroy()
				end,
			}
		end,
		paint = function()
			local fn = paintCards
			if fn then
				fn()
			end
		end,
		shown = function() end,
	}

	for _, name in { "PassDouble", "PassVip" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if shell.showing() == "passes" then
				shell.refresh()
			end
		end)
	end
	return page
end

return Passes
