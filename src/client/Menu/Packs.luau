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
local Admin = require(Shared:WaitForChild("Admin"))
local AdminConfig = require(Shared:WaitForChild("AdminConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local UI = script.Parent.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local ItemPicture = require(UI:WaitForChild("Components"):WaitForChild("ItemPicture"))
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
	return `R$ {pass.robux}`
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

-- Everything in a pack, by name: what only it has first, the car leading.
function Packs.things(id: string): { Prize.Thing }
	local pack = ShopConfig.packs[id]
	local entry = ConfigLoader.catalog().cars[pack.car]
	local only: { Prize.Thing } = { { key = "car", name = string.upper(if entry then entry.displayName else pack.car), image = Make.art.packCar[id], only = true } }
	local rest: { Prize.Thing } = {}
	local cabin = GarageConfig.packs.cabin[id]
	if cabin then
		table.insert(only, { key = "cabin", name = cabin, image = Make.art.packCabin, only = true })
	end
	if id == "vip" then
		local vip = ShopConfig.vip
		table.insert(only, { key = "discount", name = `{math.floor(vip.discount * 100 + 0.5)}% OFF ALL CARS`, mark = "%", only = true })
		table.insert(only, { key = "daily", name = `+{Make.money(vip.dailyCash)} CASH DAILY`, image = Make.art.caseBox, only = true })
	end
	table.insert(rest, { key = "boost", name = `2x CASH {Packs.span(pack.boost)}`, image = Make.art.coin, only = false })
	for _, slot in GarageConfig.packs.order do
		local itemId = pack.look[slot]
		local item = if itemId then CosmeticsConfig.find(itemId) else nil
		local picture = if item then ItemPicture.of(item, BASE) else nil
		if item and picture then
			local sole = item.vipOnly == true
			table.insert(if sole then only else rest, { key = slot, name = Packs.partName(item, slot), picture = picture, only = sole })
		end
	end
	table.move(rest, 1, #rest, #only + 1, only)
	return only
end

-- The three a pack leads with on its PASSES card, and how many more there
-- are (the owner, 2026-12-22, of the card that listed all: "too crowded").
function Packs.lead(id: string): ({ string }, number)
	local all = Packs.things(id)
	local out: { string } = {}
	for _, key in GarageConfig.packs.lead[id] do
		for _, t in all do
			if t.key == key then
				table.insert(out, t.name)
			end
		end
	end
	return out, #all - #out
end

-- The pictures behind the first one, asked for as the store first opens:
-- fetched only when shown, a poster stood without its car for seconds.
local asked = false
local function ahead()
	if asked then
		return
	end
	asked = true
	task.spawn(function()
		local list: { Instance } = {}
		for _, id in ShopConfig.packOrder do
			for _, image in { Make.art.packScene[id].banner, Make.art.packScene[id].panel, Make.art.packScene[id].card, Make.art.packCar[id], Make.art.packFlame, Make.art.packCabin } do
				local i = Instance.new("ImageLabel")
				i.Image = image
				table.insert(list, i)
			end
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
	if show and show(id) then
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
		task.spawn(studioTry, shell, remotes, pass)
		return
	end
	-- Roblox's prompt is the confirm; the grant is the server's.
	MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, pass.passId)
end

return Packs
