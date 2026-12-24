--[[
  CaseOpening  (ModuleScript in ReplicatedStorage, next to CaseCard)

  local CaseOpening = require(ReplicatedStorage.CaseOpening)
  CaseOpening.Prepare(workspace.CaseScene)                 -- once on load: closes lid, hides swatch
  local ctrl = CaseOpening.Play(workspace.CaseScene, {
      name = "NEBULA", rarity = "Epic",
      onEquip = function(equipped) end,
      onCollect = function() end,
  })
  ctrl:Stop()                                              -- optional; COLLECT calls it for you

  All motion is one timeline (t = seconds since Play), ported 1:1 from the HTML prototype.
  Run SetupScene.lua in the Command Bar first.

  Hajwala, 2026-11-19 (the owner: "have another look at the case opening animation and really
  enhance/polish it completely"); every change is marked "Hajwala":
    * the prototype's squash and stretch, which the port left out ("Roblox models only scale
      uniformly"): the box's parts are placed one by one each frame, so the box can be squashed
      along its own height (boxPose's sq, the prototype's numbers) and widened to keep its volume;
    * the handle rattles and swings as in the prototype;
    * ctrl:Time(), ctrl:Seek(t) and ctrl:Skip() (a tap jumps the wait to the latches), and
      CaseOpening.Rate (the clock's speed; Studio's CaseRate attribute sets it, 0 holds a frame);
    * CaseOpening.HopLand, the hops' landing times, for whoever times sounds and effects to them.

  Hajwala, 2026-12-25 (the owner: "change the way it works, have it open and then spin through the
  options kind of above the case - like a csgo case but in 3d over the case"):
    * the box opens first, sooner (T.start: the clock begins at the second hop), and the swatch
      that rose out of it is gone: the reel over the box (client/CaseWheel, CaseConfig.reel) runs
      from T.spin to T.stop, and the winner's card comes forward at T.win. This module keeps the
      box, the camera, the light and the result card; it knows only when the reel's parts happen;
    * the camera stands square to the reel while it runs, closing in as it slows (CAM_M);
    * ctrl:Skip() runs the clock fast instead of jumping it, up to just before the reel stops.

  Hajwala, 2026-12-25, later (the owner: "no need for that bouncing animation at the beggning it can
  be a bit more subtle. the rolling and item reveal need to be way better"):
    * the hops, the rattle, the squash and stretch and the lid's bounces are gone: the camera moves
      in, the latches let go, the lid swings up in one move;
    * the camera frames the reel, the box's open top under it, and moves in as the reel slows; it
      stays square to the winner, which lands facing it at T.hit;
    * the result is drawn by whoever plays the opening (data.card: Show, Hide, SetTag, Destroy, as
      CaseCard has them; UI/Screens/CaseResult here); without one it is still CaseCard.
]]

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local CaseCard = require(script.Parent:WaitForChild("CaseCard"))

local CaseOpening = {}

CaseOpening.Config = {
	FOV = 38,
	ClockTime = 0, Brightness = 0,
	Ambient = Color3.fromRGB(46, 36, 52), AmbientOpen = Color3.fromRGB(62, 44, 96),
	OutdoorAmbient = Color3.fromRGB(10, 7, 5),
	EnvironmentDiffuseScale = 0.25, EnvironmentSpecularScale = 0.6,
	TintIdle = Color3.fromRGB(255, 248, 240), TintOpen = Color3.fromRGB(246, 238, 255),
	BloomIdle = 0.42, BloomOpen = 0.62,
	-- Hajwala: the focus blur on or off (on the phone emulator it drew the box, a little out of
	-- focus once the swatch is up, as coarse blocks).
	DepthOfField = true,
}
-- Hajwala: the clock's speed (1 = real time; 0 holds the frame).
CaseOpening.Rate = 1
local CFG = CaseOpening.Config

-- Hajwala: the latches, the lid; the cards leaving the box, the reel's run and its stop; the winner
-- leaving the reel (win) and landing (hit); the result.
local REEL = require(script.Parent:WaitForChild("Shared"):WaitForChild("CaseConfig")).reel
local T = { start = 0, latch = 0.75, open = 1.15, deal = 1.6 }
T.spin = T.deal + 0.55
T.stop = T.spin + REEL.seconds
T.win = T.stop + REEL.settle + 0.3
T.hit = T.win + REEL.winner.seconds * 0.93
T.card = T.hit + 0.06
CaseOpening.T = T

-- ── math ─────────────────────────────────────────────────────
local pi = math.pi
local function clamp(x, a, b) return math.min(b or 1, math.max(a or 0, x)) end
local function sstep(a, b, x) local t = clamp((x - a) / (b - a)) return t * t * (3 - 2 * t) end
local function easeOutBack(x) local c1 = 1.5 local c3 = c1 + 1 return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2 end
local function easeOutExpo(x) return x >= 1 and 1 or 1 - 2 ^ (-10 * x) end
local function punch(a) return a > 0 and math.exp(-5 * a) * (1 - math.exp(-45 * a)) or 0 end

-- box offset in metres (prototype axes) + tilt: it stands still, and leans back a hair as the lid
-- goes (Hajwala: the hops and the rattle were here)
local function boxPose(t)
	return 0, 0, -0.012 * punch(t - T.open), 0
end
-- Hajwala: the handle swings a little as the lid goes
local function handleAngle(t)
	return t > T.open and math.exp(-3 * (t - T.open)) * math.sin((t - T.open) * 9) * 0.16 or 0
end

-- positive = open (Hajwala: a crack as the latches let go, then one move, slowing into its stop)
local function lidAngle(t)
	local a = t - T.open
	local crack = 0.035 * sstep(T.latch + 0.05, T.open, t)
	if a <= 0 then return crack end
	return crack + (1.98 - crack) * (1 - (1 + 6.2 * a) * math.exp(-6.2 * a))
end
local function latchAngle(t, t0)
	return t > t0 and 2.0 * easeOutBack(clamp((t - t0) / 0.16)) or 0
end

local function swing(t)
	local z, x = math.sin(t * 0.8) * 0.004, math.sin(t * 0.63 + 1) * 0.003
	for _, im in ipairs({ { T.open, 0.008 }, { T.hit, 0.014 } }) do
		local a = t - im[1]
		if a > 0 then
			local e = im[2] * math.exp(-0.45 * a)
			z += e * math.sin(2.55 * a); x += e * 0.55 * math.sin(2.55 * a + 1.2)
		end
	end
	return x, z
end
local function shakeCam(t)
	local s = 0
	for _, im in ipairs({ { T.open, 0.003 }, { T.hit, 0.008 } }) do
		local a = t - im[1]
		if a > 0 then s += im[2] * math.exp(-9 * a) * math.sin(a * 48) end
	end
	return s * 0.4
end

-- prototype world (metres) → box-local studs
local function P(S, x, y, z)
	local dx, dy, dz = x, y - 0.9, z - 0.08
	local c, s = math.cos(0.22), math.sin(0.22)
	return Vector3.new(-(dx * c - dz * s), dy, -(dx * s + dz * c)) * S
end
local function D(S, x, y, z)
	local c, s = math.cos(0.22), math.sin(0.22)
	return Vector3.new(-(x * c - z * s), y, -(x * s + z * c)) * S
end
-- Hajwala: { second, where the camera stands, what it looks at }. In on the box; up over its open top
-- to the reel, square to it (x 0); closer while the reel slows; back a little for the winner, held
-- above the middle so the result has the foot of the screen.
local CAM_M = {
	{ 0, { 0.3, 1.5, 1.98 }, { 0.04, 1.14, 0 } },
	{ T.open, { 0.12, 1.42, 1.62 }, { 0.01, 1.12, 0.04 } },
	{ T.spin + 0.35, { 0, 1.62, 1.4 }, { 0, 1.42, 0.04 } },
	{ T.spin + 2.2, { 0, 1.61, 1.36 }, { 0, 1.425, 0.04 } },
	{ T.stop, { 0, 1.58, 1.2 }, { 0, 1.445, 0.04 } },
	{ T.win, { 0, 1.58, 1.18 }, { 0, 1.445, 0.04 } },
	{ T.hit, { 0, 1.6, 1.42 }, { 0, 1.42, 0.04 } },
	{ T.hit + 1.4, { 0, 1.6, 1.38 }, { 0, 1.42, 0.04 } },
}
local function hermite(keys, i, k, u)
	local n = #keys
	local function Pk(j) return keys[math.clamp(j, 1, n)][k] end
	local function Tm(j) return keys[math.clamp(j, 1, n)][1] end
	local dt = Tm(i + 1) - Tm(i)
	local m0 = i > 1 and (Pk(i + 1) - Pk(i - 1)) * (dt / (Tm(i + 1) - Tm(i - 1))) or Vector3.zero
	local m1 = i + 2 <= n and (Pk(i + 2) - Pk(i)) * (dt / (Tm(i + 2) - Tm(i))) or Vector3.zero
	local u2, u3 = u * u, u * u * u
	return Pk(i) * (2 * u3 - 3 * u2 + 1) + m0 * (u3 - 2 * u2 + u) + Pk(i + 1) * (-2 * u3 + 3 * u2) + m1 * (u3 - u2)
end
local function cameraAt(st, t)
	local K, S = st.camKeys, st.S
	local pos, tgt
	local i = 1
	while i < #K and t >= K[i + 1][1] do i += 1 end
	if i == #K then
		pos, tgt = K[i][2], K[i][3]
		local hh = t - K[i][1]
		pos += D(S, math.sin(hh * 0.25) * 0.025, 0, -math.min(hh, 8) * 0.003)
	else
		local u = clamp((t - K[i][1]) / (K[i + 1][1] - K[i][1]))
		pos, tgt = hermite(K, i, 2, u), hermite(K, i, 3, u)
	end
	pos += D(S, math.sin(t * 0.5) * 0.008, math.sin(t * 0.37) * 0.005, 0)
	local s = shakeCam(t)
	pos += D(S, s, s * 0.6, 0)
	tgt += D(S, s * 0.5, 0, 0)
	return pos, tgt
end

-- Hajwala: the timeline's own curves, for the effects played around it (client/CaseFx), so
-- their numbers stay here: the light leaking under the lid before it opens, how open the box is
-- (0..1), the dimming while the reel runs, the opening's kick, the winner's light and its landing.
CaseOpening.Curves = {
	leak = function(t) return t < T.open + 0.3 and sstep(T.latch + 0.05, T.open, t) * (1 - sstep(T.open, T.open + 0.3, t)) or 0 end,
	open = function(t) return sstep(T.open, T.open + 0.6, t) end,
	-- the room dimmed while the reel runs and behind the winner
	focus = function(t) return sstep(T.spin - 0.4, T.spin + 0.3, t) * (1 - 0.35 * sstep(T.hit, T.hit + 0.5, t)) end,
	kick = function(t) return 0.4 * punch(t - T.open) end,
	-- 0 until the winner leaves the reel, 1 as it lands: the drop's own light
	won = function(t) return sstep(T.win, T.hit, t) end,
	hit = function(t) return punch(t - T.hit) end,
}

-- ── scene state ──────────────────────────────────────────────
local function findAll(parent, names)
	local want, out = {}, {}
	for _, n in ipairs(names) do want[string.lower(n)] = true end
	for _, d in ipairs(parent:GetDescendants()) do
		if want[string.lower(d.Name)] and (d:IsA("Model") or d:IsA("BasePart")) then table.insert(out, d) end
	end
	return out
end

local cache = setmetatable({}, { __mode = "k" })
local function getState(scene)
	if cache[scene] then return cache[scene] end
	local toolbox = scene:FindFirstChild("Toolbox")
	assert(toolbox and toolbox.PrimaryPart, "[CaseOpening] Run SetupScene.lua in the Command Bar first")
	local st = { scene = scene, toolbox = toolbox }
	st.S = toolbox:GetAttribute("StudsPerMeter") or 1 / 0.28
	st.baseCF = toolbox:GetPivot()
	local function rel(o) return st.baseCF:ToObjectSpace(o:GetPivot()) end
	st.lid = findAll(toolbox, { "Lid" })[1]
	if st.lid then st.lidRel = rel(st.lid) end
	st.latches = {}
	for i, l in ipairs(findAll(toolbox, { "LatchL", "LatchR", "latch_lever" })) do
		st.latches[i] = { obj = l, rel = rel(l), t0 = T.latch + (i - 1) * 0.11 }
	end
	-- Hajwala: every part of the box by where it rests in the box's own space, and what it
	-- turns with (the lid, the handle on the lid, a latch), so a frame can place each one.
	local handle = st.lid and findAll(st.lid, { "handle" })[1]
	st.parts, st.list, st.cfs = {}, {}, {}
	local hLow, hHigh
	for _, d in ipairs(toolbox:GetDescendants()) do
		if d:IsA("BasePart") then
			local e = { part = d, rel = st.baseCF:ToObjectSpace(d.CFrame) }
			if handle and d:IsDescendantOf(handle) then
				e.group = "handle"
				local p = e.rel.Position
				hLow = hLow and hLow:Min(p) or p
				hHigh = hHigh and hHigh:Max(p) or p
			elseif st.lid and (d == st.lid or d:IsDescendantOf(st.lid)) then
				e.group = "lid"
			else
				for i, l in ipairs(st.latches) do
					if d == l.obj or d:IsDescendantOf(l.obj) then e.group = i end
				end
			end
			table.insert(st.parts, e)
			table.insert(st.list, d)
		end
	end
	-- the handle swings about its foot on the lid
	if hLow then st.handleAt = Vector3.new((hLow.X + hHigh.X) / 2, hLow.Y, (hLow.Z + hHigh.Z) / 2) end
	st.swatch = scene:FindFirstChild("Swatch")
	st.swatchParts = {} -- Hajwala: the old swatch stays in the scene, never shown
	if st.swatch then
		if st.swatch:IsA("BasePart") then table.insert(st.swatchParts, st.swatch) end
		for _, d in ipairs(st.swatch:GetDescendants()) do if d:IsA("BasePart") then table.insert(st.swatchParts, d) end end
	end
	st.lamp = scene:FindFirstChild("Lamp")
	if st.lamp then st.lampRest = st.lamp:GetPivot() end
	st.lights = {}
	for _, d in ipairs(scene:GetDescendants()) do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Case_" then
			local l = d:FindFirstChild("Light")
			if l then st.lights[string.sub(d.Name, 6)] = l end
		end
	end
	local att = toolbox.PrimaryPart:FindFirstChild("Case_Dust")
	st.dust = att and att:FindFirstChildOfClass("ParticleEmitter")
	st.camKeys = {}
	for i, k in ipairs(CAM_M) do
		st.camKeys[i] = { k[1], P(st.S, table.unpack(k[2])), P(st.S, table.unpack(k[3])) }
	end
	st.dustEvents = { { T.open, 10 } }
	cache[scene] = st
	return st
end

-- Hajwala: a turn about the box's width through a point, in the box's own space
local function about(at, angle)
	return CFrame.new(at) * CFrame.Angles(angle, 0, 0) * CFrame.new(-at)
end
local function setLight(st, name, k)
	local l = st.lights[name]
	if l then l.Brightness = (l:GetAttribute("BaseBrightness") or 1) * math.max(0, k) end
end

-- one frame of the timeline
local function apply(st, t, prevT, cam, card)
	local S = st.S
	local x, y, rx, rz = boxPose(t)
	local boxCF = st.baseCF * CFrame.new(-x * S, y * S, 0) * CFrame.Angles(-rx, 0, -rz)
	-- Hajwala: each part placed from where it rests (the lid, the handle and the latches turned
	-- about their hinges first). It was toolbox:PivotTo and a PivotTo each for the lid and latches.
	local lidX = st.lidRel and about(st.lidRel.Position, lidAngle(t))
	local handleX = (lidX and st.handleAt) and lidX * about(st.handleAt, handleAngle(t))
	local latchX = {}
	for i, l in ipairs(st.latches) do latchX[i] = about(l.rel.Position, -latchAngle(t, l.t0)) end
	for i, e in ipairs(st.parts) do
		local l, g = e.rel, e.group
		if g == "lid" then
			l = lidX * l
		elseif g == "handle" then
			l = (handleX or lidX) * l
		elseif g then
			l = latchX[g] * l
		end
		st.cfs[i] = boxCF * l
	end
	workspace:BulkMoveTo(st.list, st.cfs, Enum.BulkMoveMode.FireCFrameChanged)

	if st.lamp then
		local sx, sz = swing(t)
		st.lamp:PivotTo(st.lampRest * CFrame.Angles(-sx, 0, -sz))
	end

	for _, p in ipairs(st.swatchParts) do p.LocalTransparencyModifier = 1 end

	-- lights
	local p = sstep(T.open, T.open + 0.35, t)
	local focus = CaseOpening.Curves.focus(t)
	local pulse = 1 + 0.08 * math.sin(t * 4.6) + 0.04 * math.sin(t * 11.3)
	local leak = CaseOpening.Curves.leak(t)
	setLight(st, "LampLight", (1 - 0.55 * p) * (1 - 0.35 * focus))
	setLight(st, "RimLight", 1 - 0.3 * p)
	setLight(st, "WallLight", 1 - 0.6 * p)
	setLight(st, "LeftCool", 1 + 0.33 * p)
	setLight(st, "BoxLight", (0.9 * p * pulse + 0.3 * leak + 0.5 * punch(t - T.open) + 1.6 * punch(t - T.hit)) * (1 - 0.3 * focus))
	setLight(st, "PurpleRoom", p * (1 - 0.4 * focus))
	setLight(st, "PurpleFill", p * (1 - 0.3 * focus))
	setLight(st, "Reveal", sstep(T.win, T.hit, t))

	-- dust
	if st.dust then
		for _, e in ipairs(st.dustEvents) do
			if prevT < e[1] and t >= e[1] then st.dust:Emit(e[2]) end
		end
	end

	if not cam then return end

	-- camera
	local lp, lt = cameraAt(st, t)
	local cp, ct = st.baseCF:PointToWorldSpace(lp), st.baseCF:PointToWorldSpace(lt)
	cam.CFrame = CFrame.lookAt(cp, ct)
	cam.FieldOfView = CFG.FOV + 0.8 * punch(t - T.open) + 2.2 * punch(t - T.hit)

	-- look
	Lighting.Ambient = CFG.Ambient:Lerp(CFG.AmbientOpen, p)
	local bloom, dof, cc = Lighting:FindFirstChild("Case_Bloom"), Lighting:FindFirstChild("Case_DOF"), Lighting:FindFirstChild("Case_Color")
	if bloom then bloom.Intensity = CFG.BloomIdle + (CFG.BloomOpen - CFG.BloomIdle) * p end
	if cc then cc.TintColor = CFG.TintIdle:Lerp(CFG.TintOpen, p) end
	if dof then
		-- Hajwala: on the box, then on the reel's front card
		local fp = st.baseCF:PointToWorldSpace(Vector3.new(0, 0.18 * S, 0):Lerp(Vector3.new(0, REEL.height, -REEL.ahead - 2), sstep(T.deal, T.spin, t)))
		dof.FocusDistance = (cp - fp).Magnitude
	end

	if card then card:SetTag(1 - sstep(T.open, T.open + 0.3, t)) end
end

local LIGHT_KEYS = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local function setEffects(on)
	for _, n in ipairs({ "Case_Bloom", "Case_DOF", "Case_Color" }) do
		local e = Lighting:FindFirstChild(n)
		if e then e.Enabled = on and (n ~= "Case_DOF" or CFG.DepthOfField ~= false) end -- Hajwala: the blur's switch
	end
end

-- ── public API ───────────────────────────────────────────────
function CaseOpening.Prepare(scene)
	local st = getState(scene)
	apply(st, 0, -1, nil, nil)
	return st
end

function CaseOpening.Play(scene, data)
	data = data or {}
	local st = getState(scene)
	local player = Players.LocalPlayer
	local cam = workspace.CurrentCamera
	local saved = { type = cam.CameraType, fov = cam.FieldOfView, light = {} }
	for _, k in ipairs(LIGHT_KEYS) do saved.light[k] = Lighting[k] end
	for _, k in ipairs(LIGHT_KEYS) do if CFG[k] ~= nil then Lighting[k] = CFG[k] end end
	setEffects(true)
	cam.CameraType = Enum.CameraType.Scriptable

	local card = data.card or CaseCard.new(player) -- Hajwala: or the caller's own
	local ctrl = { T = T }
	local t, prevT, shown, stopped = T.start, T.start - 0.001, false, false
	local hurry = nil -- Hajwala: the second a tap is running the clock on to
	local conn

	function ctrl:Stop()
		if stopped then return end
		stopped = true
		if conn then conn:Disconnect() end
		card:Destroy()
		apply(st, 0, -1, nil, nil)
		setEffects(false)
		for k, v in pairs(saved.light) do Lighting[k] = v end
		cam.CameraType = saved.type == Enum.CameraType.Scriptable and Enum.CameraType.Custom or saved.type
		cam.FieldOfView = saved.fov
	end
	function ctrl:Replay() t, prevT, shown, hurry = T.start, T.start - 0.001, false, nil; card:Hide() end
	-- Hajwala: the clock read, set, and hurried on to just before the reel stops (a tap; true if it did)
	function ctrl:Time() return t end
	function ctrl:Seek(nt)
		t, prevT, hurry = nt, nt - 0.001, nil
		if nt < T.card then shown = false; card:Hide() end
	end
	function ctrl:Skip()
		local to = T.stop - REEL.skipTo
		if stopped or hurry or t >= to - 0.1 then return false end
		hurry = to
		return true
	end

	card.OnEquip = data.onEquip
	card.OnCollect = function()
		if data.onCollect then data.onCollect() end
		ctrl:Stop()
	end

	conn = RunService.RenderStepped:Connect(function(dt)
		-- Hajwala: Rate, and a tap's hurry, never past the second it runs to
		local go = math.min(dt, 0.1) * (CaseOpening.Rate or 1)
		if hurry then
			go = math.min(go * REEL.hurry, math.max(hurry - t, 0) + 1e-4)
			if t + go >= hurry then hurry = nil end
		end
		t += go
		apply(st, t, prevT, cam, card)
		if not shown and t >= T.card then shown = true; card:Show(data) end
		prevT = t
	end)
	return ctrl
end

return CaseOpening
