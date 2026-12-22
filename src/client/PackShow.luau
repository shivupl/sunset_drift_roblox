--!strict
-- The STARTER and VIP packs' showroom (the owner, 2026-12-22: "please build
-- both packs. make sure you build a store page for them as well and make it
-- as appealing, interactive, cool as possible with effects etc"). A poster
-- on the store's PASSES opens it, and so does a pack's car in the
-- dealership.
--
-- It is the garage's view opened as a third thing (GarageView's "pack"
-- mode): the pack's real car in the pack's own place out of doors
-- (GarageConfig.packs, Garage/GarageStage), with the pack's real parts put on it by the garage's
-- own applier. It opens on the car as the factory made it and dresses it
-- (`open`): the camera goes to each part, the part goes on with its sound,
-- its tile fills; a tap on the car finishes it at once, and a pack already
-- seen this session opens dressed. Then a tile sends the camera to its part,
-- REV is held (real engine, real flames in the pack's colour), BEFORE takes
-- the pack off and puts it back, TEST DRIVE takes the car out.
--
-- BUY opens Roblox's own prompt, which is the confirm; the server grants
-- (ShopService, Economy.grantPack). In Studio a pass with no id is switched
-- by the server's testPass. The pass arriving while this is up is the
-- reveal, then the car is dressed again, now the player's.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local Client = script.Parent
local SpawnMenu = require(Client:WaitForChild("SpawnMenu"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local Packs = require(Client:WaitForChild("Menu"):WaitForChild("Packs"))
local Garage = Client:WaitForChild("Garage")
local GarageView = require(Garage:WaitForChild("GarageView"))
local GarageSounds = require(Garage:WaitForChild("GarageSounds"))
local Rev = require(Garage:WaitForChild("Rev"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Toast = require(UI:WaitForChild("Components"):WaitForChild("Toast"))
local Reveal = require(UI:WaitForChild("Components"):WaitForChild("RevealPlayer"))
local Screen = require(UI:WaitForChild("Screens"):WaitForChild("PackShow"))

local PackShow = {}

local OPEN_ATTRIBUTE = "GarageOpen"
-- Up in this showroom alone: the ADMIN button steps aside (it stood on the
-- list; its key still opens the panel).
local SHOWN_ATTRIBUTE = "PackShowOpen"
local DISPLAY_ORDER = 15
-- How the pack's things are drawn (Screens/PackShow LOOKS): four, on a chip,
-- while the owner chooses (2026-12-22: "for the boxes themselves, if there
-- are some other approaches you can try use also show and i can maybe
-- choose").
local LOOK_ATTRIBUTE = "PackBoxes"
local PASS_ATTRIBUTE: { [string]: string } = { starter = "PassStarter", vip = "PassVip" }
local DAY = 86400

local player = Players.LocalPlayer
local remotes: Folder? = nil
local gui: ScreenGui? = nil
local view: Screen.View? = nil
local toast: Toast.Show? = nil
local packId = ShopConfig.packOrder[1]
-- What is on the car now, slot by slot, and whether BEFORE has it off.
local on: { [string]: string } = {}
local before = false
local working = false
local seen: { [string]: boolean } = {}
-- Bumped by whatever ends an opening: a skip, another pack, leaving.
local run = 0
local opening = false
-- Where BACK goes: the dealership's car it came from, or the store.
local from: string? = nil
local after: { store: boolean, drive: string? } = { store = false, drive = nil }
local conns: { RBXScriptConnection } = {}
local againAt: { [string]: number } = {}

local function pack(): ShopConfig.Pack
	return ShopConfig.packs[packId]
end

local function owned(): boolean
	return player:GetAttribute(PASS_ATTRIBUTE[packId]) == true
end

local function hasCar(): boolean
	return Shop.ownsCar(string.split(tostring(player:GetAttribute("Cars") or ""), ","), pack().car)
end

local function carName(id: string): string
	local entry = ConfigLoader.catalog().cars[id]
	return string.upper(if entry then entry.displayName else id)
end

-- "2 WEEKS", "3 DAYS": a pack's 2x time in words.
local span = Packs.span

-- The 2x time the player has left: "13D 4H LEFT"; nil for none.
local function boostLeft(): string?
	local till = player:GetAttribute("CashBoostUntil")
	local left = if type(till) == "number" then till - Borrowed.now() else 0
	if left <= 0 then
		return nil
	end
	local d, h, m = left // DAY, left % DAY // 3600, left % 3600 // 60
	return if d > 0 then `{d}D {h}H LEFT` elseif h > 0 then `{h}H {m}M LEFT` else `{math.max(m, 1)}M LEFT`
end

local function perks(): { Screen.Perk }
	local p = pack()
	local pass = ShopConfig.passes[packId]
	local name = string.upper(pass.name)
	local onlyHere = `ONLY IN {name}`
	local boost = span(p.boost)
	local art = Make.painted[p.car]
	local out: { Screen.Perk } = {
		{ key = "car", name = carName(p.car), label = carName(p.car), under = onlyHere, only = true, image = if art then art.image else Make.art.packCar[packId] },
		{
			key = "boost",
			name = "2x CASH",
			label = `2x CASH {boost}`,
			under = (if owned() then boostLeft() else nil) or `FOR {boost}`,
			only = false,
			image = Make.art.coin,
		},
	}
	for _, slot in GarageConfig.packs.order do
		local id = p.look[slot]
		local item = if id then CosmeticsConfig.find(id) else nil
		if item then
			local n = Packs.partName(item, slot)
			local only = item.vipOnly == true
			table.insert(out, { key = slot, name = n, label = n, under = if only then onlyHere else nil, only = only, item = item })
		end
	end
	if packId == "vip" then
		local off = math.floor(ShopConfig.vip.discount * 100 + 0.5)
		table.insert(out, {
			key = "discount",
			name = `{off}% OFF`,
			label = "OFF ALL CARS",
			under = "ALL CARS",
			only = true,
			mark = `{off}%`,
			count = { to = off, say = function(n: number): string
				return `{math.floor(n + 0.5)}% OFF`
			end },
		})
		table.insert(out, {
			key = "daily",
			name = `+{Make.money(ShopConfig.vip.dailyCash)} CASH`,
			label = `+{Make.money(ShopConfig.vip.dailyCash)} CASH DAILY`,
			under = "WITH EVERY DAILY CASE",
			only = true,
			image = Make.art.caseBox,
			count = { to = ShopConfig.vip.dailyCash, say = function(n: number): string
				return `+{Make.money(math.floor(n + 0.5))} CASH`
			end },
		})
	end
	-- What only the pack has first, together.
	local sorted: { Screen.Perk } = {}
	for _, first in { true, false } do
		for _, perk in out do
			if perk.only == first then
				table.insert(sorted, perk)
			end
		end
	end
	return sorted
end

local function lookNow(): CarLook.Look
	if before then
		return {} :: any
	end
	local look = table.clone(on)
	-- (The pieces it comes without go as its tips go on: they are behind.)
	local off: { string } = pack().off or {}
	if on.exhaust then
		for _, slot in off do
			look[slot] = CarLook.OFF
		end
	end
	return look :: any
end

local function dress()
	local m = GarageView.preview()
	if m and m.Parent then
		local ok, err = pcall(CarCosmetics.apply :: any, m, lookNow(), pack().car)
		if not ok then
			warn(`[PackShow] dressing {pack().car}: {err}`)
		end
	end
end

local function attachRev()
	local m = GarageView.preview()
	if m and m.Parent then
		Rev.attach(m, pack().car, lookNow)
	end
end

-- The camera to a part, and what the part does there.
local function goTo(key: string)
	GarageView.focus(GarageConfig.packs.shots[key] or GarageConfig.FULL)
	if key == "exhaust" or key == "flame" then
		Rev.blip()
	elseif key == "car" then
		GarageView.flashHeadlights()
	end
end

-- The whole pack on, every tile filled, the car turning.
local function finish()
	run += 1
	opening = false
	seen[packId] = true
	before = false
	on = table.clone(pack().look)
	dress()
	local v = view
	if v then
		for _, perk in perks() do
			v.light(perk.key, true)
		end
		v.show("car")
		v.opened()
		v.paint()
	end
	GarageView.focus(GarageConfig.FULL)
end

-- The car from the factory to the pack, a part at a time.
local function open()
	run += 1
	local mine = run
	opening = true
	before = false
	-- (Not the factory paint: the Shabah leaves the factory black already.)
	on = { paint = GarageConfig.packs.opening.from[packId] } :: any
	dress()
	attachRev()
	local v = view
	if not v then
		return
	end
	local T = GarageConfig.packs.opening
	local function wait(seconds: number): boolean
		task.wait(seconds)
		return run == mine and view == v
	end
	GarageView.focus(GarageConfig.FULL)
	v.light("car")
	v.show("car")
	if not wait(T.first) then
		return
	end
	for _, slot in GarageConfig.packs.order do
		local id = pack().look[slot]
		if id then
			GarageView.focus(GarageConfig.packs.shots[slot] or GarageConfig.FULL)
			if not wait(T.travel) then
				return
			end
			on[slot] = id
			dress()
			local sound = GarageConfig.packs.sounds[slot]
			if sound then
				GarageSounds.play(sound)
			else
				Rev.blip()
			end
			v.light(slot)
			v.show(slot)
			if not wait(T.look) then
				return
			end
		end
	end
	GarageView.focus(GarageConfig.FULL)
	for _, perk in perks() do
		if perk.key == "boost" or perk.key == "discount" or perk.key == "daily" then
			v.light(perk.key)
			GarageSounds.play("tap")
			if not wait(T.tile) then
				return
			end
		end
	end
	GarageView.flashHeadlights()
	finish()
end

local function say(text: string, kind: string)
	local t = toast
	if t then
		t(text, kind)
	end
end

local function action(): RemoteFunction?
	local r = remotes
	local fn = if r then r:FindFirstChild("ShopAction") else nil
	return if fn and fn:IsA("RemoteFunction") then fn else nil
end

local function ask(...: any): { [string]: any }
	local fn = action()
	if not fn then
		return { status = "unavailable" }
	end
	local args = table.pack(...)
	local ok, reply = pcall(function(): any
		return fn:InvokeServer(table.unpack(args, 1, args.n))
	end)
	return if ok and type(reply) == "table" then reply else { status = "unavailable" }
end

local function driveAway()
	after = { store = false, drive = pack().car }
	GarageView.leave()
end

local function act()
	if working then
		return
	end
	if owned() then
		if hasCar() then
			GarageSounds.play("tap")
			driveAway()
		end
		return
	end
	GarageSounds.play("tap")
	local pass = ShopConfig.passes[packId]
	if pass.passId ~= 0 then
		MarketplaceService:PromptGamePassPurchase(player, pass.passId)
		return
	end
	if Packs.free(pass) then
		working = true
		local reply = ask("testPass", packId)
		working = false
		if reply.status ~= "done" then
			GarageSounds.play("error")
			say("The test purchase failed", "error")
		end
	end
end

-- A free test pack given back, to buy it again.
local function giveBack()
	working = true
	local reply = ask("testPass", packId)
	working = false
	GarageSounds.play(if reply.status == "done" then "tap" else "error")
end

local function testDrive()
	if working then
		return
	end
	if owned() then
		if Packs.free(ShopConfig.passes[packId]) then
			giveBack()
		end
		return
	end
	working = true
	local reply = ask("testDrive", pack().car)
	working = false
	if reply.status == "done" then
		GarageSounds.play("buy")
		driveAway()
		return
	end
	if reply.status == "again" and type(reply.wait) == "number" then
		againAt[pack().car] = os.clock() + reply.wait
	end
	GarageSounds.play("error")
	say(if reply.status == "again" then "Try this one again soon" else "The dealer is unavailable right now", "error")
	local v = view
	if v then
		v.paint()
	end
end

local function back()
	if working then
		return
	end
	GarageSounds.play("tap")
	local car = from
	if car and GarageView.turnInto("dealer", car) then
		return
	end
	after = { store = true, drive = nil }
	GarageView.leave()
end

local build: (dressed: boolean?) -> ()

local function pick(id: string)
	if id == packId or working then
		return
	end
	run += 1
	GarageSounds.play("tab")
	-- Under a quick black: another place, not the same one dressed again.
	working = true
	local g = gui
	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BackgroundTransparency = 1
	cover.BorderSizePixel = 0
	cover.Position = UDim2.fromScale(-0.5, -0.5)
	cover.Size = UDim2.fromScale(2, 2)
	cover.ZIndex = 50
	cover.Parent = g
	local info = TweenInfo.new(GarageConfig.packs.cover, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(cover, info, { BackgroundTransparency = 0 }):Play()
	task.wait(GarageConfig.packs.cover)
	working = false
	if not g or gui ~= g then
		cover:Destroy()
		return
	end
	packId = id
	GarageView.setPackRoom(GarageConfig.packs.rooms[id])
	GarageView.setCar(pack().car)
	build()
	local lifted = TweenService:Create(cover, info, { BackgroundTransparency = 1 })
	lifted.Completed:Once(function()
		cover:Destroy()
	end)
	lifted:Play()
end

local function tap(key: string)
	if opening then
		finish()
	end
	if before then
		before = false
		dress()
	end
	GarageSounds.play("tap")
	local v = view
	if v then
		v.show(key)
		v.paint()
	end
	goTo(key)
end

local function flip()
	if opening then
		finish()
	end
	before = not before
	dress()
	GarageSounds.play("spray")
	GarageView.focus(GarageConfig.FULL)
	local v = view
	if v then
		v.paint()
	end
end

-- Draws the screen for the pack picked and dresses its car (`dressed`: the
-- screen only changed size, so nothing is played again).
function build(dressed: boolean?)
	local g = gui
	if not g then
		return
	end
	local old = view
	view = nil
	if old then
		old.destroy()
	end
	local list: { { id: string, name: string } } = {}
	for _, id in ShopConfig.packOrder do
		table.insert(list, { id = id, name = string.upper(ShopConfig.passes[id].name) })
	end
	local look = player:GetAttribute(LOOK_ATTRIBUTE)
	local at = table.find(Screen.LOOKS, if type(look) == "string" then look else "") or 1
	local rig = ConfigLoader.catalog().cars[pack().car]
	local v = Screen.build(g, {
		touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true,
		packs = list,
		look = Screen.LOOKS[at],
		-- The owner picks: the chip is a tester's alone.
		turn = if Packs.tester()
			then {
				word = `LAYOUT {at}/{#Screen.LOOKS}`,
				act = function()
					if working or opening then
						return
					end
					GarageSounds.play("tab")
					player:SetAttribute(LOOK_ATTRIBUTE, Screen.LOOKS[at % #Screen.LOOKS + 1])
					build(true)
				end,
			}
			else nil,
		pack = packId,
		perks = perks(),
		base = (if rig then (rig :: any).paint else nil) or Color3.fromRGB(180, 182, 186),
		cash = function(): number
			local c = player:GetAttribute("Cash")
			return if type(c) == "number" then c else 0
		end,
		state = function()
			local mine = owned()
			local left = (againAt[pack().car] or 0) - os.clock()
			return {
				action = if mine then "DRIVE IT" else `R$ {ShopConfig.passes[packId].robux}`,
				owned = mine,
				ready = not mine or hasCar(),
				test = if mine then (if Packs.free(ShopConfig.passes[packId]) then "REMOVE" else nil) elseif left > 0 then Borrowed.clock(left) else "TEST DRIVE",
			}
		end,
		before = function()
			return before
		end,
		spot = function(key: string): Vector2?
			local sp = GarageConfig.packs.spots[key]
			return if sp then GarageView.spot(sp) else nil
		end,
		pick = pick,
		tap = tap,
		act = act,
		rev = function(down: boolean)
			if down and opening then
				finish()
			end
			Rev.hold(down)
		end,
		flip = flip,
		test = testDrive,
		skip = finish,
		back = back,
	})
	view = v
	toast = Toast.new(g, v.scale, 8)
	GarageView.setPanelOpen(true)
	GarageView.setPanelOffset(v.offset, true)
	GarageView.setPanelLift(GarageConfig.packs.lift)
	GarageView.setFraming(GarageConfig.packs.framing)
	if dressed or seen[packId] then
		attachRev()
		finish()
	else
		task.spawn(open)
	end
end

-- The pass has come while its showroom is up: the reveal, then the car is
-- dressed again, now the player's.
local function celebrate()
	run += 1
	opening = false
	GarageSounds.play("buy")
	local mine = packId
	Reveal.show({
		tier = "legendary",
		name = string.upper(ShopConfig.passes[mine].name),
		line = "YOURS",
		draw = function(tile: Frame)
			-- (The tile is white, for a plate; a car is cut out.)
			tile.BackgroundColor3 = Theme.color.panel
			local glow = Make.image(tile, "Glow", Make.art.glow, Theme.color.gold, 0.45)
			glow.Size = UDim2.fromScale(1, 1)
			local i = Make.image(tile, "Scene", Make.art.packCar[mine])
			i.ScaleType = Enum.ScaleType.Fit
			i.Size = UDim2.fromScale(1, 1)
		end,
		onOpen = function()
			Rev.blip()
		end,
		onDone = function()
			if gui and packId == mine then
				seen[mine] = nil
				build()
			end
		end,
	})
end

local function onEnter(_carId: string, _preview: Model)
	after = { store = false, drive = nil }
	working = false
	player:SetAttribute(OPEN_ATTRIBUTE, true)
	player:SetAttribute(SHOWN_ATTRIBUTE, true)
	SpawnMenu.close()
	SpawnMenu.setOpenButtonHidden(true)
	TouchControls.hide("pack")
	local g = Instance.new("ScreenGui")
	g.Name = "PackShow"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.ClipToDeviceSafeArea = false
	g.DisplayOrder = DISPLAY_ORDER
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	build()
	table.insert(conns, g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if gui == g then
			build(true)
		end
	end))
	-- A PC's keys: R held revs, BACKSPACE is BACK.
	table.insert(conns, UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		if input.KeyCode == GarageConfig.rev.key then
			Rev.hold(true)
		elseif input.KeyCode == Enum.KeyCode.Backspace then
			back()
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == GarageConfig.rev.key then
			Rev.hold(false)
		end
	end))
	local acc = 0
	table.insert(conns, RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		local v = view
		if acc >= 1 and v then
			acc = 0
			v.paint()
		end
	end))
end

local function onLeave()
	run += 1
	opening = false
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	Rev.detach()
	local v = view
	view = nil
	if v then
		v.destroy()
	end
	toast = nil
	local g = gui
	gui = nil
	if g then
		g:Destroy()
	end
	from = nil
	player:SetAttribute(OPEN_ATTRIBUTE, nil)
	player:SetAttribute(SHOWN_ATTRIBUTE, nil)
	SpawnMenu.setOpenButtonHidden(false)
	TouchControls.show("pack")
	GarageView.setPanelLift(0)
	GarageView.setFraming(1)
	local next = after
	after = { store = false, drive = nil }
	if next.drive then
		SpawnMenu.requestCar(next.drive)
	elseif next.store then
		SpawnMenu.openTab("passes")
	end
end

-- A pack's showroom, from anywhere; `car`: from the dealership, on that car
-- (BACK goes back to it). False when it could not open.
function PackShow.open(id: string, car: string?): boolean
	if not ShopConfig.packs[id] or gui then
		return false
	end
	packId = id
	GarageView.setPackRoom(GarageConfig.packs.rooms[id])
	if car and GarageView.mode() == "dealer" and GarageView.isOpen() then
		local went = GarageView.turnInto("pack", pack().car)
		from = if went then car else nil
		return went
	end
	from = nil
	return GarageView.visit(pack().car, "pack")
end

function PackShow.isOpen(): boolean
	return gui ~= nil
end

function PackShow.start(folder: Folder)
	remotes = folder
	-- A pack's test drive over: that car waits its turn before another.
	player:GetAttributeChangedSignal("TestDriveBack"):Connect(function()
		local raw = player:GetAttribute("TestDriveBack")
		local id = if type(raw) == "string" then string.match(raw, "^([%w_]+):") else nil
		if id then
			againAt[id] = os.clock() + ShopConfig.testDrive.again
		end
	end)
	GarageView.onPackEnter = onEnter
	GarageView.onPackLeave = onLeave
	SpawnMenu.onPack(PackShow.open)
	for id, name in PASS_ATTRIBUTE do
		player:GetAttributeChangedSignal(name):Connect(function()
			if gui and packId == id then
				if owned() then
					celebrate()
				else
					build(true)
				end
			end
		end)
	end
	for _, name in { "Cash", "Cars" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			local v = view
			if v then
				v.paint()
			end
		end)
	end
end

return PackShow
