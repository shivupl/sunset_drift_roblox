--!strict
-- The welcome: a new player's first two choices, before the menu. The
-- owner, 2026-11-11, of two reference recordings (DRIVE: Highway and
-- Driving Empire, whose first screen is "Choose a starter vehicle to
-- begin!"): "i like a lot of the aspects of these games ... for mine i
-- want a couple things 1. chose starter car 2. a license plate 'roll', a
-- user selects what country plate they want for their first plate and
-- then its like an rng thing to get a plate ... it rolls".
--
--   1. CHOOSE YOUR STARTER CAR: the three of ShopConfig.starters parked on
--      the highway's shoulder, one painted scene across the whole screen
--      with a name plate under each car (UI/Screens/WelcomeCars: the
--      owner's pick of 2026-11-12, concept welcome_push_H). A tap picks
--      one; the action says which and takes it (two taps: the pick is for
--      good). Its plate then stands alone under THE KAMRI IS YOURS. Before
--      that pick the three were cards in the panel (photo, name, drive),
--      the car picked standing alone in a glow, as Driving Empire's does:
--      the LocalPlayer attribute WelcomeCars = "cards" brings them back.
--   2. ROLL YOUR FIRST PLATE: the four plate styles as plates. A tap picks
--      a country, with the roll's shares for it shown (PlateConfig.roll:
--      free, once, never sold); ROLL spins a reel of that country's plates
--      that stops on the one the server rolled, which is the player's
--      alone and goes on the car. DRIVE then spawns the starter. Since
--      2026-11-13 it is rolled in the starter cars' own scene, beside the
--      car just taken, which stays on the road for it (UI/Screens/
--      WelcomePlate: the owner's pick of the flow round's three frames). It
--      was a panel over the dimmed game, cut to from the dark the car had
--      driven into: the LocalPlayer attribute WelcomePlate = "panel" brings
--      that back, and it is what is drawn if the scene cannot be.
--      ("row": the scene's pane with its first build's one row of four
--      narrow cards, not the two by two the pane has had since the same day.)
--
-- Both are free and both are the server's: ShopAction "starter" and
-- PlateAction "roll" decide; this draws. Where the plate is rolled beside
-- the car in its scene, the starter is asked for only when ROLL is tapped
-- (or the welcome ends without a roll): until then the plate step's title is
-- the way back to the cars, and a car not yet the player's can still be
-- swapped for another (the owner, 2026-11-13: "include a back button here"). A player with one step done
-- already (a profile from before, a roll that could not be saved) gets
-- only the other; with both done, the menu opens as it always did.
-- In the menu's own look (Kit, Parts, the shelf's wash), no new skin.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local PlateConfig = require(Shared:WaitForChild("PlateConfig"))
local PlateText = require(Shared:WaitForChild("PlateText"))
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local EngineSounds = require(Shared:WaitForChild("EngineSounds"))
local DriftStyles = require(Shared:WaitForChild("DriftStyles"))

local Client = script.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Hover = require(Client:WaitForChild("Hover"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local Parts = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))
local GarageSounds = require(Client:WaitForChild("Garage"):WaitForChild("GarageSounds"))
local Shelf = require(Client:WaitForChild("Menu"):WaitForChild("Shelf"))
local WelcomeCars = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("WelcomeCars"))
local WelcomePlate = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("WelcomePlate"))
local Sound = require(Client:WaitForChild("UI"):WaitForChild("Sound"))

local Welcome = {}

-- Over the menu (20) and the top bar, under the garage view's fade (50).
local DISPLAY_ORDER = 45
-- How long the welcome waits for the profile before giving the menu.
local PROFILE_WAIT = 20
-- The world behind: dimmed this much and blurred to this size.
local DIM, BLUR = 0.3, 18

