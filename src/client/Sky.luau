--!strict
-- The time of day this player sees (SkyConfig; the Settings tab picks it).
--
-- The world build sets Lighting on the server and it replicates; this sets
-- ClockTime, Brightness and ExposureCompensation over it on this client only, so each
-- player can drive at their own hour. The server writes those fields again
-- only when it builds the world, and a client can join before the build is
-- done, so whenever they change to anything but the choice, the choice is put
-- back. That also undoes edits in Studio's Properties panel during Play, so
-- in Studio the player carries a SkyFree checkbox: tick it (Players > you >
-- Attributes) and the choice stops being put back, so those three can be
-- tried live; untick it and the choice returns. The owner found the
-- snapping "so irritating" (2026-09-28). Never on a live server.
--
-- The choice is saved in the player's profile (SkyService) and comes back as
-- the Sky attribute when the profile loads.
--
-- A paint look (PaintLooks, Studio's B) may show an option at another hour:
-- the main look raises the Sunset sun so it lights the cars (2026-11-08).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SkyConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SkyConfig"))
local PaintLooks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PaintLooks"))

local LightMix = require(script.Parent:WaitForChild("LightMix"))

local Sky = {}

-- Called after the choice changes, so the menu can repaint its buttons.
Sky.changed = nil :: ((id: string) -> ())?
local watchers: { (id: string) -> () } = {}

function Sky.watch(fn: (id: string) -> ()): () -> ()
	table.insert(watchers, fn)
	return function()
		local idx = table.find(watchers, fn)
		if idx then
			table.remove(watchers, idx)
		end
	end
end

local chosen: SkyConfig.Option = SkyConfig.resolve(nil)
-- Manual clock override set by the Settings +/- time controls (nil = preset).
local customClock: number? = nil
-- Once the player picks here, the profile's stored value (which may land
-- after the pick, when a slow load finishes) no longer overrides it.
local pickedHere = false
local remote: RemoteEvent? = nil

-- The Studio-only testing switch (see the top of this file).
local FREE_ATTRIBUTE = "SkyFree"

local function free(): boolean
	return RunService:IsStudio() and Players.LocalPlayer:GetAttribute(FREE_ATTRIBUTE) == true
end

-- A view that sets the hour and the exposure itself (the garage's, with a
-- look that has a sun of its own) holds this off while it is open.
local held = false

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * math.clamp(t, 0, 1)
end

