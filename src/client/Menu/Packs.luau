--!strict
-- The STARTER and VIP packs as the store shows them: which are on sale to
-- this player, what is in each by name (UI/Components/Prize), and their one tap:
-- the pack's showroom, or, where that cannot open (you are a passenger),
-- Roblox's own prompt. TODAY (Menu/Today) and PASSES (Menu/Passes) share it.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local ModShow = require(Shared:WaitForChild("ModShow"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local Admin = require(Shared:WaitForChild("Admin"))
local AdminConfig = require(Shared:WaitForChild("AdminConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local OwnCar = require(UI:WaitForChild("OwnCar"))
local ItemPicture = require(UI:WaitForChild("Components"):WaitForChild("ItemPicture"))
local PackCar = require(UI:WaitForChild("Components"):WaitForChild("PackCar"))
local Prize = require(UI:WaitForChild("Components"):WaitForChild("Prize"))
local Page = require(script.Parent:WaitForChild("Page"))

local Packs = {}

local ATTRIBUTE: { [string]: string } = { starter = "PassStarter", vip = "PassVip" }
-- A finish and a flame are drawn on this silver, as on the shelf.
local BASE = Color3.fromHex("#A9ABAE")

export type Slide = { id: string, name: string, price: string, things: { Prize.Thing } }

-- A time as a pack words it.
function Packs.span(seconds: number): string
	local days = math.floor(seconds / 86400 + 0.5)
	if days % 7 == 0 then
		local weeks = days // 7
		return if weeks == 1 then "1 WEEK" else `{weeks} WEEKS`
	end
	return if days == 1 then "1 DAY" else `{days} DAYS`
end

function Packs.price(pass: ShopConfig.Pass): string
	return Make.robux(pass.robux)
end

-- One that can be bought now: made in the Creator Dashboard, or in Studio.
-- In Studio, or a playtest account (AdminConfig.testers; the server checks
-- it again before it gives anything).
function Packs.tester(): boolean
	return RunService:IsStudio() or Admin.tester(Players.LocalPlayer.UserId, AdminConfig)
end

-- Bought free, by the server's testPass: there is no pass to sell yet.
function Packs.free(pass: ShopConfig.Pass): boolean
	return pass.passId == 0 and Packs.tester()
end

function Packs.live(pass: ShopConfig.Pass): boolean
	return pass.passId ~= 0 or Packs.free(pass)
end

function Packs.owns(id: string): boolean
	return Players.LocalPlayer:GetAttribute(ATTRIBUTE[id]) == true
end

-- A part's name on its card: "CHAMPAGNE WHEELS".
function Packs.partName(item: CosmeticsConfig.Item, slot: string): string
	local short = GarageConfig.packs.names[item.id]
	if short then
		return short
	end
	local word = GarageConfig.packs.words[slot]
	return string.upper(item.name) .. (if word then " " .. word else "")
end

-- What sort of thing a name is, set lighter than the rest of it (SILVER
-- *paint*): its last word; none on a name of one word.
local function lastWord(name: string): string?
	return string.match(name, "^.+ (%S+)$")
end

-- The pack's car drawn as it is (OwnCar) where no photograph of it is made: the
-- Starter's, since the Kabris is in it. `word`: with those body mods on.
function Packs.car(id: string, word: string?): string?
	return if ModShow.of(id) then OwnCar.pack(id, word) else nil
end

-- Its body mods as a thing to have: how many, and the car in some of them.
function Packs.mods(id: string): Prize.Thing?
	local show = ModShow.of(id)
	if not show then
		return nil
	end
	local carId = ShopConfig.packs[id].car
	return {
		key = "mods",
		name = `{ModShow.count(carId)} {show.name}`,
		tail = show.name,
		image = Make.art.packCar[id],
		car = Packs.car(id, CarMods.encode(carId, show.face)),
		only = false,
	}
end

-- Everything in a pack, by name: what only it has first, the car leading.
function Packs.things(id: string): { Prize.Thing }
	local pack = ShopConfig.packs[id]
	local entry = ConfigLoader.catalog().cars[pack.car]
	local only: { Prize.Thing } = { { key = "car", name = string.upper(if entry then entry.displayName else pack.car), arabic = GarageConfig.packs.arabic[id], image = Make.art.packCar[id], car = Packs.car(id), only = true } }
	local rest: { Prize.Thing } = {}
	local cabin = GarageConfig.packs.cabin[id]
	if cabin then
		table.insert(only, { key = "cabin", name = cabin, tail = lastWord(cabin), image = Make.art.packCabin, only = true })
	end
	if id == "vip" then
		local vip = ShopConfig.vip
		table.insert(only, { key = "discount", name = `{math.floor(vip.discount * 100 + 0.5)}% OFF ALL CARS`, tail = "ALL CARS", mark = "%", only = true })
		table.insert(only, { key = "daily", name = `+{Make.money(vip.dailyCash)} CASH DAILY`, tail = "CASH DAILY", image = Make.art.caseBox, only = true })
	end
	local mods = Packs.mods(id)
	if mods then
		table.insert(rest, mods)
	end
	local span = Packs.span(pack.boost)
	table.insert(rest, { key = "boost", name = `2x CASH {span}`, tail = span, image = Make.art.coin, only = false })
	for _, slot in GarageConfig.packs.order do
		local itemId = pack.look[slot]
		local item = if itemId then CosmeticsConfig.find(itemId) else nil
		local picture = if item then ItemPicture.of(item, if slot == "finish" then GarageConfig.packs.finishOn else BASE) else nil
		if item and picture then
			local sole = item.vipOnly == true
			local name = Packs.partName(item, slot)
			table.insert(if sole then only else rest, { key = slot, name = name, tail = lastWord(name), picture = picture, only = sole })
		end
	end
	table.move(rest, 1, #rest, #only + 1, only)
	return only
end

-- Every picture the packs have in the store. Client AheadPlan fetches them
-- soon after joining; `ahead` asks again as the store first opens, for
-- whoever is quicker (fetched only when shown, a poster stood without its
-- car for seconds).
function Packs.pictures(): { string }
	local out: { string } = {}
	for _, id in ShopConfig.packOrder do
		local scene = Make.art.packScene[id]
		local own: { string } = { scene.banner, scene.panel, scene.card, Make.art.packTab[id] }
		local apart = scene.apart
		if apart then
			table.insert(own, apart.parts)
			for _, image in apart.bare do
				table.insert(own, image)
			end
		end
		for _, image in own do
			table.insert(out, image)
		end
		for _, image in { Make.art.packCar[id], Make.art.packFlame, Make.art.packDrift, Make.art.chipSoft, Make.art.coin, Make.art.caseBox, Make.art.packCardMask, Make.art.packCardEdge, Make.art.packTabMask, Make.art.todayBannerMask, Make.art.todayBannerEdge, Make.art.todaySetMask, Make.art.todaySetEdge } do
			table.insert(out, image)
		end
	end
	return out
end

-- TODAY's banner, which the store opens on (Ahead.keep): a few megabytes.
function Packs.banner(): { string }
	local out: { string } = { Make.art.todayBannerMask, Make.art.todayBannerEdge, Make.art.todaySetEdge }
	for _, id in ShopConfig.packOrder do
		local scene = Make.art.packScene[id]
		table.insert(out, scene.banner)
		local apart = scene.apart
		if apart then
			table.insert(out, apart.bare.banner)
			table.insert(out, apart.parts)
		end
	end
	return out
end

-- PASSES' two cards, one tap from it: kept only while the store is up
-- (Ahead.hold), being larger.
function Packs.cards(): { string }
	local out: { string } = { Make.art.packCardMask, Make.art.packCardEdge }
	for _, id in ShopConfig.packOrder do
		local scene = Make.art.packScene[id]
		table.insert(out, scene.card)
		if scene.apart then
			table.insert(out, scene.apart.bare.card)
		end
	end
	return out
end

local asked = false
local function ahead()
	if asked then
		return
	end
	asked = true
	task.spawn(function()
		local list: { Instance } = {}
		for _, image in Packs.pictures() do
			local i = Instance.new("ImageLabel")
			i.Image = image
			table.insert(list, i)
		end
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
	end)
end

-- The packs on sale to this player, in the store's order.
function Packs.slides(): { Slide }
	ahead()
	local out: { Slide } = {}
	for _, id in ShopConfig.packOrder do
		local pass = ShopConfig.passes[id]
		if pass and Packs.live(pass) and not Packs.owns(id) then
			table.insert(out, { id = id, name = string.upper(pass.name), price = Packs.price(pass), things = Packs.things(id) })
		end
	end
	return out
end

local function studioTry(shell: Page.Shell, remotes: Folder, pass: ShopConfig.Pass)
	local fn = remotes:FindFirstChild("ShopAction")
	if not fn or not fn:IsA("RemoteFunction") then
		return
	end
	local ok, reply = pcall(function()
		return fn:InvokeServer("testPass", pass.id)
	end)
	if ok and type(reply) == "table" and reply.status == "done" then
		shell.sound("buy")
		shell.toast(`Test: {pass.name} switched (no Robux)`, "done")
	else
		shell.toast("The test purchase failed", "error")
	end
	shell.refresh()
end

-- A tap on a pack anywhere in the store.
function Packs.open(shell: Page.Shell, remotes: Folder, id: string)
	local pass = ShopConfig.passes[id]
	if not pass then
		return
	end
	-- The showroom has the menu closed behind it as it opens.
	local show = shell.hooks.pack
	if show then
		-- When it cannot open, the view says why. (It asked for the purchase
		-- then, until 2026-12-23: only the price does that.)
		show(id)
		return
	end
	Packs.buy(shell, remotes, id)
end

-- The purchase itself, with no showroom between.
function Packs.buy(shell: Page.Shell, remotes: Folder, id: string)
	local pass = ShopConfig.passes[id]
	if not pass or Packs.owns(id) then
		return
	end
	if pass.passId == 0 then
		-- No pass in the Creator Dashboard yet, so Roblox has no prompt to
		-- show: this sheet asks in its place, and gives the pack free.
		shell.item({
			kind = "PACK",
			name = string.upper(pass.name),
			tier = "legendary",
			color = Theme.color.gold,
			price = 0,
			priceText = Packs.price(pass),
			priceKind = "robux",
			action = "BUY (TEST, FREE)",
			enabled = true,
			preview = function(box: Frame): (() -> ())?
				if PackCar.has(id) then
					PackCar.alone(box, id)
					return function() end
				end
				local i = Make.image(box, "Car", Make.art.packCar[id])
				i.ScaleType = Enum.ScaleType.Fit
				i.AnchorPoint = Vector2.new(0.5, 0.5)
				i.Position = UDim2.fromScale(0.5, 0.5)
				i.Size = UDim2.fromScale(0.92, 0.92)
				return function() end
			end,
		}, {
			act = function()
				studioTry(shell, remotes, pass)
			end,
		})
		return
	end
	-- Roblox's prompt is the confirm; the grant is the server's.
	MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, pass.passId)
end

return Packs
