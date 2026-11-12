--!strict
-- The store's PASSES (docs/superpowers/specs/2026-11-11-store-design.md;
-- it was the 5 Nov STORE page's second sub-tab, beside cash packs that are
-- gone: Robux buys looks and passes directly, never cash). 2x Cash and
-- VIP, in the frame every screen shares.
--   * A pass is a poster (UI/Components/PosterCard, the overhaul,
--     2026-11-11): washed in its colour, what it gives listed on it, a line
--     each from ShopConfig's own numbers, its Robux along its foot. The
--     posters fill the store's screen; there is no stage.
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

local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent.Parent
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local PosterCard = require(UI:WaitForChild("Components"):WaitForChild("PosterCard"))

local Passes = {}

-- The posters' gap and the room kept round them for a picked one's step
-- out, reference pixels; their height is the room the screen gives.
local GAP = { touch = 10, pc = 16 }
local INSET = 6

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
						tile.BackgroundColor3 = Theme.color.panel
						local star = Make.text(tile, "Star", "★", Theme.type.hero, Theme.color.gold)
						star.Size = UDim2.fromScale(1, 1)
						star.TextScaled = true
						star.TextXAlignment = Enum.TextXAlignment.Center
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
			return function(parent: Frame, width: number, _shade: boolean, _scroller: string?, height: number?): Types.Form
				local touch = shell.touch()
				local gap = if touch then GAP.touch else GAP.pc
				local rtl = Loc.rtl()
				local list = listed()
				local n = math.max(#list, 1)
				local h = math.max((height or 300) - 2 * INSET, 120)
				local root = Make.frame(parent, "Passes")
				root.Size = UDim2.fromOffset(width, height or h)
				local cw = math.floor((width - 2 * INSET - gap * (n - 1)) / n)
				type Piece = { id: string, poster: PosterCard.Poster }
				local pieces: { Piece } = {}
				for i, pass in list do
					local vip = pass.id == "vip"
					local paint = CosmeticsConfig.find(ShopConfig.vip.paint)
					local color = if vip and paint and paint.color then paint.color else Theme.color.gold
					local poster = PosterCard.new(root, {
						width = cw,
						height = h,
						label = "PASS",
						title = string.upper(pass.name),
						color = color,
						lines = perks(pass.id),
						rtl = rtl,
						art = function() end,
					})
					poster.root.Name = "Card_" .. pass.id
					local x = INSET + (i - 1) * (cw + gap)
					poster.root.Position = UDim2.fromOffset(if rtl then width - x - cw else x, INSET)
					Motion.arrive(poster.root, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.04)
					table.insert(pieces, { id = pass.id, poster = poster })
					shell.tap(poster.root, nil, function()
						if selected ~= pass.id then
							selected = pass.id
							shell.sound("tap")
							shell.refresh()
						end
					end, poster.press)
				end
				local function paintNow()
					if not root.Parent then
						return
					end
					for _, p in pieces do
						local pass = ShopConfig.passes[p.id]
						local mine = owns(p.id)
						p.poster.set({
							picked = p.id == selected,
							word = if mine then "YOURS" else robux(if pass then pass.robux else 0),
							wordKind = if mine then "yours" else "other",
						})
					end
				end
				paintCards = paintNow
				paintNow()
				return { root = root, fills = true }
			end
		end,
		-- No stage: the posters say what each pass gives (the overhaul's
		-- store screen, 2026-11-11).
		stageless = true,
		stage = function(_frame: Frame, _touch: boolean): Page.Stage
			return { refresh = function() end, destroy = function() end }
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