-- Smoothly interpolates brightness & exposure across the 24-hour cycle so
-- manual time-of-day steps look natural from midday through sunset into night,
-- passing directly through the tuned Sunset (17.68) and Night (19.25) points.
local function lightingForClock(h: number): (number, number)
	local hour = h % 24
	local sun = SkyConfig.find("sunset") or SkyConfig.options[1]
	local night = SkyConfig.find("night") or SkyConfig.options[#SkyConfig.options]
	local dayBright, dayExp = 1.85, -0.35
	if hour >= 7.5 and hour <= 16.5 then
		return dayBright, dayExp
	elseif hour > 16.5 and hour <= sun.clockTime then
		local t = (hour - 16.5) / math.max(sun.clockTime - 16.5, 0.01)
		return lerp(dayBright, sun.brightness, t), lerp(dayExp, sun.exposureCompensation, t)
	elseif hour > sun.clockTime and hour < night.clockTime then
		local t = (hour - sun.clockTime) / math.max(night.clockTime - sun.clockTime, 0.01)
		return lerp(sun.brightness, night.brightness, t), lerp(sun.exposureCompensation, night.exposureCompensation, t)
	elseif hour >= 5.0 and hour < 6.2 then
		local t = (hour - 5.0) / 1.2
		return lerp(night.brightness, sun.brightness, t), lerp(night.exposureCompensation, sun.exposureCompensation, t)
	elseif hour >= 6.2 and hour < 7.5 then
		local t = (hour - 6.2) / 1.3
		return lerp(sun.brightness, dayBright, t), lerp(sun.exposureCompensation, dayExp, t)
	end
	return night.brightness, night.exposureCompensation
end

local function activeClock(): number
	local cc = customClock
	if cc ~= nil then
		return cc
	end
	return PaintLooks.sunClockTime(Players.LocalPlayer:GetAttribute(PaintLooks.ATTRIBUTE), chosen.id) or chosen.clockTime
end

local function apply()
	if free() or held then
		return
	end
	local cc = customClock
	local hour: number
	local brightness: number
	local exposure: number
	if cc ~= nil then
		hour = cc
		brightness, exposure = lightingForClock(cc)
	else
		hour = PaintLooks.sunClockTime(Players.LocalPlayer:GetAttribute(PaintLooks.ATTRIBUTE), chosen.id) or chosen.clockTime
		brightness = chosen.brightness
		exposure = chosen.exposureCompensation
	end
	-- (The LIGHT slider's share of the realistic look; at 0 these as they are.)
	hour, brightness, exposure = LightMix.numbers(chosen.id, cc, hour, brightness, exposure)
	if math.abs(Lighting.ClockTime - hour) > 1e-3 then
		Lighting.ClockTime = hour
	end
	if math.abs(Lighting.Brightness - brightness) > 1e-3 then
		Lighting.Brightness = brightness
	end
	if math.abs(Lighting.ExposureCompensation - exposure) > 1e-3 then
		Lighting.ExposureCompensation = exposure
	end
end

-- The light round the sun, which only the LIGHT slider moves.
local function applyAir()
	if not free() and not held and not LightMix.resting() then
		LightMix.air(chosen.id, customClock)
	end
end

local function notify()
	local id = if customClock ~= nil then "custom" else chosen.id
	local cb = Sky.changed
	if cb then
		cb(id)
	end
	for _, fn in table.clone(watchers) do
		fn(id)
	end
end

local function choose(option: SkyConfig.Option)
	chosen = option
	customClock = nil
	apply()
	applyAir()
	notify()
end

function Sky.current(): string
	return chosen.id
end

-- True when the player has manually stepped the clock away from a preset.
function Sky.isCustom(): boolean
	return customClock ~= nil
end

-- Active clock hour in [0, 24).
function Sky.clockTime(): number
	return activeClock()
end

-- Formats a clock hour (e.g. 17.5 -> "5:30 PM").
function Sky.formatClock(hour: number?): string
	local h = (hour or activeClock()) % 24
	local totalMins = math.floor(h * 60 + 0.5) % (24 * 60)
	local hh = totalMins // 60
	local mm = totalMins % 60
	local suffix = if hh >= 12 then "PM" else "AM"
	local h12 = hh % 12
	if h12 == 0 then
		h12 = 12
	end
	return string.format("%d:%02d %s", h12, mm, suffix)
end

-- Sets an explicit manual clock hour (wrapping cleanly across midnight).
function Sky.setClock(hour: number)
	pickedHere = true
	customClock = hour % 24
	apply()
	applyAir()
	notify()
end

-- Steps the active time of day by `deltaHours` (e.g. +0.5 or -0.5), snapping
-- the first step from an off-grid preset (17.68 / 19.25) onto the next clean
-- increment so the clock readout stays tidy.
function Sky.stepClock(deltaHours: number)
	local step = math.abs(deltaHours)
	local cur = activeClock()
	local nextHour: number
	if customClock == nil and step > 0 then
		if deltaHours > 0 then
			nextHour = math.floor(cur / step + 1e-4) * step + step
		else
			nextHour = math.ceil(cur / step - 1e-4) * step - step
		end
	else
		nextHour = cur + deltaHours
	end
	Sky.setClock(nextHour)
end

-- A room (`who`: the garage's, the case's) is about to light itself, or has
-- put back what it found: until then the LIGHT slider's share is out, so every
-- room reads and shows the game's own light wherever the slider stands. Call
-- it before the room reads Lighting, and after it has put it back.
local rooms: { [string]: boolean } = {}
function Sky.indoors(who: string, on: boolean)
	if on then
		rooms[who] = true
	else
		rooms[who] = nil
	end
	if LightMix.rest(next(rooms) ~= nil) and not free() then
		apply()
		LightMix.air(chosen.id, customClock)
	end
end

-- `on`: Lighting's hour, brightness and exposure are another's until it is
-- let go, when the player's choice is put back.
function Sky.hold(on: boolean)
	held = on
	if not on then
		apply()
		applyAir()
	end
end

-- The player picked this option in the menu.
function Sky.set(id: string)
	local option = SkyConfig.find(id)
	if not option then
		return
	end
	pickedHere = true
	choose(option)
	local r = remote
	if r then
		r:FireServer(id)
	end
end

function Sky.start(remotes: Folder)
	remote = remotes:WaitForChild("SetSky") :: RemoteEvent
	local player = Players.LocalPlayer
	if RunService:IsStudio() then
		-- Present but unticked, so it shows up as a checkbox to tick.
		if player:GetAttribute(FREE_ATTRIBUTE) == nil then
			player:SetAttribute(FREE_ATTRIBUTE, false)
		end
		player:GetAttributeChangedSignal(FREE_ATTRIBUTE):Connect(apply)
	end
	chosen = SkyConfig.resolve(player:GetAttribute("Sky") :: string?)
	apply()
	LightMix.start(function()
		apply()
		applyAir()
	end)
	for _, prop in { "ClockTime", "Brightness", "ExposureCompensation" } do
		Lighting:GetPropertyChangedSignal(prop):Connect(apply)
	end
	player:GetAttributeChangedSignal(PaintLooks.ATTRIBUTE):Connect(apply)
	player:GetAttributeChangedSignal("Sky"):Connect(function()
		if not pickedHere then
			choose(SkyConfig.resolve(player:GetAttribute("Sky") :: string?))
		end
	end)
end

return Sky