-- A phone's and a PC's measures, drawing pixels: the panel, a car card's
-- and a plate card's height, text sizes, the reel's plate.
local SIZES = {
	touch = { w = 700, h = 318, pad = 14, gap = 10, title = 20, carH = 176, plateH = 104, name = 15, button = 46, buttonText = 16, chipH = 20, chipText = 10, reelW = 250, reelPlate = 62, radius = 14 },
	pc = { w = 960, h = 520, pad = 24, gap = 16, title = 30, carH = 300, plateH = 236, name = 22, button = 58, buttonText = 21, chipH = 26, chipText = 12, reelW = 380, reelPlate = 92, radius = 18 },
}
-- Seconds the picked car stands alone before the plates come (the cards;
-- the scene's own exit is WelcomeCars' LIVE.leave).
local REVEAL_SECONDS = 1.6
-- The starter step's older look, the cards in the panel, when the
-- LocalPlayer has this attribute set to "cards"; unset, the painted scene.
local CARS_ATTRIBUTE = "WelcomeCars"
-- The plate step's older look, the panel over the dimmed game, when the
-- LocalPlayer has this attribute set to "panel"; unset, beside the car in
-- the starter cars' scene ("row": there, with the cards four across).
local PLATE_ATTRIBUTE = "WelcomePlate"
-- A picked starter is heard starting (the shared starter sound of
-- CarConfig.effects.engineAudio), at this share of its volume in a drive:
-- it is a menu's answer, not a car you are sitting in.
local STARTER_GAIN = 0.55
-- A starter driving off the scene is heard pulling away: its own engine's
-- second recording on the gas (EngineSounds), rising from `from` to
-- `to` of its speed and dying away over `seconds`, at `gain` of its volume
-- in a drive (`others`: the two that are not the player's, quieter still).
-- Set by nobody's ear yet: the owner's to judge.
local PULL = { gain = 0.5, others = 0.6, from = 0.7, to = 1.5, seconds = 1.3 }

-- Each style's plate on its card.
local SAMPLES: { [string]: string } = {
	SA = "SA:ABJ-1234",
	DU = "DU:A-12345",
	AD = "AD:20-10234",
	KW = "KW:10-23456",
}

local MESSAGES: { [string]: string } = {
	unavailable = "That didn't save. Try again in a moment",
	busy = "One moment, then try again",
}

-- Motion (the owner, 2026-11-11, of the starter car's reveal: "i really
-- like the small effect/animations you have after you select the car ...
-- continue to overall enhance the UI and fluidity of the whole
-- experience"). Seconds.
--   PRESS       a button dipping under a press and coming back.
--   PAGE_OUT, PAGE_IN  a step's content leaving to the left and the next
--               coming from the right (pageFrom: how far right it starts,
--               as a share of the panel's width).
--   HEAD_POP    the head's words landing when they announce something won.
--   COVER_IN, COVER_OUT  the hand-off to the first drive: the screen goes
--               dark as the panel leaves, and lifts once you are in the car
--               (seatWait: how long it waits for that at most).
local PRESS = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PAGE_OUT = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local PAGE_IN = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PAGE_FROM = 0.3
local HEAD_POP = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local COVER_IN = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local COVER_OUT = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SEAT_WAIT = 6

local open = false

function Welcome.isOpen(): boolean
	return open
end

local function invoke(remotes: Folder, name: string, ...: any): any
	local fn = remotes:FindFirstChild(name)
	if not fn or not fn:IsA("RemoteFunction") then
		return { status = "unavailable" }
	end
	local args = table.pack(...)
	local ok, reply = pcall(function()
		return fn:InvokeServer(table.unpack(args, 1, args.n))
	end)
	return if ok and type(reply) == "table" then reply else { status = "unavailable" }
end

-- A plate as a player reads it, with its country: "KSA ABJ 1234".
local function shown(key: string): string
	local typed = PlateText.typed(key) or key
	local code = PlateText.styleOf(key)
	for _, st in PlateText.STYLES do
		if st.code == code then
			return `{st.name} {typed}`
		end
	end
	return typed
end

type Button = { root: ImageButton, set: (text: string, live: boolean, color: Color3?) -> () }

-- The action: the kit's slanted button, green to go, sodium for the roll.
local function button(parent: GuiObject, h: number, text: number, onClick: () -> ()): Button
	local b = Instance.new("ImageButton")
	b.Name = "Action"
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Image = Art.button
	b.ScaleType = Enum.ScaleType.Slice
	b.SliceCenter = Art.buttonSlice
	b.SliceScale = h / Art.buttonH
	-- From its middle, so it dips evenly under a press.
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, 0.5)
	b.Size = UDim2.new(1, 0, 0, h)
	local label = Kit.text(b, "Label", "", text, Enum.FontWeight.Heavy, true)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	local dip = Instance.new("UIScale")
	dip.Parent = b
	b.Parent = parent
	local live, base = false, Kit.C.go
	local function press(down: boolean)
		TweenService:Create(dip, PRESS, { Scale = if down and live then Shelf.DOWN else 1 }):Play()
	end
	b.MouseButton1Down:Connect(function()
		press(true)
	end)
	b.MouseButton1Up:Connect(function()
		press(false)
	end)
	b.MouseLeave:Connect(function()
		press(false)
	end)
	local function tint(over: boolean)
		b.ImageColor3 = if live and over then base:Lerp(Color3.new(1, 1, 1), 0.18) else base
	end
	b.Activated:Connect(function()
		if live then
			onClick()
		end
	end)
	Hover.watch(b, tint)
	return {
		root = b,
		set = function(words: string, on: boolean, color: Color3?)
			live = on
			base = if on then (color or Kit.C.go) else Kit.C.off
			label.Text = words
			label.TextColor3 = if not on then Kit.C.tabInk elseif color then Parts.C.buyInk else Kit.C.goInk
			b.ImageTransparency = if on then 0 else 0.55
			tint(false)
		end,
	}
end

-- Runs the welcome's steps the player still has, then `spawn(carId)` with
-- the starter just picked, or `menu()` when there was nothing to pick (or
-- only the plate).
function Welcome.run(remotes: Folder, spawn: (carId: string) -> (), menu: () -> ())
	local player = Players.LocalPlayer
	local waited = 0
	while player:GetAttribute("ProfileReady") ~= true and waited < PROFILE_WAIT do
		waited += task.wait(0.1)
	end
	local needCar = player:GetAttribute("Starter") == ""
	local needPlate = player:GetAttribute("PlateRolled") == false
	if player:GetAttribute("ProfileReady") ~= true or not (needCar or needPlate) then
		menu()
		return
	end

	open = true
	local touch = Kit.isTouch()
	local m = if touch then SIZES.touch else SIZES.pc
	local still = Shelf.calm()
	-- Roblox's own touch controls draw over any PlayerGui: hidden while this
	-- is up (TouchControls; the drive that starts under it keeps them hidden).
	TouchControls.hide("welcome")

	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaWelcome"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = DISPLAY_ORDER
	-- The world behind, dimmed; a button, so nothing under it is pressed.
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.AutoButtonColor = false
	scrim.Text = ""
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Color3.new(0, 0, 0)
	scrim.BackgroundTransparency = 1
	scrim.Size = UDim2.fromScale(1, 1)
	scrim:SetAttribute(Hover.BLOCK, true)
	scrim.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	local blur = Instance.new("BlurEffect")
	blur.Name = "HajwalaWelcomeBlur"
	blur.Size = 0
	blur.Parent = Lighting
	local ease = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(scrim, ease, { BackgroundTransparency = DIM }):Play()
	TweenService:Create(blur, ease, { Size = BLUR }):Play()

	-- The panel, in the middle, at the screen's scale.
	local screen = Parts.screen(gui)
	local s = Parts.scaleFor(touch, screen)
	local room = screen / s
	local w, h = math.min(m.w, room.X - 24), math.min(m.h, room.Y - 16)
	local holder = Kit.frame(gui, "Holder")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromOffset(screen.X / 2, screen.Y / 2)
	holder.Size = UDim2.fromOffset(w, h)
	local scale = Instance.new("UIScale")
	scale.Scale = s
	scale.Parent = holder
	local panelFrame, panel = Kit.panel(holder, "Panel", m.radius + 2)
	panelFrame.Size = UDim2.fromScale(1, 1)
	local innerW, innerH = w - 2 * m.pad, h - 2 * m.pad
	local body = Kit.frame(panel, "Body")
	body.Position = UDim2.fromOffset(m.pad, m.pad)
	body.Size = UDim2.fromOffset(innerW, innerH)
	if not still then
		Parts.slideIn(holder, 0, 40)
	end

	-- The head: the step's words, its Arabic beside them, and a line under
	-- for what went wrong (nothing while all is well).
	local headH = m.title + 8
	local head = Kit.frame(body, "Head")
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.Position = UDim2.new(0.5, 0, 0, headH / 2)
	head.Size = UDim2.new(1, 0, 0, headH)
	local headScale = Instance.new("UIScale")
	headScale.Parent = head
	local headList = Kit.list(head, false, 10, Enum.VerticalAlignment.Center)
	headList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local title = Kit.text(head, "Title", "", m.title, Enum.FontWeight.Heavy, true)
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromScale(0, 1)
	title.TextTruncate = Enum.TextTruncate.None
	local arabic = Kit.text(head, "Arabic", "", Parts.arabicSize(m.title - 4), Enum.FontWeight.Bold, false, Parts.C.sand)
	arabic.LayoutOrder = 1
	arabic.AutomaticSize = Enum.AutomaticSize.X
	arabic.Size = UDim2.fromScale(0, 1)
	arabic.TextTruncate = Enum.TextTruncate.None
	-- `won`: the words announce something won, and land with a pop.
	local function say(en: string, ar: string, won: boolean?)
		title.Text, arabic.Text = en, ar
		if won and not still then
			headScale.Scale = 1.2
			TweenService:Create(headScale, HEAD_POP, { Scale = 1 }):Play()
		end
	end
	-- The step's content, between the head and the button.
	local footY = innerH - m.button
	local stageH = footY - m.gap - headH - m.gap
	local host = Kit.frame(body, "StageHost")
	host.Position = UDim2.fromOffset(0, headH + m.gap)
	host.Size = UDim2.fromOffset(innerW, stageH)
	local foot = Kit.frame(body, "Foot")
	foot.Position = UDim2.fromOffset(0, footY)
	foot.Size = UDim2.fromOffset(innerW, m.button)
	-- The step showing: a page in the host, with its line for what went
	-- wrong (nothing while all is well).
	local stage: Frame = nil :: any
	local note: TextLabel = nil :: any
	local pageSerial = 0

	-- A new page for the next step: the one showing leaves to the left and
	-- this comes in from the right. The host clips only while they pass
	-- (a picked card steps out past its edge).
	local function clear()
		local old = stage
		pageSerial += 1
		local mine = pageSerial
		local page = Kit.frame(host, "Stage")
		page.Size = UDim2.fromScale(1, 1)
		stage = page
		local line = Kit.text(page, "Note", "", if touch then 12 else 15, Enum.FontWeight.Bold, false, Parts.C.beacon)
		line.AnchorPoint = Vector2.new(0.5, 1)
		line.Position = UDim2.new(0.5, 0, 1, 0)
		line.Size = UDim2.new(1, 0, 0, if touch then 16 else 20)
		line.TextXAlignment = Enum.TextXAlignment.Center
		line.ZIndex = 6
		note = line
		for _, c in foot:GetChildren() do
			c:Destroy()
		end
		if not old then
			return
		end
		if still then
			old:Destroy()
			return
		end
		host.ClipsDescendants = true
		local out = TweenService:Create(old, PAGE_OUT, { Position = UDim2.fromOffset(-innerW - 40, 0) })
		out:Play()
		out.Completed:Once(function()
			old:Destroy()
		end)
		page.Position = UDim2.fromOffset(math.floor(innerW * PAGE_FROM), 0)
		local into = TweenService:Create(page, PAGE_IN, { Position = UDim2.new() })
		into:Play()
		into.Completed:Once(function()
			if pageSerial == mine then
				host.ClipsDescendants = false
			end
		end)
	end

	-- A card that is picked with a tap: washed in `color`, grows a little
	-- and takes the green ring while it is the one picked.
	type Pick = { card: Frame, scale: UIScale, edge: UIStroke, over: boolean }
	local function pickCard(key: string, color: Color3, x: number, cw: number, ch: number, chosen: () -> string?, choose: (key: string) -> ()): Pick
		local card = Kit.frame(stage, "Card_" .. key, Color3.new(1, 1, 1), 0)
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromOffset(x + cw / 2, ch / 2 + 6)
		card.Size = UDim2.fromOffset(cw, ch)
		Kit.corner(card, m.radius)
		Shelf.wash(card, color, 0.45)
		local pick: Pick = { card = card, scale = Instance.new("UIScale"), edge = Kit.stroke(card, Color3.new(1, 1, 1), 1, 0.86), over = false }
		pick.scale.Parent = card
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 8
		hit.Parent = card
		hit.Activated:Connect(function()
			if chosen() ~= key then
				GarageSounds.play("tap")
				choose(key)
			end
		end)
		Hover.watch(hit, function(over: boolean)
			pick.over = over
			if chosen() ~= key then
				TweenService:Create(pick.scale, Shelf.POP, { Scale = if over then 1.02 else 1 }):Play()
				pick.edge.Transparency = if over then 0.6 else 0.86
			end
		end)
		return pick
	end
	local function paintPick(pick: Pick, on: boolean)
		pick.edge.Color = if on then Kit.C.green else Color3.new(1, 1, 1)
		pick.edge.Thickness = if on then 2 else 1
		pick.edge.Transparency = if on then 0 elseif pick.over then 0.6 else 0.86
		TweenService:Create(pick.scale, Shelf.POP, { Scale = if on then 1.05 elseif pick.over then 1.02 else 1 }):Play()
	end

	local picked: string? = nil -- the starter picked in this welcome
	-- A starter taken on the scene that the server has not been asked for
	-- yet: its plate step can still go back to the cars.
	local pending: string? = nil
	local finish: () -> ()
	local plateStep: () -> ()
	local plateScene: (scene: WelcomeCars.Built, id: string, canBack: boolean) -> ()
	-- Asks the server for the starter waiting (`pending`). False and the
	-- reply's status if it could not be given.
	local function grant(): (boolean, string?)
		local id = pending
		if not id then
			return true, nil
		end
		local reply = invoke(remotes, "ShopAction", "starter", id)
		-- "owned": a starter was picked before (another device): go on.
		if reply.status ~= "done" and reply.status ~= "owned" then
			return false, reply.status
		end
		pending = nil
		if reply.status == "done" then
			picked = id
		end
		return true, nil
	end
	-- The starter step's scene, while it is up (a gui of its own, over this one).
	local sceneUp: WelcomeCars.Built? = nil

	-- Studio only: every Play there starts a new profile (the store is an
	-- in-memory fake), so the welcome would come up on every test. SKIP
	-- takes the catalog's default car and leaves the plate for later.
	local function skipNow()
		if not open then
			return
		end
		if needCar and not picked then
			-- The car taken on the scene, if one waits; else the default.
			if not pending then
				pending = ConfigLoader.resolveCarId(nil)
			end
			grant()
		end
		finish()
	end

	------------------------------------------------------------------
	-- 1. The starter car: the three parked on the shoulder, one scene
	-- across the screen (UI/Screens/WelcomeCars). The panel waits hidden.
	local function starterList(): { WelcomeCars.Car }
		local cars = ConfigLoader.catalog().cars
		local list: { WelcomeCars.Car } = {}
		for _, id in ShopConfig.starters do
			local entry = cars[id]
			if entry then
				local tuning = entry.tuning
				table.insert(list, {
					id = id,
					name = entry.displayName,
					drive = DriftStyles.layoutOf({ drivetrain = (tuning and tuning.drivetrain) or {} }),
				})
			end
		end
		return list
	end
	-- A car of the scene sets off (`own`: the player's): heard pulling away.
	local function pullAway(id: string, own: boolean)
		local set = EngineSounds.forCar(id)
		local loop = set.on[2]
		local pull = Instance.new("Sound")
		pull.Name = "PullAway"
		pull.SoundId = loop.id
		pull.Looped = true
		pull.Volume = EngineSounds.level.on[1] / loop.rms * PULL.gain * (if own then 1 else PULL.others)
		pull.PlaybackSpeed = PULL.from
		-- In the welcome's own gui: it dies away under the dark, after the
		-- scene is gone.
		pull.Parent = gui
		pull:Play()
		local fade = TweenInfo.new(PULL.seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(pull, fade, { PlaybackSpeed = PULL.to, Volume = 0 }):Play()
		task.delay(PULL.seconds + 0.1, function()
			pull:Destroy()
		end)
	end
	-- The plate is rolled beside the car, in its scene (PLATE_ATTRIBUTE).
	local function plateOnScene(): boolean
		return player:GetAttribute(PLATE_ATTRIBUTE) ~= "panel"
	end
	-- The scene goes dark and is gone, the welcome's own dark under it.
	-- False if it was gone already (Studio's SKIP).
	local function sceneOff(scene: WelcomeCars.Built): boolean
		task.wait(scene.cover())
		if sceneUp ~= scene then
			return false
		end
		sceneUp = nil
		scrim.BackgroundTransparency = 0
		scene.destroy()
		return true
	end

	local function carScene()
		local cars = ConfigLoader.catalog().cars
		local list = starterList()
		holder.Visible = false
		local chosen: string? = nil
		local working = false
		local audio = ConfigLoader.current().effects.engineAudio
		local starter = Instance.new("Sound")
		starter.Name = "Starter"
		starter.SoundId = audio.startSoundId
		starter.Volume = audio.startVolume * STARTER_GAIN
		starter.Parent = gui
		local scene: WelcomeCars.Built
		scene = WelcomeCars.build({
			touch = touch,
			safe = gui,
			displayOrder = DISPLAY_ORDER + 1,
			cars = list,
			skip = if RunService:IsStudio() then skipNow else nil,
			chosen = function()
				return chosen
			end,
			leaving = pullAway,
			pick = function(id: string)
				if working or chosen == id then
					return
				end
				GarageSounds.play("tap")
				chosen = id
				starter:Stop()
				starter.TimePosition = 0
				starter:Play()
				scene.paint(false, "")
			end,
			act = function()
				local id = chosen
				if not id or working then
					return
				end
				-- With a plate to roll beside it, the car is the player's when
				-- they roll (or leave without): until then they can go back.
				local stay = needPlate and plateOnScene()
				pending = id
				if not stay then
					working = true
					scene.paint(true, "")
					local ok, status = grant()
					working = false
					if not ok then
						GarageSounds.play("error")
						scene.paint(false, MESSAGES[status or ""] or MESSAGES.unavailable)
						return
					end
				end
				-- The others drive off under the news. With a plate to roll the
				-- player's own stays on the road for it (plateScene); else it
				-- drives off after them, the scene goes dark behind it, and the
				-- plates come in the panel or the drive starts.
				GarageSounds.play("buy")
				scene.won(id, `THE {string.upper(cars[id].displayName)} IS YOURS`, "مبروك", stay)
				if sceneUp ~= scene then
					return
				end
				if stay then
					-- A pane that cannot be built must not keep the player
					-- from their plate: the panel is drawn in its place.
					local ok, err = pcall(function(): any
						plateScene(scene, id, true)
						return nil
					end)
					if ok or sceneUp ~= scene then
						return
					end
					warn(`[Welcome] the plate scene failed, drawing the panel: {err}`)
					scene.backable(nil)
					grant()
				end
				if not sceneOff(scene) then
					return
				end
				if needPlate then
					holder.Visible = true
					TweenService:Create(scrim, ease, { BackgroundTransparency = DIM }):Play()
					plateStep()
				else
					finish()
				end
			end,
		})
		sceneUp = scene
	end

	------------------------------------------------------------------
	-- 1, as it was: the starters as cards in the panel (CARS_ATTRIBUTE).
	local function carStep()
		clear()
		say("CHOOSE YOUR STARTER CAR", "اختر سيارتك")
		local cars = ConfigLoader.catalog().cars
		local ids: { string } = {}
		for _, id in ShopConfig.starters do
			if cars[id] then
				table.insert(ids, id)
			end
		end
		local n = math.max(#ids, 1)
		local ch = math.min(m.carH, stageH - 12)
		local cw = math.floor((innerW - m.gap * (n - 1)) / n)
		local chosen: string? = nil
		local picks: { [string]: Pick } = {}
		local working = false
		local act: Button
		local function paint()
			for id, pick in picks do
				paintPick(pick, id == chosen)
			end
			local entry = if chosen then cars[chosen] else nil
			if working then
				act.set("…", false)
			elseif entry then
				act.set(`START WITH THE {string.upper(entry.displayName)}`, true)
			else
				act.set("PICK A CAR", false)
			end
		end
		act = button(foot, m.button, m.buttonText, function()
			local id = chosen
			if not id or working then
				return
			end
			working = true
			note.Text = ""
			paint()
			local reply = invoke(remotes, "ShopAction", "starter", id)
			working = false
			-- "owned": a starter was picked before (another device): go on.
			if reply.status ~= "done" and reply.status ~= "owned" then
				GarageSounds.play("error")
				note.Text = MESSAGES[reply.status] or MESSAGES.unavailable
				paint()
				return
			end
			if reply.status == "done" then
				picked = id
			end
			-- The car picked stands alone in a glow; the others go.
			GarageSounds.play("buy")
			say(`THE {string.upper(cars[id].displayName)} IS YOURS`, "مبروك", true)
			act.root.Visible = false
			for other, pick in picks do
				if other ~= id then
					pick.card.Visible = false
				end
			end
			local mine = picks[id]
			local glow = Kit.image(stage, "Glow", Art.spot, Parts.C.sodium, 0.35)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.Position = UDim2.fromOffset(innerW / 2, ch / 2 + 6)
			glow.Size = UDim2.fromOffset(cw * 0.6, ch * 0.6)
			glow.ZIndex = 0
			local out = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(mine.card, out, { Position = UDim2.fromOffset(innerW / 2, ch / 2 + 6) }):Play()
			TweenService:Create(mine.scale, out, { Scale = 1.05 }):Play()
			TweenService:Create(glow, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(cw * 2.2, ch * 2.2) }):Play()
			Shelf.sweep(mine.card, m.radius, 0.2)
			task.wait(REVEAL_SECONDS)
			if needPlate then
				plateStep()
			else
				finish()
			end
		end)
		for i, id in ids do
			local entry = cars[id]
			local pick = pickCard(id, entry.body.paint, (i - 1) * (cw + m.gap), cw, ch, function()
				return chosen
			end, function(key: string)
				chosen = key
				paint()
			end)
			picks[id] = pick
			local card = pick.card
			-- The car's photo on a soft light, its name and drive under it.
			local spot = Kit.image(card, "Spot", Art.spot, Kit.C.spot, 0.3)
			spot.AnchorPoint = Vector2.new(0.5, 0.5)
			spot.Position = UDim2.fromScale(0.5, 0.42)
			spot.Size = UDim2.fromScale(1.1, 0.9)
			local photo = Art.cars[id]
			if photo then
				local img = Kit.image(card, "Photo", photo)
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Position = UDim2.fromScale(0.5, 0.4)
				img.Size = UDim2.fromScale(0.94, 0.66)
				img.ScaleType = Enum.ScaleType.Fit
				img.ZIndex = 2
			end
			local row = Kit.frame(card, "Name")
			row.AnchorPoint = Vector2.new(0.5, 1)
			row.Position = UDim2.new(0.5, 0, 1, -(if touch then 10 else 18))
			row.Size = UDim2.new(1, -16, 0, m.name + 6)
			row.ZIndex = 3
			local rl = Kit.list(row, false, 8, Enum.VerticalAlignment.Center)
			rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
			local name = Kit.text(row, "Text", entry.displayName, m.name, Enum.FontWeight.Heavy, true)
			name.AutomaticSize = Enum.AutomaticSize.X
			name.Size = UDim2.fromScale(0, 1)
			name.TextTruncate = Enum.TextTruncate.None
			local tuning = entry.tuning
			local drive = DriftStyles.layoutOf({ drivetrain = (tuning and tuning.drivetrain) or {} })
			local chip = Kit.chip(row, drive, m.chipH, m.chipText)
			chip.LayoutOrder = 1
			-- Hidden (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
			chip.Visible = false
			if not still then
				Parts.slideIn(card, 0, 26, 0.12 + i * 0.07)
			end
		end
		paint()
	end

	------------------------------------------------------------------
	-- 2. The first plate: pick a country, roll.
	local function reel(key: string, style: string)
		clear()
		say("ROLLING", "")
		-- The reel: the country's plates in a column behind a window, the
		-- rolled one the last to stop in its middle.
		local plateH = m.reelPlate
		local gap = math.floor(plateH * 0.22)
		local step = plateH + gap
		local winH = math.min(stageH - 8, step * 3 - gap)
		local window = Kit.frame(stage, "Reel", Color3.fromHex("#0B0C0E"), 0.15)
		window.AnchorPoint = Vector2.new(0.5, 0.5)
		window.Position = UDim2.fromOffset(innerW / 2, stageH / 2)
		window.Size = UDim2.fromOffset(m.reelW, winH)
		window.ClipsDescendants = true
		Kit.corner(window, m.radius)
		local windowEdge = Kit.stroke(window, Color3.new(1, 1, 1), 1, 0.8)
		local pop = Instance.new("UIScale")
		pop.Parent = window
		local strip = Kit.frame(window, "Strip")
		local n = PlateConfig.roll.spinPlates
		local rng = Random.new()
		local digits: { number } = {}
		local shares: { [number]: number } = PlateConfig.roll.digits[style] or {}
		for d in shares do
			table.insert(digits, d)
		end
		if #digits == 0 then
			table.insert(digits, 4)
		end
		for i = 1, n + 1 do
			local shownKey: string? = if i == n then key else nil
			for _ = 1, 4 do
				if shownKey then
					break
				end
				shownKey = PlateText.normalise(style, PlateText.randomText(style, digits[rng:NextInteger(1, #digits)], rng))
			end
			local cell = Kit.frame(strip, `P{i}`)
			cell.Position = UDim2.fromOffset(0, (i - 1) * step)
			cell.Size = UDim2.fromOffset(m.reelW, plateH)
			local art = Kit.frame(cell, "Art")
			art.AnchorPoint = Vector2.new(0.5, 0.5)
			art.Position = UDim2.fromScale(0.5, 0.5)
			art.Size = UDim2.new(1, -24, 1, 0)
			PlateStyles.draw(art, shownKey or SAMPLES[style], "short")
		end
		strip.Size = UDim2.fromOffset(m.reelW, (n + 1) * step)
		-- The middle of the window is where a plate stops: two sodium marks.
		for _, side in { 0, 1 } do
			local mark = Kit.frame(window, "Mark", Parts.C.sodium, 0)
			mark.AnchorPoint = Vector2.new(side, 0.5)
			mark.Position = UDim2.fromScale(side, 0.5)
			mark.Size = UDim2.fromOffset(4, plateH)
			mark.ZIndex = 4
			Kit.corner(mark, 2)
		end
		local function yFor(index: number): number
			return winH / 2 - plateH / 2 - (index - 1) * step
		end
		strip.Position = UDim2.fromOffset(0, yFor(1))
		local spin = if still then 0.6 else PlateConfig.roll.spinSeconds
		local tween = TweenService:Create(strip, TweenInfo.new(spin, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(0, yFor(n)) })
		-- A tick as each plate passes the middle, while it is slow enough
		-- to hear them apart.
		local last, lastTick = 1, 0
		local ticking = RunService.RenderStepped:Connect(function()
			local at = math.floor((winH / 2 - plateH / 2 - strip.Position.Y.Offset) / step + 0.5) + 1
			if at ~= last then
				last = at
				if os.clock() - lastTick > 0.07 then
					lastTick = os.clock()
					GarageSounds.play("tab")
				end
			end
		end)
		tween:Play()
		tween.Completed:Wait()
		ticking:Disconnect()
		-- It is yours: the window takes the green ring and a glow, the
		-- plate is named, and DRIVE.
		GarageSounds.play("buy")
		windowEdge.Color = Kit.C.green
		windowEdge.Thickness = 2
		windowEdge.Transparency = 0
		pop.Scale = 1.08
		TweenService:Create(pop, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		local glow = Kit.image(stage, "Glow", Art.spot, Parts.C.sodium, 0.4)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromOffset(innerW / 2, stageH / 2)
		glow.Size = UDim2.fromOffset(m.reelW, winH)
		glow.ZIndex = 0
		TweenService:Create(glow, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(m.reelW * 2.4, winH * 2.4) }):Play()
		-- The plates either side of it step back.
		local sideH = (winH - plateH) / 2 - math.floor(gap / 2)
		for _, side in { 0, 1 } do
			local shade = Kit.frame(window, "Shade", Color3.new(0, 0, 0), 1)
			shade.AnchorPoint = Vector2.new(0, side)
			shade.Position = UDim2.fromScale(0, side)
			shade.Size = UDim2.new(1, 0, 0, math.max(sideH, 0))
			shade.ZIndex = 5
			TweenService:Create(shade, TweenInfo.new(0.3), { BackgroundTransparency = 0.35 }):Play()
		end
		say(shown(key), "لوحتك", true)
		Shelf.sweep(window, m.radius, 0.15, true)
		local go = button(foot, m.button, m.buttonText, function()
			finish()
		end)
		go.set(if picked then "DRIVE" else "DONE", true)
	end

	-- 2, beside the car in its scene (UI/Screens/WelcomePlate draws it).
	plateScene = function(scene: WelcomeCars.Built, id: string, canBack: boolean)
		scene.say("ROLL YOUR FIRST PLATE", "لوحتك الأولى")
		local stage = scene.plates(id, WelcomePlate.beside(scene.room))
		if sceneUp ~= scene then
			return
		end
		local styles: { WelcomePlate.Style } = {}
		for _, st in PlateText.STYLES do
			table.insert(styles, { code = st.code, name = st.name, sample = SAMPLES[st.code] })
		end
		local chosen: string? = nil
		local working, failed, going = false, false, false
		local pane: WelcomePlate.Built
		local back: () -> ()
		-- The way back, wherever it is drawn (WelcomeCars.backLook): in the
		-- scene, or on the pane.
		local function wayBack(f: (() -> ())?)
			scene.backable(f)
			pane.backable(f)
		end
		-- The pane goes, the car drives off, the dark, and the drive (or the
		-- menu, for a player whose car this was already).
		local function away()
			if going or working then
				return
			end
			going = true
			wayBack(nil)
			-- (A car still waiting is the player's now: a welcome left
			-- without a roll still gives it.)
			grant()
			pane.leave()
			if sceneUp ~= scene then
				return
			end
			stage.leave()
			if sceneUp ~= scene then
				return
			end
			if sceneOff(scene) then
				finish()
			end
		end
		-- Back to the cars: the pane slides away and the scene goes back to
		-- the pick, the car still picked and still not asked for.
		back = function()
			if going or working then
				return
			end
			going = true
			wayBack(nil)
			pane.leave()
			if sceneUp ~= scene then
				return
			end
			pending = nil
			scene.reopen()
			scene.paint(false, "")
		end
		pane = WelcomePlate.build({
			root = stage.root,
			room = stage.room,
			side = stage.side,
			left = stage.left,
			right = stage.right,
			styles = styles,
			across = if player:GetAttribute(PLATE_ATTRIBUTE) == "row" then 4 else nil,
			chosen = function()
				return chosen
			end,
			pick = function(code: string)
				if working or going then
					return
				end
				chosen = code
				pane.paint(false, "", failed)
			end,
			roll = function()
				local code = chosen
				if not code or working or going then
					return
				end
				working = true
				pane.paint(true, "", failed)
				-- The car is the player's now; there is no way back after this.
				wayBack(nil)
				local given, status = grant()
				if not given then
					working = false
					GarageSounds.play("error")
					pane.paint(false, MESSAGES[status or ""] or MESSAGES.unavailable, false)
					if canBack and sceneUp == scene then
						wayBack(back)
					end
					return
				end
				local reply = invoke(remotes, "PlateAction", "roll", nil, code)
				working = false
				if sceneUp ~= scene then
					return
				end
				if reply.status == "done" and type(reply.key) == "string" then
					local key: string = reply.key
					local style: WelcomePlate.Style = styles[1]
					for _, st in styles do
						if st.code == code then
							style = st
						end
					end
					local shape = PlateStyles.sizeOf(key, "short")
					stage.shape(shape.X / shape.Y)
					scene.say("ROLLING", "")
					pane.spin(key, style, if still then 0.6 else PlateConfig.roll.spinSeconds)
					if sceneUp ~= scene then
						return
					end
					GarageSounds.play("buy")
					scene.say("YOUR PLATE", "لوحتك")
					pane.lift(stage.holder, function()
						if sceneUp == scene then
							stage.wear(function(into: Frame)
								WelcomePlate.fit(into, key)
							end)
							-- The wrench.
							Sound.play("equip")
						end
					end)
					if sceneUp ~= scene then
						return
					end
					local parts = PlateText.parts(key)
					pane.ready(if parts then #parts.digits else nil, if picked then "DRIVE" else "DONE")
				elseif reply.status == "rolled" then
					away()
				else
					GarageSounds.play("error")
					failed = true
					pane.paint(false, MESSAGES[reply.status] or MESSAGES.unavailable, true)
				end
			end,
			later = away,
			drive = away,
		})
		pane.paint(false, "", false)
		if canBack then
			wayBack(back)
		end
	end

	-- 2 for a player who has a starter and no plate yet: that car alone on
	-- the road, the plate rolled beside it. False if it is not a car the
	-- scene has a picture of (the panel is drawn then).
	local function plateOnly(): boolean
		local id = player:GetAttribute("Starter")
		if type(id) ~= "string" or not table.find(ShopConfig.starters, id) then
			return false
		end
		holder.Visible = false
		local scene = WelcomeCars.build({
			touch = touch,
			safe = gui,
			displayOrder = DISPLAY_ORDER + 1,
			cars = starterList(),
			skip = if RunService:IsStudio() then skipNow else nil,
			chosen = function(): string?
				return id
			end,
			pick = function(_id: string) end,
			act = function() end,
			leaving = pullAway,
			only = id,
		})
		sceneUp = scene
		plateScene(scene, id, false)
		return true
	end

	plateStep = function()
		clear()
		say("ROLL YOUR FIRST PLATE", "لوحتك الأولى")
		local styles = PlateText.STYLES
		local n = #styles
		local ch = math.min(m.plateH, stageH - m.chipH - 24)
		local cw = math.floor((innerW - m.gap * (n - 1)) / n)
		local chosen: string? = nil
		local picks: { [string]: Pick } = {}
		local working, failed = false, false
		local act: Button
		local later: TextButton? = nil
		-- The roll's shares for the country picked, as chips under the cards.
		local odds = Kit.frame(stage, "Odds")
		odds.AnchorPoint = Vector2.new(0.5, 0)
		odds.Position = UDim2.fromOffset(innerW / 2, ch + 18)
		odds.Size = UDim2.fromOffset(innerW, m.chipH)
		local ol = Kit.list(odds, false, 8, Enum.VerticalAlignment.Center)
		ol.HorizontalAlignment = Enum.HorizontalAlignment.Center
		local function paint()
			for code, pick in picks do
				paintPick(pick, code == chosen)
			end
			for _, c in odds:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
			local shares = if chosen then PlateConfig.roll.digits[chosen] else nil
			if shares then
				local order: { number } = {}
				for d in shares do
					table.insert(order, d)
				end
				table.sort(order, function(a, b)
					return a > b
				end)
				for i, d in order do
					local chip = Kit.chip(odds, `{d} DIGITS  {shares[d]}%`, m.chipH, m.chipText)
					chip.LayoutOrder = i
				end
			end
			if working then
				act.set("…", false)
			elseif chosen then
				act.set("ROLL", true, Parts.C.sodium)
			else
				act.set("PICK A COUNTRY", false)
			end
			local l = later
			if l then
				l.Visible = failed and not working
			end
		end
		-- After a roll that could not be made: the plate can wait for the
		-- next visit (the welcome asks again), the car need not.
		local skip = Instance.new("TextButton")
		skip.Name = "Later"
		skip.AutoButtonColor = false
		skip.BorderSizePixel = 0
		skip.BackgroundColor3 = Color3.new(1, 1, 1)
		skip.BackgroundTransparency = 0.92
		skip.Size = UDim2.new(0.28, -m.gap, 1, 0)
		skip.Text = "LATER"
		skip.TextSize = m.buttonText - 4
		skip.TextColor3 = Kit.C.text
		skip.FontFace = Kit.font(Enum.FontWeight.ExtraBold, true)
		skip.Visible = false
		Kit.corner(skip, 10)
		Kit.stroke(skip, Color3.new(1, 1, 1), 1, 0.85)
		skip.Parent = foot
		skip.Activated:Connect(function()
			if not working then
				finish()
			end
		end)
		later = skip
		act = button(foot, m.button, m.buttonText, function()
			local style = chosen
			if not style or working then
				return
			end
			working = true
			note.Text = ""
			paint()
			local reply = invoke(remotes, "PlateAction", "roll", nil, style)
			working = false
			if reply.status == "done" and type(reply.key) == "string" then
				reel(reply.key, style)
			elseif reply.status == "rolled" then
				finish()
			else
				GarageSounds.play("error")
				failed = true
				note.Text = MESSAGES[reply.status] or MESSAGES.unavailable
				-- Room for LATER beside ROLL.
				act.root.Position = UDim2.fromScale(0.64, 0.5)
				act.root.Size = UDim2.new(0.72, 0, 0, m.button)
				paint()
			end
		end)
		for i, st in styles do
			local pick = pickCard(st.code, Parts.C.sodium, (i - 1) * (cw + m.gap), cw, ch, function()
				return chosen
			end, function(key: string)
				chosen = key
				paint()
			end)
			picks[st.code] = pick
			local art = Kit.frame(pick.card, "Plate")
			art.AnchorPoint = Vector2.new(0.5, 0.5)
			art.Position = UDim2.fromScale(0.5, 0.4)
			art.Size = UDim2.new(1, -(if touch then 16 else 28), 0.5, 0)
			art.ZIndex = 2
			PlateStyles.draw(art, SAMPLES[st.code], "short")
			local name = Kit.text(pick.card, "Name", st.name, m.name, Enum.FontWeight.Heavy, true)
			name.AnchorPoint = Vector2.new(0.5, 1)
			name.Position = UDim2.new(0.5, 0, 1, -(if touch then 8 else 16))
			name.Size = UDim2.new(1, -8, 0, m.name + 4)
			name.TextXAlignment = Enum.TextXAlignment.Center
			name.ZIndex = 3
			if not still then
				Parts.slideIn(pick.card, 0, 26, 0.06 + i * 0.06)
			end
		end
		paint()
	end

	finish = function()
		if not open then
			return -- done already (Studio's skip during a step)
		end
		local car = picked
		-- The starter step's scene, if it is still up (Studio's SKIP).
		local sc = sceneUp
		if sc then
			sceneUp = nil
			sc.destroy()
		end
		local function leave()
			open = false
			TouchControls.show("welcome")
			gui:Destroy()
			blur:Destroy()
		end
		if not car or still then
			-- Nothing to drive to (the plate only), or motion is reduced:
			-- the welcome goes at once.
			leave()
			if car then
				spawn(car)
			else
				menu()
			end
			return
		end
		-- The first drive. The panel sinks away as the screen goes dark; the
		-- car is spawned under the dark (it drops onto its wheels and the
		-- driver is seated there, unseen); the dark lifts once you are in
		-- it, on the camera coming round the car (CameraRig.arrive).
		for _, d in gui:GetDescendants() do
			if d:IsA("GuiButton") and d ~= scrim then
				d.Active = false
			end
		end
		TweenService:Create(holder, COVER_IN, { Position = holder.Position + UDim2.fromOffset(0, 60) }):Play()
		local dark = TweenService:Create(scrim, COVER_IN, { BackgroundTransparency = 0 })
		dark:Play()
		dark.Completed:Wait()
		holder:Destroy()
		blur.Size = 0
		spawn(car)
		local waited = 0
		local function seated(): boolean
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			return hum ~= nil and hum.SeatPart ~= nil
		end
		while not seated() and waited < SEAT_WAIT do
			waited += task.wait(0.05)
		end
		-- A beat for the car to settle and the camera to take its place.
		task.wait(0.25)
		TouchControls.show("welcome")
		open = false
		local lift = TweenService:Create(scrim, COVER_OUT, { BackgroundTransparency = 1 })
		lift:Play()
		lift.Completed:Wait()
		gui:Destroy()
		blur:Destroy()
	end

	-- Studio's SKIP on the panel (the scene draws its own).
	if RunService:IsStudio() then
		local skip = Instance.new("TextButton")
		skip.Name = "StudioSkip"
		skip.AutoButtonColor = false
		skip.BorderSizePixel = 0
		skip.BackgroundColor3 = Kit.C.chip
		skip.BackgroundTransparency = 0.2
		skip.AnchorPoint = Vector2.new(1, 0)
		skip.Position = UDim2.new(1, -8, 0, 8)
		skip.Size = UDim2.fromOffset(if touch then 96 else 120, if touch then 22 else 26)
		skip.Text = "SKIP (STUDIO)"
		skip.TextSize = if touch then 9 else 11
		skip.TextColor3 = Kit.C.tabInk
		skip.FontFace = Kit.font(Enum.FontWeight.ExtraBold, true)
		skip.ZIndex = 9
		Kit.corner(skip, 8)
		skip.Parent = panel
		skip.Activated:Connect(skipNow)
	end

	if not needCar then
		-- The plate only: beside the player's starter on the road, or in the
		-- panel (PLATE_ATTRIBUTE, a starter the scene has no picture of, or a
		-- scene that cannot be built).
		local ok, drawn = true, false
		if plateOnScene() then
			ok, drawn = pcall(plateOnly)
		end
		if not ok or not drawn then
			if not ok then
				warn(`[Welcome] the plate scene failed, drawing the panel: {drawn}`)
			end
			local sc = sceneUp
			if sc then
				sceneUp = nil
				sc.destroy()
			end
			holder.Visible = true
			plateStep()
		end
	elseif player:GetAttribute(CARS_ATTRIBUTE) == "cards" then
		carStep()
	else
		-- A scene that cannot be built must not keep a new player out of the
		-- game: the cards in the panel are drawn in its place.
		local ok, err = pcall(function(): any
			carScene()
			return nil
		end)
		if not ok then
			warn(`[Welcome] the starter scene failed, drawing the cards: {err}`)
			sceneUp = nil
			local pg = player:FindFirstChildOfClass("PlayerGui")
			local stray = if pg then pg:FindFirstChild("HajwalaWelcomeScene") else nil
			if stray then
				stray:Destroy()
			end
			holder.Visible = true
			carStep()
		end
	end
end

return Welcome
