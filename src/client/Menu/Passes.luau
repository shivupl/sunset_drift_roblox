--!strict
-- The store's PASSES (docs/superpowers/specs/2026-11-11-store-design.md;
-- it was the 5 Nov STORE page's second sub-tab, beside cash packs that are
-- gone: Robux buys looks and passes directly, never cash). 2x Cash and
-- VIP, in the frame every screen shares.
--   * A pass is a card (UI/Components/PassCard; the owner's pick of
--     2026-11-12, concept store_passes_A, "match it 1:1"): a painted
--     picture of one of the game's cars beside its name, what it gives
--     listed with an icon a line, from ShopConfig's own words and numbers,
--     its Robux along its foot. The cards fill the store's panel; BUY sits
--     under the picked one; there is no stage.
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
local PassCard = require(UI:WaitForChild("Components"):WaitForChild("PassCard"))
local PassPoster = require(UI:WaitForChild("Components"):WaitForChild("PassPoster"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))

local Passes = {}

-- The cards and BUY in the panel, measured off the concept (its panel's
-- inner width is 955): the gap between the cards (a hairline down its
-- middle), the room over them, the gap to BUY. BUY's height is ours, not
-- the concept's 29: a finger needs Theme.minTarget.
local LAYOUT = {
	gap = 23 / 955,
	top = 9 / 955,
	buyGap = 13 / 955,
	buyTouch = 44,
	buyPc = 54,
}

