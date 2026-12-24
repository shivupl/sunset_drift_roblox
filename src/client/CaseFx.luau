--!strict
-- The show around the daily case's opening (the owner, 2026-11-19: "have
-- another look at the case opening animation and really enhance/polish it
-- completely", after "effects are lacking big time"). The owner's CaseOpening
-- plays the box, the lid and the camera; CaseLook dresses the room; CaseWheel
-- is the reel over the box. This runs the reel and plays what goes round it
-- all, timed off the opening's own clock (ctrl:Time(), CaseOpening.T and
-- .Curves):
--   * the screen goes through black into the scene and out of it, held until
--     the room's paintings are in, so no opening starts on an unpainted room;
--   * sound: each landing, the rattle, the latches, a rising rush into the lid
--     flying open, the cards leaving the box, a tick for every card past the
--     pointer, the hit and the chime as the winner comes forward;
--   * light: the lamp's warm while the box rattles, opens and the reel runs,
--     the same whatever dropped. The drop's tier colour comes with the winner:
--     a flash, a column of light, sparks and a ring, then rays turning behind
--     its card. A common drop gets a quiet version, a legendary the whole of
--     it (CaseConfig.show.power);
--   * dark corners over the frame, and a tap anywhere to hurry it on.
-- Numbers: CaseConfig.show; TUNING.md "The case's show".
--
-- In Studio the LocalPlayer attributes CaseRate (the clock's speed; 0 holds
-- the frame) and CaseSeek (jump the clock to that second) are for judging or
-- capturing a beat.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local CaseConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CaseConfig"))
local CaseLook = require(script.Parent:WaitForChild("CaseLook"))
local CaseReel = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CaseReel"))
local CaseWheel = require(script.Parent:WaitForChild("CaseWheel"))

local CaseFx = {}

local SHOW = CaseConfig.show
-- Whether an opening has been drawn this session (CaseConfig.show.curtain.first).
local warmed = false

local function asset(id: number): string
	return "rbxassetid://" .. tostring(id)
end

