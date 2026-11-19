--!strict
-- The daily case's toolbox going from the store's TODAY to its CASE page
-- (the owner, 2026-11-19, of the concepts store6/today_a, open_mid and
-- open_end: "do this kind of [the case on TODAY, no button], but make the
-- next page animation/flow cooler... exactly like this"). A tap on TODAY's
-- toolbox does not just change the page: the toolbox itself leaves TODAY,
-- its lid coming up as it goes, and lands where the CASE page's toolbox
-- stands, which then throws its tiers out (UI/Screens/StoreCase).
--
-- The two pages are built apart, on the store's sideways rail, so they meet
-- here: the CASE page says where its toolbox stands and what to do when one
-- lands on it (`arrive`); TODAY hands over its toolbox and the page change
-- (`fly`). The toolbox in flight is a copy laid over the whole screen, while
-- TODAY's own is hidden and the CASE page's waits unseen.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local UI = script.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local CaseFlight = {}

-- `seconds`: the flight, a little longer than the rail's slide (Store.STRIP
-- 0.32) so the toolbox is the last thing to settle. As shares of it: when
-- the lid's second picture comes (the toolbox open, as TODAY shows it), and
-- from when to when that turns into the CASE page's toolbox (seen from the
-- front). `fade`: each swap, seconds. `grow`: the toolbox swells this much
-- at the middle of the flight, as if coming toward the eye.
CaseFlight.FLIGHT = { seconds = 0.46, openAt = 0.12, wideFrom = 0.4, wideTo = 0.85, fade = 0.09, grow = 1.08 }

-- In Studio the LocalPlayer attribute `StoreRate` is this flight's clock,
-- and the CASE page's burst's and the rail's slide with it: 0.1 a tenth of
-- the speed, for judging or capturing the motion (as `WelcomeRate` is the
-- welcome's). Anywhere else, and unset, 1.
function CaseFlight.rate(): number
	if not RunService:IsStudio() then
		return 1
	end
	local r = Players.LocalPlayer:GetAttribute("StoreRate")
	return if type(r) == "number" and r > 0 then r else 1
end

-- One picture of the toolbox: its image and its box in TODAY's shut
-- toolbox's (left, top, right, bottom as shares).
export type Frame = { image: string, rect: Rect }
export type From = {
	box: GuiObject,
	-- The toolbox as it stands (a finger open), then open.
	ajar: Frame,
	open: Frame,
	hide: (hidden: boolean) -> (),
}
type Dest = { box: GuiObject, land: () -> () }

local dest: Dest? = nil
local flying = false

-- Whether a toolbox is on its way: the CASE page built meanwhile waits for it.
function CaseFlight.flying(): boolean
	return flying
end

-- The CASE page's toolbox, and what it does when one lands on it. Returns
-- what forgets it (the page going).
function CaseFlight.arrive(box: GuiObject, land: () -> ()): () -> ()
	local mine: Dest = { box = box, land = land }
	dest = mine
	return function()
		if dest == mine then
			dest = nil
		end
	end
end

-- The store's page a piece stands on (UI/Screens/Store names each
-- "Page_<tab>", on a rail in a track one page wide), and that track.
local function pageOf(o: GuiObject): (GuiObject?, GuiObject?)
	local p: Instance? = o
	while p and not (p:IsA("GuiObject") and string.sub(p.Name, 1, 5) == "Page_") do
		p = p.Parent
	end
	local rail = if p then p.Parent else nil
	local track = if rail then rail.Parent else nil
	if p and p:IsA("GuiObject") and track and track:IsA("GuiObject") then
		return p, track
	end
	return nil, nil
end

-- Sends TODAY's toolbox to the CASE page; `go` changes the page. False when
-- there was no flight (Reduce Motion, no screen): `go` has run all the same.
function CaseFlight.fly(from: From, go: () -> ()): boolean
	if flying then
		return true
	end
	local gui = from.box:FindFirstAncestorWhichIsA("ScreenGui")
	if Motion.calm() or not gui then
		go()
		return false
	end
	local k = CaseFlight.FLIGHT
	local seconds = k.seconds / CaseFlight.rate()
	flying = true
	local origin = gui.AbsolutePosition
	local p0, s0 = from.box.AbsolutePosition - origin, from.box.AbsoluteSize
	local flyer = Make.frame(gui, "CaseFlight")
	flyer.AnchorPoint = Vector2.new(0.5, 1)
	flyer.Position = UDim2.fromOffset(p0.X + s0.X / 2, p0.Y + s0.Y)
	flyer.Size = UDim2.fromOffset(s0.X, s0.Y)
	flyer.ZIndex = 50
	local scale = Make.scale(flyer)
	local function picture(name: string, f: Frame, shown: boolean): ImageLabel
		local i = Make.image(flyer, name, f.image, nil, if shown then 0 else 1)
		i.Position = UDim2.fromScale(f.rect.Min.X, f.rect.Min.Y)
		i.Size = UDim2.fromScale(f.rect.Width, f.rect.Height)
		i.ScaleType = Enum.ScaleType.Fit
		return i
	end
	local ajar = picture("Ajar", from.ajar, true)
	local open = picture("Open", from.open, false)
	local wide = Make.image(flyer, "Wide", Make.art.caseBox, nil, 1)
	wide.Size = UDim2.fromScale(1, 1)
	wide.ScaleType = Enum.ScaleType.Fit
	from.hide(true)

	local function over()
		flyer:Destroy()
		flying = false
		from.hide(false)
	end
	-- The page changes now: the CASE page is built again as it is shown, and
	-- says where its toolbox stands (`arrive`); a frame for it to be laid out.
	dest = nil
	go()
	task.spawn(function()
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		local d = dest
		local page, track = nil, nil
		if d and d.box.Parent then
			page, track = pageOf(d.box)
		end
		if not d or not page or not track or not flyer.Parent then
			over()
			if d then
				d.land()
			end
			return
		end
		-- Where that toolbox will stand once its page has slid into view: the
		-- page ends where the track is.
		local p1 = d.box.AbsolutePosition - page.AbsolutePosition + track.AbsolutePosition - origin
		local s1 = d.box.AbsoluteSize
		local move = TweenInfo.new(seconds, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
		TweenService:Create(flyer, move, {
			Position = UDim2.fromOffset(p1.X + s1.X / 2, p1.Y + s1.Y),
			Size = UDim2.fromOffset(s1.X, s1.Y),
		}):Play()
		local half = TweenInfo.new(seconds / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		TweenService:Create(scale, half, { Scale = k.grow }):Play()
		task.delay(seconds / 2, function()
			if flyer.Parent then
				TweenService:Create(scale, TweenInfo.new(seconds / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Scale = 1 }):Play()
			end
		end)
		local fade = TweenInfo.new(k.fade / CaseFlight.rate(), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(seconds * k.openAt, function()
			if flyer.Parent then
				TweenService:Create(open, fade, { ImageTransparency = 0 }):Play()
				TweenService:Create(ajar, fade, { ImageTransparency = 1 }):Play()
			end
		end)
		task.delay(seconds * k.wideFrom, function()
			if flyer.Parent then
				local turn = TweenInfo.new(seconds * (k.wideTo - k.wideFrom), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
				TweenService:Create(wide, turn, { ImageTransparency = 0 }):Play()
				TweenService:Create(open, turn, { ImageTransparency = 1 }):Play()
			end
		end)
		task.wait(seconds)
		-- The page's own toolbox takes over from the copy.
		if d.box.Parent then
			d.land()
		end
		over()
	end)
	return true
end

return CaseFlight
