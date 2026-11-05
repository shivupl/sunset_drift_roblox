--!strict
-- The menu's STORE (docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Store"): Robux for cash packs and the two passes, in the frame every
-- screen shares. The top bar's STORE opens it (it opened the plates page
-- "until a store exists").
--   * CASH: the packs (ShopConfig.cashPacks), each with its cash and its
--     Robux; PASSES: 2x Cash and VIP, OWNED once you have them.
--   * BUY opens Roblox's own purchase prompt, which is the confirm: Roblox
--     charges nothing without it. The cash lands when the server has saved
--     it (ShopService's receipt), on the Cash attribute.
--   * A product with no id yet (0) says SOON; in Studio it can be tried:
--     BUY grants it through the server's same grant (ShopAction testBuy /
--     testPass), so the flow is testable before the products exist.
-- Nothing here is random: nothing in the store is a chance at something.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))

local Store = {}

local VIEWS: { Types.ViewDef } = {
	{ id = "cash", label = "CASH" },
	{ id = "passes", label = "PASSES" },
}

local PASS_ORDER = { "double", "vip" }

type Product = {
	key: string,
	kind: string, -- "pack" | "pass"
	name: string,
	blurb: string,
	robux: number,
	id: number, -- productId / passId, 0 = not created yet
	cash: number?,
}

local function robux(n: number): string
	return `R$ {n}`
end