local function sstep(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

local function screen(name: string, order: number): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.ScreenInsets = Enum.ScreenInsets.None -- under the notch too
	g.DisplayOrder = order
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return g
end

export type Show = {
	-- Starts the effects on a playing opening and lets the scene in.
	-- (No stage, the look could not be built: the scene is only let in.)
	play: (ctrl: any, stage: CaseLook.Stage?, tier: string, reel: CaseReel.Reel?) -> (),
	-- Through black: `teardown` runs while the screen is covered.
	close: (teardown: () -> ()) -> (),
}

-- Covers the screen (yields until it is black) and holds the opening's
-- clock; `play` lets it run.
function CaseFx.open(opening: any): Show
	local C = SHOW.curtain
	-- Under the case's top row (11) on the way in, so its title stands on the
	-- black; over it and the card (10) on the way out.
	local curtain = screen("HajwalaCaseCurtain", 10)
	local black = Instance.new("Frame")
	black.BorderSizePixel = 0
	black.BackgroundColor3 = Color3.new(0, 0, 0)
	black.BackgroundTransparency = 1
	black.Size = UDim2.fromScale(1, 1)
	black.Active = true -- taps stop here while it is up
	black.Parent = curtain
	-- (Shown only while it covers or fades: a clear frame would still take
	-- every tap meant for the card.)
	local function fade(to: number, seconds: number)
		black.Visible = true
		local tw = TweenService:Create(black, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = to })
		tw:Play()
		tw.Completed:Wait()
		black.Visible = to < 1
	end
	opening.Rate = 0
	fade(0, C.out)

	local stops: { () -> () } = {}
	local closed = false

	-- the scene let in: once the paintings are fetched and have been drawn
	-- under the black for a moment
	local function letIn(rate: () -> number)
		task.spawn(function()
			local t0 = os.clock()
			while not CaseLook.fetched() and os.clock() - t0 < C.wait do
				task.wait(0.05)
			end
			task.wait(if warmed then C.hold else C.first)
			warmed = true
			if closed then
				return
			end
			opening.Rate = rate()
			fade(1, C.fadeIn)
		end)
	end

	local function play(ctrl: any, stage: CaseLook.Stage?, tier: string, reel: CaseReel.Reel?)
		if not stage or not reel then
			letIn(function()
				return 1
			end)
			return
		end
		local T = opening.T
		local curves = opening.Curves
		local power = SHOW.power[tier] or 0.5
		-- Everything is lit as the lamp is until the reel has stopped, then in
		-- the drop's tier colour (`paint`); the opening itself is the same for
		-- every tier.
		local OPENING = SHOW.opening
		local color = CaseConfig.reel.warm
		local won = stage.tierColor
		local toolbox = stage.toolbox
		local wheel = CaseWheel.new(stage.folder, toolbox, reel, T)
		table.insert(stops, wheel.destroy)
		local IM = SHOW.images

		local folder = Instance.new("Folder")
		folder.Name = "CaseFx"
		folder.Parent = stage.folder
		table.insert(stops, function()
			folder:Destroy()
		end)

		local function anchor(name: string, size: Vector3): Part
			local p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Transparency = 1
			p.Size = size
			p.CFrame = toolbox:GetPivot()
			p.Parent = folder
			return p
		end
		-- a picture that faces the eye, `studs` across
		local function board(name: string, studs: Vector2, image: number, tint: Color3): (Part, ImageLabel)
			local p = anchor(name, Vector3.new(0.2, 0.2, 0.2))
			local b = Instance.new("BillboardGui")
			b.Size = UDim2.new(studs.X, 0, studs.Y, 0)
			b.LightInfluence = 0
			b.Brightness = 1
			b.Adornee = p
			b.Parent = p
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = asset(image)
			img.ImageColor3 = tint
			img.ImageTransparency = 1
			img.Parent = b
			return p, img
		end
		-- a picture lying flat, `studs` across and deep; or, `upright`, standing
		-- square to the box's front (a picture that faces the eye is cut by
		-- whatever of the box stands nearer than its middle)
		local function flat(name: string, studs: Vector2, image: number, tint: Color3, upright: boolean?): (Part, ImageLabel)
			local p = anchor(name, if upright then Vector3.new(studs.X, studs.Y, 0.02) else Vector3.new(studs.X, 0.02, studs.Y))
			local g = Instance.new("SurfaceGui")
			g.Face = if upright then Enum.NormalId.Front else Enum.NormalId.Top
			g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			g.CanvasSize = Vector2.new(256, 256)
			g.LightInfluence = 0
			g.Brightness = 1
			g.Parent = p
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = asset(image)
			img.ImageColor3 = tint
			img.ImageTransparency = 1
			img.Parent = g
			return p, img
		end
		local function emitter(name: string, size: Vector3, image: number): (Part, ParticleEmitter)
			local p = anchor(name, size)
			local e = Instance.new("ParticleEmitter")
			e.Texture = asset(image)
			e.Rate = 0
			e.LightEmission = 1
			e.LightInfluence = 0
			e.Parent = p
			return p, e
		end
		local white = Color3.new(1, 1, 1)
		local pale = color:Lerp(white, SHOW.pale)

		local seam, seamImg = flat("Seam", SHOW.seam.size, IM.glow, color, true)
		local seamLine, seamLineImg = flat("SeamLine", SHOW.seam.line, IM.glow, color:Lerp(white, 0.6), true)
		local inside, insideImg = flat("Inside", SHOW.inside.size, IM.glow, color)
		local core, coreImg = flat("InsideCore", SHOW.inside.size * 0.6, IM.glow, white)
		local spill, spillImg = flat("Spill", SHOW.spill.size, IM.glow, color)
		local plume, plumeImg = board("Plume", SHOW.plume.size, IM.glow, color)
		local pillar, pillarImg = board("Pillar", SHOW.pillar.size, IM.pillar, pale)
		local ring, ringImg = flat("Ring", Vector2.new(SHOW.ring.from, SHOW.ring.from), IM.ring, pale)
		local raysSize = SHOW.rays.size * (0.75 + 0.35 * power)
		local rays, raysImg = board("Rays", Vector2.new(raysSize, raysSize), IM.rays, pale)
		local rays2, rays2Img = board("Rays2", Vector2.new(raysSize, raysSize) * SHOW.rays.second.scale, IM.rays, color)
		local halo, haloImg = board("Halo", Vector2.new(SHOW.halo.size, SHOW.halo.size), IM.glow, color)

		local SP = SHOW.sparks
		-- { picture, how far toward white } for each lit picture
		local lit0: { { img: ImageLabel, pale: number } } = {
			{ img = seamImg, pale = 0 }, { img = seamLineImg, pale = 0.6 }, { img = insideImg, pale = 0 },
			{ img = spillImg, pale = 0 }, { img = plumeImg, pale = 0 }, { img = pillarImg, pale = SHOW.pale },
			{ img = ringImg, pale = SHOW.pale }, { img = raysImg, pale = SHOW.pale }, { img = rays2Img, pale = 0 },
			{ img = haloImg, pale = 0 },
		}
		local sparksAt, sparks = emitter("Sparks", Vector3.new(7, 0.2, 3), IM.dot)
		sparks.EmissionDirection = Enum.NormalId.Top
		sparks.Speed = SP.speed
		sparks.Lifetime = SP.life
		sparks.SpreadAngle = Vector2.new(SP.spread, SP.spread)
		sparks.Acceleration = Vector3.new(0, -SP.gravity, 0)
		sparks.Drag = 1.2
		sparks.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, SP.size), NumberSequenceKeypoint.new(0.6, SP.size * 0.7), NumberSequenceKeypoint.new(1, 0) })
		sparks.Color = ColorSequence.new(white, color)
		sparks.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.1), NumberSequenceKeypoint.new(1, 1) })

		local SM = SHOW.smoke
		local smokeAt, smoke = emitter("Smoke", Vector3.new(8, 0.2, 3.5), IM.puff)
		smoke.EmissionDirection = Enum.NormalId.Top
		smoke.Speed = NumberRange.new(1.5, 4)
		smoke.Lifetime = SM.life
		smoke.SpreadAngle = Vector2.new(30, 30)
		smoke.Acceleration = Vector3.new(0, SM.rise, 0)
		smoke.Drag = 1
		smoke.Rotation = NumberRange.new(0, 360)
		smoke.RotSpeed = NumberRange.new(-25, 25)
		smoke.Size = NumberSequence.new(SM.size[1], SM.size[2])
		smoke.Color = ColorSequence.new(color:Lerp(Color3.fromRGB(200, 185, 170), 0.45))
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, SM.alpha), NumberSequenceKeypoint.new(1, 1) })
		smoke.LightEmission = 0.5

		local G = SHOW.glitter
		local glitterAt, glitter = emitter("Glitter", G.size, IM.dot)
		glitter.Shape = Enum.ParticleEmitterShape.Box
		glitter.Lifetime = G.life
		glitter.Speed = G.speed
		glitter.SpreadAngle = Vector2.new(180, 180)
		glitter.Acceleration = Vector3.new(0, G.lift, 0)
		glitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, G.sizes[1]), NumberSequenceKeypoint.new(0.5, G.sizes[2]), NumberSequenceKeypoint.new(1, 0) })
		glitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(1, 1) })
		glitter.Color = ColorSequence.new(white, color)


		local painted = -1
		local function paint(k: number)
			if math.abs(k - painted) < 0.004 then
				return
			end
			painted = k
			local c = color:Lerp(won, k)
			for _, e in lit0 do
				e.img.ImageColor3 = c:Lerp(white, e.pale)
			end
			sparks.Color = ColorSequence.new(white, c)
			glitter.Color = ColorSequence.new(white, c)
			smoke.Color = ColorSequence.new(c:Lerp(Color3.fromRGB(200, 185, 170), 0.45))
			stage.tint(k)
		end

		-- the frame's own layer: dark corners, the flash, the tap that skips
		local gui = screen("HajwalaCaseFx", 9) -- under the card
		table.insert(stops, function()
			gui:Destroy()
		end)
		local vignette = Instance.new("ImageLabel")
		vignette.BackgroundTransparency = 1
		vignette.Size = UDim2.fromScale(1, 1)
		vignette.Image = asset(SHOW.vignette.image)
		vignette.ImageTransparency = SHOW.vignette.alpha
		vignette.Parent = gui
		local flash = Instance.new("Frame")
		flash.BorderSizePixel = 0
		flash.BackgroundColor3 = pale
		flash.BackgroundTransparency = 1
		flash.Size = UDim2.fromScale(1, 1)
		flash.Parent = gui

		-- sounds
		local group = SoundService:FindFirstChild("UI")
		local sounds: { [string]: Sound } = {}
		local function sound(name: string, kind: string): Sound
			local def = SHOW.sounds[kind]
			local s = Instance.new("Sound")
			s.Name = "Case_" .. name
			s.SoundId = asset(def.id)
			s.Volume = def.volume
			if group and group:IsA("SoundGroup") then
				s.SoundGroup = group
			end
			s.Parent = SoundService
			sounds[name] = s
			table.insert(stops, function()
				s:Destroy()
			end)
			return s
		end
		local voices: { [string]: string } = { hop = "hop", rattle = "rattle", latch = "latch", latch2 = "latch", suck = "suck", lid = "lid", whoosh = "whoosh", whoosh2 = "whoosh", chime = "chime", hit = "hop", hit2 = "lid" }
		for name, kind in voices do
			sound(name, kind)
		end
		local function say(name: string, kind: string, volume: number?, pitch: number?)
			local def = SHOW.sounds[kind]
			local s = sounds[name]
			if not s or def.volume <= 0 then
				return
			end
			s.Volume = def.volume * (volume or 1)
			s.PlaybackSpeed = pitch or 1
			s.TimePosition = def.from
			s:Play()
		end
		local function hush(name: string, seconds: number)
			local s = sounds[name]
			if s and s.IsPlaying then
				local tw = TweenService:Create(s, TweenInfo.new(seconds), { Volume = 0 })
				tw:Play()
				tw.Completed:Once(function()
					s:Stop()
				end)
			end
		end

		-- The reel's tick: a few copies, since one is still sounding when the
		-- next edge comes.
		local ticks: { Sound } = {}
		for i = 1, 4 do
			ticks[i] = sound("tick" .. i, "tick")
		end
		local ticked = 0
		local function tick(speed: number)
			ticked = ticked % #ticks + 1
			local s = ticks[ticked]
			-- fast: light and high; slow: each one counts
			local slow = 1 - math.clamp(speed / 14, 0, 1)
			s.Volume = SHOW.sounds.tick.volume * (0.45 + 0.55 * slow)
			s.PlaybackSpeed = 1.25 - 0.35 * slow
			s.TimePosition = SHOW.sounds.tick.from
			s:Play()
		end

		-- What happens once as the clock passes a second: { at, what }.
		local beats: { { at: number, run: () -> () } } = {}
		local function at(when: number, run: () -> ())
			table.insert(beats, { at = when, run = run })
		end
		for i, land in opening.HopLand do
			local h = SHOW.hops[i] or SHOW.hops[#SHOW.hops]
			at(land, function()
				say("hop", "hop", h.volume, h.pitch)
			end)
		end
		at(3.2, function() -- CaseOpening's rattle begins
			say("rattle", "rattle")
		end)
		at(T.latch - 0.03, function()
			hush("rattle", 0.12)
		end)
		at(T.latch, function()
			say("latch", "latch")
		end)
		at(T.latch + 0.08, function()
			say("latch2", "latch", 0.85, 1.08)
		end)
		at(T.open - (SHOW.sounds.suck.lead or 0), function()
			say("suck", "suck", 0.6 + 0.4 * OPENING)
		end)
		at(T.open, function()
			say("lid", "lid", 0.7 + 0.3 * OPENING, 0.9)
			sparks:Emit(math.floor(SP.count * OPENING))
			smoke:Emit(math.max(3, math.floor(SM.count * OPENING)))
		end)
		at(T.deal, function() -- the cards out of the box
			say("whoosh", "whoosh", 1, 0.9)
		end)
		at(T.spin, function() -- the reel away
			say("whoosh2", "whoosh", 1.3, 1.15)
		end)
		at(T.win, function() -- the winner
			say("hit", "hop", 0.5 + 0.5 * power, 0.8)
			say("chime", "chime", 0.6 + 0.4 * power, 1.12 - 0.2 * power)
			sparks:Emit(math.floor(SP.count * power))
		end)
		at(T.win + 0.1, function()
			say("whoosh", "whoosh", 0.8, 0.75)
		end)

		-- a tap anywhere runs it on to just before the reel stops
		local skip = Instance.new("TextButton")
		skip.BackgroundTransparency = 1
		skip.Text = ""
		skip.Size = UDim2.fromScale(1, 1)
		skip.Parent = gui
		skip.Activated:Connect(function()
			if ctrl:Skip() then
				hush("rattle", 0.05)
				hush("hop", 0.05)
			end
		end)

		local prevEdge, prevPlace = CaseReel.edges(reel.from), reel.from
		local prev = ctrl:Time()
		local conn = RunService.RenderStepped:Connect(function()
			local t = ctrl:Time()
			-- beats, when the clock runs forward over them (not on a jump back, nor a long jump on)
			if t > prev and t - prev < 0.5 then
				for _, b in beats do
					if prev < b.at and t >= b.at then
						b.run()
					end
				end
			end
			-- the reel, and a tick as each card's edge passes the pointer
			wheel.step(t)
			local place = wheel.place(t)
			local edge = CaseReel.edges(place)
			if edge > prevEdge and t > prev and t < T.stop + 0.05 then
				tick((place - prevPlace) / math.max(t - prev, 1e-3))
			end
			prevEdge, prevPlace = edge, place
			prev = t
			skip.Visible = t < T.stop - 1
			local k = curves.won(t)
			paint(k)
			-- a tier's share of the show, once it may be known
			local share = OPENING + (power - OPENING) * k

			local cf = toolbox:GetPivot()
			local eye = workspace.CurrentCamera.CFrame
			local open, leak, kick, focus = curves.open(t), curves.leak(t), curves.kick(t) + curves.hit(t) * k, curves.focus(t)
			local pulse = 1 + 0.08 * math.sin(t * 4.6) + 0.04 * math.sin(t * 11.3)
			local lit = open * pulse * (1 - 0.35 * focus)
			local function show(img: ImageLabel, alpha: number)
				img.ImageTransparency = 1 - math.clamp(alpha, 0, 1)
			end

			seam.CFrame = cf * CFrame.new(SHOW.seam.at)
			seamLine.CFrame = seam.CFrame * CFrame.new(0, 0, -0.03)
			show(seamImg, leak * 1.3 * SHOW.seam.alpha * (0.6 + 0.4 * share))
			show(seamLineImg, leak * 1.6 * SHOW.seam.alpha)

			inside.CFrame = cf * CFrame.new(SHOW.inside.at)
			show(insideImg, lit * SHOW.inside.alpha)
			core.CFrame = cf * CFrame.new(SHOW.inside.at + Vector3.new(0, 0.05, 0))
			show(coreImg, lit * SHOW.inside.core * (0.5 + 0.5 * share))

			local _, yaw = cf:ToEulerAnglesYXZ()
			spill.CFrame = CFrame.new(cf.Position.X, stage.benchY + 0.01, cf.Position.Z) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, SHOW.spill.ahead)
			show(spillImg, (lit * 0.8 + kick + leak * 0.5) * SHOW.spill.alpha * (0.6 + 0.4 * share))

			plume.CFrame = cf * CFrame.new(SHOW.plume.at)
			show(plumeImg, (lit * 0.6 + kick) * SHOW.plume.alpha * (0.55 + 0.45 * share))

			pillar.CFrame = cf * CFrame.new(SHOW.pillar.at + Vector3.new(0, SHOW.pillar.size.Y / 2, 0))
			show(pillarImg, (kick * SHOW.pillar.kick + lit * SHOW.pillar.stay) * (0.4 + 0.6 * share))

			-- the flash and the ring: at the opening, and again on the winner
			local since = if t >= T.win then t - T.win else t - T.open
			flash.BackgroundColor3 = if t >= T.win then won:Lerp(white, SHOW.pale) else pale
			flash.BackgroundTransparency = if since >= 0 then 1 - SHOW.flash.alpha * (if t >= T.win then power else OPENING) * math.exp(-SHOW.flash.decay * since) else 1

			local R = SHOW.ring
			local a = since / R.seconds
			if a > 0 and a < 1 then
				local wide = R.from + (R.to - R.from) * (1 - (1 - a) ^ 3) * (0.6 + 0.4 * share)
				ring.Size = Vector3.new(wide, 0.02, wide * 0.8)
				ring.CFrame = CFrame.new(cf.Position.X, stage.benchY + 0.02, cf.Position.Z)
				show(ringImg, (1 - a) ^ 1.5 * R.alpha * (0.5 + 0.5 * share))
			else
				show(ringImg, 0)
			end

			sparksAt.CFrame = cf * CFrame.new(0, 5, 0)
			smokeAt.CFrame = cf * CFrame.new(0, 4.6, 0)

			-- behind the winner, once it has come forward
			local up = sstep(T.win, T.win + 0.55, t)
			local at0 = wheel.at()
			local behind = at0 + eye.LookVector * SHOW.rays.back
			rays.CFrame = CFrame.new(behind)
			rays2.CFrame = CFrame.new(behind)
			halo.CFrame = CFrame.new(behind)
			raysImg.Rotation = t * SHOW.rays.spin
			rays2Img.Rotation = t * SHOW.rays.second.spin
			local strength = up * (0.55 + 0.45 * power) * pulse
			show(raysImg, strength * SHOW.rays.alpha)
			show(rays2Img, strength * SHOW.rays.second.alpha)
			show(haloImg, up * SHOW.halo.alpha * (0.6 + 0.4 * power))
			glitterAt.CFrame = CFrame.new(at0)
			glitter.Rate = if t < T.win then 0 elseif t < T.move then G.rise * power else G.rate * (0.5 + 0.5 * power)
		end)
		table.insert(stops, function()
			conn:Disconnect()
		end)

		-- Studio: the clock's speed and position, for judging a beat
		local player = Players.LocalPlayer
		local function rate(): number
			local r = if RunService:IsStudio() then player:GetAttribute("CaseRate") else nil
			return if type(r) == "number" then r else 1
		end
		if RunService:IsStudio() then
			local c1 = player:GetAttributeChangedSignal("CaseRate"):Connect(function()
				opening.Rate = rate()
			end)
			local c2 = player:GetAttributeChangedSignal("CaseSeek"):Connect(function()
				local to = player:GetAttribute("CaseSeek")
				if type(to) == "number" then
					ctrl:Seek(to)
				end
			end)
			table.insert(stops, function()
				c1:Disconnect()
				c2:Disconnect()
			end)
		end

		letIn(rate)
	end

	local function close(teardown: () -> ())
		if closed then
			return
		end
		closed = true
		curtain.DisplayOrder = 12
		fade(0, C.leave)
		for i = #stops, 1, -1 do
			stops[i]()
		end
		table.clear(stops)
		opening.Rate = 1
		teardown()
		task.spawn(function()
			task.wait(0.05) -- a frame of the store under the black
			fade(1, C.fadeIn * 0.7)
			curtain:Destroy()
		end)
	end

	return { play = play, close = close }
end

return CaseFx
