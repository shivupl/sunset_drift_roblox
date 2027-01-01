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
-- and the VIP's car shoots its flames by itself now and then as it turns
-- (GarageConfig.packs.flames). No test drive (the owner, 2026-12-22), and no
-- REV or BEFORE (the owner, 2026-12-23: "remove the rev/before buttons").
--
-- BUY opens Roblox's own prompt, which is the confirm; the server grants
-- (ShopService, Economy.grantPack). In Studio a pass with no id is switched
-- by the server's testPass. The pass arriving while this is up is the
-- reveal, then the car is dressed again, now the player's.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local ModShow = require(Shared:WaitForChild("ModShow"))

local Client = script.Parent
local SpawnMenu = require(Client:WaitForChild("SpawnMenu"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local Packs = require(Client:WaitForChild("Menu"):WaitForChild("Packs"))
local Garage = Client:WaitForChild("Garage")
local GarageView = require(Garage:WaitForChild("GarageView"))
local ModsPlay = require(Garage:WaitForChild("ModsPlay"))
local GarageSounds = require(Garage:WaitForChild("GarageSounds"))
local Rev = require(Garage:WaitForChild("Rev"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Toast = require(UI:WaitForChild("Components"):WaitForChild("Toast"))
local PackCar = require(UI:WaitForChild("Components"):WaitForChild("PackCar"))
local Reveal = require(UI:WaitForChild("Components"):WaitForChild("RevealPlayer"))
local Screen = require(UI:WaitForChild("Screens"):WaitForChild("PackShow"))

local PackShow = {}

local OPEN_ATTRIBUTE = "GarageOpen"
-- Up in this showroom alone: the ADMIN button steps aside (it stood on the
-- list; its key still opens the panel).
local SHOWN_ATTRIBUTE = "PackShowOpen"
local DISPLAY_ORDER = 15
local PASS_ATTRIBUTE: { [string]: string } = { starter = "PassStarter", vip = "PassVip" }
local DAY = 86400

local player = Players.LocalPlayer
local remotes: Folder? = nil
local gui: ScreenGui? = nil
local view: Screen.View? = nil
local toast: Toast.Show? = nil
local packId = ShopConfig.packOrder[1]
-- The pack it was opened on, which says whether the others are offered.
local entered = packId
-- What is on the car now, slot by slot.
local on: { [string]: string } = {}
local working = false
local seen: { [string]: boolean } = {}
-- Bumped by whatever ends an opening: a skip, another pack, leaving.
local run = 0
local opening = false
-- The reveal of a pack just bought is up.
local celebrating = false
-- When the car may next shoot its flames by itself (os.clock; 0: not set).
local flameAt = 0
-- Where BACK goes: the dealership's car or the garage's it came from
-- (`ready` runs first), or the store.
type From = { mode: GarageView.Mode, car: string, ready: (() -> ())? }
local from: From? = nil
local after: { store: boolean, drive: string? } = { store = false, drive = nil }
local conns: { RBXScriptConnection } = {}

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
	local arabic = GarageConfig.packs.arabic[packId]
	local named = carName(p.car) .. (if arabic then " " .. arabic else "")
	local out: { Screen.Perk } = {
		{ key = "car", name = named, label = named, under = onlyHere, only = true, image = if art then art.image else Make.art.packCar[packId], car = Packs.car(packId) },
		{
			key = "boost",
			name = "2x CASH",
			label = `2x CASH {boost}`,
			under = (if owned() then boostLeft() else nil) or `FOR {boost}`,
			only = false,
			image = Make.art.coin,
		},
	}
	local mods = Packs.mods(packId)
	if mods then
		table.insert(out, 2, { key = "mods", name = mods.name, label = mods.name, under = mods.name, only = false, image = mods.image, car = mods.car })
	end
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
	local cabin = GarageConfig.packs.cabin[packId]
	if cabin then
		table.insert(out, 2, { key = "cabin", name = cabin, label = cabin, under = onlyHere, only = true, image = Make.art.packCabin })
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
		local seat = m:FindFirstChild("DriverSeat", true)
		if GarageConfig.packs.cabin[packId] and seat and seat:IsA("BasePart") and not seat:FindFirstChild("CabinLight") then
			local c = GarageConfig.packs.cabinLight
			local at = Instance.new("Attachment")
			at.Name = "CabinLight"
			at.Position = c.at
			local l = Instance.new("PointLight")
			l.Brightness, l.Range, l.Color = c.brightness, c.range, c.color
			l.Shadows = true
			l.Parent = at
			at.Parent = seat
		end
	end
end

local function attachRev()
	local m = GarageView.preview()
	if m and m.Parent then
		Rev.attach(m, pack().car, lookNow)
	end
end

-- The car's own flames, now and then, while its tail is in the picture (the
-- owner, 2026-12-23: "for the vip - have it shoot flames every now and then
-- while inspecting/rotation"): a blip of the engine and the exhaust's burst.
local function breathe()
	local F = GarageConfig.packs.flames[packId]
	if not F or opening or celebrating or working or Motion.calm() then
		flameAt = 0
		return
	end
	local now = os.clock()
	if flameAt == 0 then
		flameAt = now + F.first
	elseif now >= flameAt then
		local m, camera = GarageView.preview(), workspace.CurrentCamera
		if not m or not m.Parent or not camera or not on.flame then
			return
		end
		local at = m:GetPivot()
		local toEye = (camera.CFrame.Position - at.Position) * Vector3.new(1, 0, 1)
		if toEye.Magnitude > 0.01 and (-at.LookVector):Dot(toEye.Unit) >= math.cos(math.rad(F.within)) then
			Rev.blip()
			flameAt = now + F.every.Min + math.random() * (F.every.Max - F.every.Min)
		end
	end
end

-- The mods show (Garage/ModsPlay): begun by itself once the car stands
-- finished, and by its card; over after one turn, and by any other card. A hand
-- on the car does not end it.
local modSpot: GarageConfig.Spot? = nil
local function endMods(back: boolean)
	modSpot = nil
	if ModsPlay.playing() then
		ModsPlay.stop(back)
		GarageView.spin(nil)
	end
end
local function startMods()
	local show = ModShow.of(packId)
	if not show or ModsPlay.playing() then
		return
	end
	GarageView.focus(GarageConfig.FULL)
	ModsPlay.start(packId, pack().car, GarageView.preview, lookNow, function(name: string, spot: GarageConfig.Spot)
		modSpot = spot
		local v = view
		if v then
			-- (The whole car is called as its card is, the count with it.)
			local mods = Packs.mods(packId)
			v.name(if name == show.name and mods then mods.name else name)
		end
	end, function()
		-- (Over: the car itself, as it stood before.)
		modSpot = nil
		GarageView.spin(nil)
		local v = view
		if v then
			v.show("car")
		end
	end)
end

-- The camera to a part, and what the part does there.
local function goTo(key: string)
	GarageView.focus(GarageConfig.packs.shots[key] or GarageConfig.FULL)
	if key == "exhaust" or key == "flame" then
		Rev.blip()
		flameAt = 0
	elseif key == "car" then
		GarageView.flashHeadlights()
	end
end

-- The whole pack on, every tile filled, the car turning.
local function finish()
	endMods(false)
	run += 1
	local mine = run
	opening = false
	seen[packId] = true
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
	local show = ModShow.of(packId)
	if show then
		task.delay(show.after, function()
			if run == mine and view == v and v and not celebrating then
				v.show("mods")
				startMods()
			end
		end)
	end
end

-- The car from the factory to the pack, a part at a time.
local function open()
	endMods(false)
	run += 1
	local mine = run
	opening = true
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
	if GarageConfig.packs.cabin[packId] then
		goTo("cabin")
		if not wait(T.travel) then
			return
		end
		v.light("cabin")
		v.show("cabin")
		if not wait(T.cabin) then
			return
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
	if working or not owned() or not Packs.free(ShopConfig.passes[packId]) then
		return
	end
	working = true
	local reply = ask("testPass", packId)
	working = false
	GarageSounds.play(if reply.status == "done" then "tap" else "error")
end

local function back()
	if working then
		return
	end
	GarageSounds.play("tap")
	local was = from
	if was then
		local ready = was.ready
		if ready then
			ready()
		end
		if GarageView.turnInto(was.mode, was.car) then
			return
		end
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
	endMods(false)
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
	if not g or gui ~= g then
		working = false
		cover:Destroy()
		return
	end
	packId = id
	GarageView.setPackRoom(GarageConfig.packs.rooms[id])
	GarageView.setCar(pack().car)
	if gui ~= g then
		-- Left meanwhile (Esc): the screen and its cover are gone.
		working = false
		return
	end
	build()
	-- The room and the car are there when the cover lifts.
	GarageView.settle()
	working = false
	if gui ~= g then
		return
	end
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
	run += 1 -- (the show does not begin by itself after a tap)
	GarageSounds.play("tap")
	local v = view
	if key == "mods" then
		if ModsPlay.playing() then
			ModsPlay.again()
		elseif v then
			v.show(key)
			startMods()
		end
		return
	end
	endMods(true)
	if v then
		v.show(key)
		v.paint()
	end
	goTo(key)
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
	if GarageConfig.packs.switch[entered] then
		for _, id in ShopConfig.packOrder do
			table.insert(list, { id = id, name = string.upper(ShopConfig.passes[id].name) })
		end
	end
	local rig = ConfigLoader.catalog().cars[pack().car]
	local v = Screen.build(g, {
		touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true,
		packs = list,
		pack = packId,
		perks = perks(),
		base = (if rig then (rig :: any).paint else nil) or Color3.fromRGB(180, 182, 186),
		cash = function(): number
			local c = player:GetAttribute("Cash")
			return if type(c) == "number" then c else 0
		end,
		state = function()
			local mine = owned()
			return {
				action = if mine then "DRIVE IT" else Make.robux(ShopConfig.passes[packId].robux),
				owned = mine,
				ready = not mine or hasCar(),
				remove = mine and Packs.free(ShopConfig.passes[packId]),
			}
		end,
		spot = function(key: string): Vector2?
			local sp = if key == "mods" then modSpot else GarageConfig.packs.spots[key]
			return if sp then GarageView.spot(sp) else nil
		end,
		pick = pick,
		tap = tap,
		act = act,
		remove = giveBack,
		skip = finish,
		back = back,
	})
	view = v
	toast = Toast.new(g, v.scale, 8)
	GarageView.setPanelOpen(true)
	GarageView.setPanelOffset(0, true)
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
	endMods(false)
	run += 1
	opening = false
	celebrating = true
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
			if PackCar.has(mine) then
				PackCar.alone(tile, mine)
				return
			end
			local i = Make.image(tile, "Scene", Make.art.packCar[mine])
			i.ScaleType = Enum.ScaleType.Fit
			i.Size = UDim2.fromScale(1, 1)
		end,
		onOpen = function()
			Rev.blip()
		end,
		onDone = function()
			celebrating = false
			if gui and packId == mine then
				seen[mine] = nil
				build()
			end
		end,
	})
end

-- Roblox's player list takes clicks in a strip at a PC's top right, which no
-- capture shows: a button under it did nothing (2026-12-22). Off while the
-- showroom is open, as in the dealership and the garage.
local listWas: boolean? = nil
local function playerList(on: boolean)
	if not on and listWas == nil then
		listWas = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
	elseif on and listWas ~= nil then
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, listWas)
		listWas = nil
	end
end

local function onEnter(_carId: string, _preview: Model)
	playerList(false)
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
	-- A PC's key: BACKSPACE is BACK.
	table.insert(conns, UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == Enum.KeyCode.Backspace then
			back()
		end
	end))
	table.insert(conns, RunService.RenderStepped:Connect(function()
		ModsPlay.step(GarageView.facing())
		if ModsPlay.playing() then
			GarageView.spin(ModsPlay.spin())
		end
	end))
	flameAt = 0
	local acc = 0
	table.insert(conns, RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		breathe()
		local v = view
		if acc >= 1 and v then
			acc = 0
			v.paint()
		end
	end))
end

local function onLeave()
	playerList(true)
	endMods(false)
	run += 1
	opening = false
	celebrating = false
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
		SpawnMenu.backToStore()
	end
end

-- A pack's showroom, from anywhere; `car`: from the dealership or the
-- garage, with that car up (BACK goes back to it, `ready` called just before:
-- the garage has the item it left on tried on again). False when it could
-- not open.
function PackShow.open(id: string, car: string?, ready: (() -> ())?): boolean
	if not ShopConfig.packs[id] or gui then
		return false
	end
	packId, entered = id, id
	GarageView.setPackRoom(GarageConfig.packs.rooms[id])
	local mode: GarageView.Mode = GarageView.mode()
	if car and mode ~= "pack" and GarageView.isOpen() then
		local went = GarageView.turnInto("pack", pack().car)
		local here: From = { mode = mode :: GarageView.Mode, car = car, ready = ready }
		from = if went then here else nil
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