-- The page as two leaning posters over the game, no panel round them (the
-- owner's pick of 2026-11-19, concept store9/passes_h_breakout: "liks this
-- but animate the purple smoke/car when u click a little"). The LocalPlayer
-- attribute `StorePasses` = "cards", set when the menu starts, brings back
-- the two cards in the store's panel that stood here until then.
local LOOK_ATTRIBUTE = "StorePasses"
-- The posters in the page's room: the room kept over them for 2x CASH's
-- smoke (of the room's height), under them, and between them (of the
-- room's width); BUY's height.
local POSTER = {
	over = 0.085,
	under = 0.02,
	gap = 0.022,
	buyTouch = 44,
	buyPc = 54,
}
-- 2x CASH's painting as layers, back to front, placed off the concept (the
-- car 0.35 to 0.82 of the card's width and 0.17 to 0.43 of its height; the
-- smoke from behind its rear wheels up past the card's top and right side),
-- and how each arrives (`enter`). The scene is the painting's own: the car
-- comes in a slide along the road, from where the road is far and small at
-- the card's left to its place, its tail out and coming round as it stops;
-- the big cloud rises from its rear tyres as it gets there, and the low
-- smoke is laid last. It plays once as the page comes up and again on a
-- tap. (It was a twitch of a few pixels on a tap, which the owner called
-- "pretty random/horrible": "make it lok like the car is sliding in or
-- something".) The knobs: how far away the car starts (`dx`, `dy`, `grow`),
-- how long its slide is (`seconds`), how far its tail is out (`turn`).
local DOUBLE_LAYERS: { PassPoster.Layer } = {
	{
		name = "SmokeBack",
		image = Make.art.passSmokeBack,
		x = 0.40,
		y = 0.41,
		w = 0.70,
		aspect = Make.art.passSmokeBackSize.X / Make.art.passSmokeBackSize.Y,
		-- (Where the cloud leaves the tyres: it rises from there.)
		anchor = Vector2.new(0.15, 0.9),
		enter = { dx = 0, dy = 0, grow = 0.4, turn = -4, clear = 1, wait = 0.38, seconds = 1.0, how = "swell" },
	},
	{
		name = "Car",
		image = Make.art.passDoubleCar,
		x = 0.60,
		y = 0.315,
		w = 0.50,
		aspect = Make.art.passDoubleCarSize.X / Make.art.passDoubleCarSize.Y,
		anchor = Vector2.new(0.5, 0.5),
		under = { image = Make.art.passDoubleShadow, box = Make.art.passDoubleShadowBox },
		enter = { dx = -0.25, dy = -0.05, grow = 0.58, turn = -7, clear = 1, wait = 0, seconds = 0.75, how = "slide" },
	},
	{
		name = "SmokeFront",
		image = Make.art.passSmokeFront,
		x = 0.45,
		y = 0.425,
		w = 0.36,
		aspect = Make.art.passSmokeFrontSize.X / Make.art.passSmokeFrontSize.Y,
		-- (Mirrored: thick at the rear tyre, thinning away behind the car.)
		flip = Make.art.passSmokeFrontSize,
		anchor = Vector2.new(1, 0.5),
		enter = { dx = 0, dy = 0, grow = 0.35, turn = 0, clear = 1, wait = 0.5, seconds = 0.8, how = "swell" },
	},
}
local SCENE: { [string]: string } = { double = Make.art.passDoubleScene, vip = Make.art.passVipScene }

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

-- Each pass's art.
local ART: { [string]: string } = { double = Make.art.passDouble, vip = Make.art.passVip }
-- The part of each picture shown (of its 512 x 382): closed in on the car,
-- which fills the picture's box as the concept's cars do.
local ART_RECT: { [string]: Rect } = {
	double = Rect.new(10, 62, 410, 362),
	vip = Rect.new(0, 78, 400, 378),
}

-- What a pass gives, a line each with its icon: 2x Cash in ShopConfig's own
-- words, VIP from the numbers the server uses.
local function perks(pass: ShopConfig.Pass): { PassCard.Line }
	if pass.id == "double" then
		return { { icon = Make.art.perkDouble, text = string.upper(pass.blurb) } }
	end
	local vip = ShopConfig.vip
	local paint = CosmeticsConfig.find(vip.paint)
	return {
		{ icon = Make.art.perkChat, text = string.upper(`{vip.tag} tag in chat`) },
		{ icon = Make.art.perkTag, text = `{math.floor(vip.discount * 100 + 0.5)}% OFF CARS AND PARTS` },
		{ icon = Make.art.perkCase, text = `+{Parts.money(vip.dailyCash)} CASH WITH EVERY DAILY CASE` },
		{ icon = Make.art.perkPaint, text = string.upper(`the {if paint then paint.name else "VIP"} paint`) },
	}
end

function Passes.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local first = listed()[1]
	local selected = if first then first.id else ORDER[1]
	local posters = player:GetAttribute(LOOK_ATTRIBUTE) ~= "cards"
	-- The posters whose scene has played since the page came up, and what
	-- plays the scenes of the posters standing now (the store's pages are
	-- built side by side on one rail, so the page coming up does not always
	-- build it).
	local arrived: { [string]: boolean } = {}
	local playScenes: (() -> ())? = nil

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
		-- Nothing at the foot but the action: the cards name the passes.
		subject = function()
			return "", ""
		end,
		starred = function()
			return nil
		end,
		star = function() end,
		form = function()
			return function(parent: Frame, width: number, _shade: boolean, _scroller: string?, height: number?): Types.Form
				local touch = shell.touch()
				local rtl = Loc.rtl()
				local list = listed()
				local full = height or 300
				local root = Make.frame(parent, "Passes")
				root.Size = UDim2.fromOffset(width, full)
				if posters then
					-- Two leaning posters side by side, as tall as the room
					-- less what 2x CASH's smoke rises into, their facing
					-- sides parallel and `gap` apart; narrower where the
					-- room is not wide enough for them at that height.
					local over = math.floor(full * POSTER.over + 0.5)
					local gap = math.floor(width * POSTER.gap + 0.5)
					local n = math.max(#list, 1)
					local h = full - over - math.floor(full * POSTER.under + 0.5)
					local function span(height: number): number
						local w = height * PassPoster.ASPECT
						return n * w - (n - 1) * (Make.bannerLean(height) - gap)
					end
					if span(h) > width then
						h = math.floor(h * width / span(h))
					end
					local w = math.floor(h * PassPoster.ASPECT)
					local step = w - Make.bannerLean(h) + gap
					local x0 = (width - span(h)) / 2
					local y0 = over + (full - over - h) / 2
					type Poster = { id: string, card: PassPoster.Card }
					local cards: { Poster } = {}
					local function paintNow()
						if not root.Parent then
							return
						end
						for _, p in cards do
							local pass = ShopConfig.passes[p.id]
							local mine = owns(p.id)
							local cost = robux(if pass then pass.robux else 0)
							p.card.set({
								picked = p.id == selected,
								word = if mine then "OWNED" else cost,
								owned = mine,
								buy = if mine then "✓ YOURS" else `BUY {cost}`,
							})
						end
					end
					for i, pass in list do
						local at = if rtl then n + 1 - i else i
						local card = PassPoster.new(root, {
							width = w,
							height = h,
							label = "PASS",
							-- "2x CASH": the multiplier's x stays small, as the concept has it.
							title = (string.gsub(string.upper(pass.name), "^(%d+)X ", "%1x ")),
							scene = SCENE[pass.id] or Make.art.passDoubleScene,
							layers = if pass.id == "double" then DOUBLE_LAYERS else nil,
							lines = perks(pass),
							buyHeight = if touch then POSTER.buyTouch else POSTER.buyPc,
							onBuy = function()
								if not shell.busy() then
									shell.sound("tap")
									page.action()
								end
							end,
						})
						card.root.Name = "Card_" .. pass.id
						card.root.Position = UDim2.fromOffset(
							math.floor(x0 + (at - 1) * step + w / 2),
							math.floor(y0 + h / 2)
						)
						-- (The picked card is drawn over the other.)
						card.root.ZIndex = if pass.id == selected then 2 else 1
						table.insert(cards, { id = pass.id, card = card })
						-- (Its scene plays once as the page comes up, not on
						-- every build of it: a refresh builds it again.)
						if not arrived[pass.id] then
							arrived[pass.id] = true
							card.arrive(false)
						end
						-- A tap picks the card and plays its painting's
						-- scene; the page is not built again for it, so the
						-- painting can move.
						shell.tap(card.root, nil, function()
							if selected ~= pass.id then
								selected = pass.id
								for _, p in cards do
									p.card.root.ZIndex = if p.id == selected then 2 else 1
								end
								paintNow()
							end
							shell.sound("tap")
							card.arrive(true)
						end, card.press)
						-- (BUY takes its own taps: the card under it does
						-- not answer them too.)
						shell.tap(card.buy.root, nil, function() end)
					end
					paintCards = paintNow
					playScenes = function()
						for _, p in cards do
							if p.card.root.Parent then
								arrived[p.id] = true
								p.card.arrive(false)
							end
						end
					end
					paintNow()
					return { root = root, fills = true }
				end
				-- Two cards either side of a hairline, BUY under the picked
				-- one and as wide as it (the concept's measures, as shares
				-- of the panel's inner width).
				local gap = math.floor(width * LAYOUT.gap + 0.5)
				local top = math.floor(width * LAYOUT.top + 0.5)
				local buyGap = math.floor(width * LAYOUT.buyGap + 0.5)
				local buyH = if touch then LAYOUT.buyTouch else LAYOUT.buyPc
				local cw = math.floor((width - gap) / 2)
				local h = math.max(full - top - buyGap - buyH, 120)
				local function cardX(i: number): number
					local x = (i - 1) * (cw + gap)
					return if rtl then width - x - cw else x
				end
				if #list > 1 then
					local rule = Make.frame(root, "Rule", Theme.color.line, 0.2)
					rule.Position = UDim2.fromOffset(math.floor(width / 2), top)
					rule.Size = UDim2.fromOffset(1, h)
				end
				type Piece = { id: string, index: number, poster: PassCard.Card }
				local pieces: { Piece } = {}
				for i, pass in list do
					local vip = pass.id == "vip"
					local poster = PassCard.new(root, {
						width = cw,
						height = h,
						label = "PASS",
						-- "2x CASH": the multiplier's x stays small, as the concept has it.
						title = (string.gsub(string.upper(pass.name), "^(%d+)X ", "%1x ")),
						-- The strip: the concept's green on 2x Cash, gold on VIP.
						color = if vip then Theme.color.gold else Theme.color.owned,
						art = ART[pass.id] or Make.art.passDouble,
						artRect = ART_RECT[pass.id],
						lines = perks(pass),
						rtl = rtl,
					})
					poster.root.Name = "Card_" .. pass.id
					poster.root.Position = UDim2.fromOffset(cardX(i), top)
					Motion.arrive(poster.root, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.04)
					table.insert(pieces, { id = pass.id, index = i, poster = poster })
					shell.tap(poster.root, nil, function()
						if selected ~= pass.id then
							selected = pass.id
							shell.sound("tap")
							shell.refresh()
						end
					end, poster.press)
				end
				local buy = Button.new(root, {
					text = "",
					kind = "primary",
					width = cw,
					height = buyH,
					style = { font = Theme.type.button.font, size = math.floor(buyH * 0.56) },
					sound = "",
					onActivated = function()
						if not shell.busy() then
							shell.sound("tap")
							page.action()
						end
					end,
				})
				buy.root.Name = "Buy"
				local placed = false
				local function paintNow()
					if not root.Parent then
						return
					end
					for _, p in pieces do
						local pass = ShopConfig.passes[p.id]
						local mine = owns(p.id)
						p.poster.set({
							picked = p.id == selected,
							word = if mine then "OWNED" else robux(if pass then pass.robux else 0),
							owned = mine,
						})
						if p.id == selected then
							local at = UDim2.fromOffset(cardX(p.index), top + h + buyGap)
							if placed then
								Motion.play(buy.root, Theme.motion.pick, { Position = at })
							else
								buy.root.Position = at
								placed = true
							end
							buy.setKind(if mine then "secondary" else "primary")
							buy.setEnabled(not mine)
							buy.setText(if mine then "✓ YOURS" else `BUY {robux(if pass then pass.robux else 0)}`)
						end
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
		-- BUY is the form's own, under the picked card.
		footless = true,
		-- The posters stand over the game with no panel round them.
		bleed = posters,
		stage = function(_frame: Frame, _touch: boolean): Page.Stage
			return { refresh = function() end, destroy = function() end }
		end,
		paint = function()
			local fn = paintCards
			if fn then
				fn()
			end
		end,
		shown = function()
			table.clear(arrived)
			local play = playScenes
			if play then
				play()
			end
		end,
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