function Store.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local view = "cash"
	local selected: { [string]: string } = { cash = ShopConfig.cashPacks[1].id, passes = "double" }

	local function products(): { Product }
		local out: { Product } = {}
		if view == "cash" then
			for _, p in ShopConfig.cashPacks do
				table.insert(out, {
					key = p.id,
					kind = "pack",
					name = `{Parts.money(p.cash)} CASH`,
					blurb = p.name,
					robux = p.robux,
					id = p.productId,
					cash = p.cash,
				})
			end
		else
			for _, k in PASS_ORDER do
				local pass = ShopConfig.passes[k]
				table.insert(out, { key = k, kind = "pass", name = string.upper(pass.name), blurb = pass.blurb, robux = pass.robux, id = pass.passId })
			end
		end
		return out
	end

	local function find(key: string): Product?
		for _, p in products() do
			if p.key == key then
				return p
			end
		end
		return nil
	end

	local function ownsPass(key: string): boolean
		return player:GetAttribute(if key == "double" then "PassDouble" else "PassVip") == true
	end

	-- A product that can be bought now: created, or in Studio to try.
	local function live(p: Product): boolean
		return p.id ~= 0 or RunService:IsStudio()
	end

	local function picked(): Product?
		return find(selected[view] or "")
	end

	local function draw(tile: Frame, p: Product)
		tile.BackgroundColor3 = Color3.fromHex("#2A2418")
		local icon = Kit.image(tile, "Coin", if p.kind == "pack" then Parts.COIN else Art.star, Parts.C.sodium)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = UDim2.fromScale(0.62, 0.62)
	end

	local function studioTry(p: Product)
		local fn = remotes:FindFirstChild("ShopAction")
		if not fn or not fn:IsA("RemoteFunction") then
			return
		end
		local ok, reply = pcall(function()
			return fn:InvokeServer(if p.kind == "pack" then "testBuy" else "testPass", p.key)
		end)
		if ok and type(reply) == "table" and reply.status == "done" then
			shell.sound("buy")
			shell.toast(`Studio: {p.name} granted (no Robux)`, "done")
		else
			shell.sound("error")
			shell.toast("Studio: the test purchase failed", "error")
		end
		shell.refresh()
	end

	local page: Page.Page
	page = {
		tab = { id = "store", label = "STORE", arabic = "المتجر", icon = 0, sheet = Parts.COIN },
		blur = 16,
		dim = 0.5,
		views = function()
			return VIEWS
		end,
		view = function()
			return view
		end,
		setView = function(id: string)
			if id ~= view and (id == "cash" or id == "passes") then
				view = id
				shell.fill()
				shell.refresh()
			end
		end,
		note = function()
			return if view == "cash" then "Cash goes straight to your balance" else "Yours for good, on every server"
		end,
		entries = function()
			local out: { Types.Entry } = {}
			for _, p in products() do
				table.insert(out, {
					key = p.key,
					slot = nil,
					name = p.name,
					price = 0,
					rare = p.key == "vip",
					shape = "row",
					fades = false,
					draw = function(tile: Frame)
						draw(tile, p)
					end,
				})
			end
			return out
		end,
		stateOf = function(e: Types.Entry): Types.EntryState
			local p = find(e.key)
			local owned = p ~= nil and p.kind == "pass" and ownsPass(p.key)
			local word = if not p then "" elseif owned then "✓ OWNED" elseif not live(p) then "SOON" else robux(p.robux)
			return {
				chosen = e.key == selected[view],
				disabled = false,
				word = word,
				kind = if owned then "owned" else "note",
			}
		end,
		tap = function(e: Types.Entry)
			if selected[view] ~= e.key then
				selected[view] = e.key
				shell.sound("tap")
				shell.refresh()
			end
		end,
		foot = function(): Types.Foot
			local p = picked()
			if not p then
				return { name = "", rare = false, note = "", action = "none", price = 0 }
			end
			if p.kind == "pass" and ownsPass(p.key) then
				return { name = p.name, rare = false, note = p.blurb, action = "oncar", price = 0, label = "✓ YOURS" }
			end
			if not live(p) then
				return { name = p.name, rare = false, note = p.blurb, action = "oncar", price = 0, label = "COMING SOON" }
			end
			return { name = p.name, rare = p.key == "vip", note = p.blurb, action = "buy", price = 0, label = `BUY  {robux(p.robux)}` }
		end,
		action = function()
			local p = picked()
			if not p or (p.kind == "pass" and ownsPass(p.key)) or not live(p) then
				return
			end
			if p.id == 0 then
				task.spawn(studioTry, p)
				return
			end
			-- Roblox's prompt is the confirm; the grant is the server's.
			if p.kind == "pack" then
				MarketplaceService:PromptProductPurchase(player, p.id)
			else
				MarketplaceService:PromptGamePassPurchase(player, p.id)
			end
		end,
		subject = function()
			local p = picked()
			if p then
				return p.name, if p.kind == "pack" then p.blurb else "PASS"
			end
			return "STORE", ""
		end,
		starred = function()
			return nil
		end,
		star = function() end,
		form = function()
			return nil
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			-- The product, big: its Robux and what it gives, on a soft light.
			local holder = Kit.frame(frame, "Product")
			holder.Size = UDim2.fromScale(1, 1)
			local spot = Kit.image(holder, "Spot", Art.spot, Kit.C.spot, 0.25)
			spot.AnchorPoint = Vector2.new(0.5, 0.5)
			spot.Position = UDim2.fromScale(0.5, 0.45)
			spot.Size = UDim2.fromScale(1, 1.1)
			local big = Kit.text(holder, "Big", "", if touch then 34 else 46, Enum.FontWeight.Heavy, true, Parts.C.sodium)
			big.AnchorPoint = Vector2.new(0.5, 0.5)
			big.Position = UDim2.fromScale(0.5, 0.4)
			big.Size = UDim2.new(1, 0, 0, if touch then 40 else 54)
			big.TextXAlignment = Enum.TextXAlignment.Center
			local line = Kit.text(holder, "Line", "", if touch then 12 else 14, Enum.FontWeight.SemiBold, false, Kit.C.sub)
			line.AnchorPoint = Vector2.new(0.5, 0)
			line.Position = UDim2.new(0.5, 0, 0.4, if touch then 26 else 34)
			line.Size = UDim2.new(0.8, 0, 0, if touch then 32 else 40)
			line.TextXAlignment = Enum.TextXAlignment.Center
			line.TextWrapped = true
			local drawn = ""
			return {
				refresh = function()
					local p = picked()
					local sig = if p then p.key else ""
					if sig ~= drawn then
						drawn = sig
						big.Text = if p then (if p.cash then Parts.money(p.cash) else p.name) else ""
						line.Text = if p then p.blurb else ""
						Parts.settle(big, Parts.LIFT)
					end
				end,
				destroy = function()
					holder:Destroy()
				end,
			}
		end,
		paint = function() end,
		shown = function() end,
	}

	for _, name in { "PassDouble", "PassVip", "Cash" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if shell.showing() == "store" then
				shell.refresh()
			end
		end)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
		if userId == player.UserId and purchased and shell.showing() == "store" then
			shell.sound("buy")
			shell.toast("Thanks! Your cash is on its way", "done")
		end
	end)
	return page
end

return Store
