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
}
local CFG = CaseOpening.Config

local T = { shake = 1.8, latch = 3.9, open = 4.2, rise = 4.85 }
T.spin = T.rise + 0.8
T.move = T.spin + 1.3
T.land = T.move + 0.5
T.card = T.spin + 1.15
CaseOpening.T = T

-- ── math ─────────────────────────────────────────────────────
local pi = math.pi
local function clamp(x, a, b) return math.min(b or 1, math.max(a or 0, x)) end
local function sstep(a, b, x) local t = clamp((x - a) / (b - a)) return t * t * (3 - 2 * t) end
local function easeOutBack(x) local c1 = 1.5 local c3 = c1 + 1 return 1 + c3 * (x - 1) ^ 3 + c1 * (x - 1) ^ 2 end
local function easeOutExpo(x) return x >= 1 and 1 or 1 - 2 ^ (-10 * x) end
local function punch(a) return a > 0 and math.exp(-5 * a) * (1 - math.exp(-45 * a)) or 0 end

local HOPS = { { 1.8, 0.014, 0.03 }, { 2.35, 0.022, -0.045 }, { 2.85, 0.032, 0.06 } }
local function hopDur(A) return 0.18 + A * 4 end
local HOP_LAND = {}
for i, h in ipairs(HOPS) do HOP_LAND[i] = h[1] + hopDur(h[2]) end
local function rattleK(t) return sstep(3.2, 3.42, t) * (1 - sstep(3.8, 3.84, t)) * (0.35 + 0.65 * sstep(3.2, 3.8, t)) end

-- box offset in metres (prototype axes) + tilt
local function boxPose(t)
	local x, y, rx, rz = 0, 0, 0, 0
	for _, h in ipairs(HOPS) do
		local ht, A, tilt = h[1], h[2], h[3]
		local D = hopDur(A)
		local a = (t - ht) / D
		if a > 0 and a < 1 then
			y += A * 4 * a * (1 - a)
			local s = math.sin(a * pi)
			rz += tilt * s; rx += tilt * 0.3 * s
		elseif a >= 1 then
			local b = t - ht - D
			if b < 1.2 then rz += tilt * 0.3 * math.exp(-12 * b) * math.sin(b * 40) end
		end
	end
	local k = rattleK(t)
	local f = 1 + 0.5 * sstep(3.2, 3.8, t)
	y += math.abs(math.sin(t * 26 * f)) * 0.009 * k
	rz += math.sin(t * 47 * f) * 0.022 * k
	rx += math.sin(t * 33.3 * f) * 0.011 * k
	x += math.sin(t * 39 * f) * 0.004 * k
	return x, y, rx, rz
end

-- positive = open
local function lidAngle(t)
	if t >= T.open then
		local a = t - T.open
		return 1.98 * (1 - math.exp(-6.5 * a) * math.abs(math.cos(9 * a)))
	end
	local ang = 0
	for _, h in ipairs(HOPS) do
		local a = t - h[1] - hopDur(h[2])
		if a > 0 and a < 0.4 then ang += 0.08 * math.sin(clamp(a / 0.14) * pi) * math.exp(-a * 6) end
	end
	ang += rattleK(t) * math.max(0, math.sin(t * 21)) * 0.07
	ang += sstep(T.open - 0.18, T.open - 0.03, t) * 0.04
	return ang
end
local function latchAngle(t, t0, seed)
	local base = t > t0 and 2.0 * easeOutBack(clamp((t - t0) / 0.12)) or 0
	return base + rattleK(t) * math.sin(t * 53 + seed) * 0.08
end

local IMPULSES = { { HOP_LAND[1], 0.005 }, { HOP_LAND[2], 0.008 }, { HOP_LAND[3], 0.011 }, { 3.6, 0.007 }, { T.open, 0.028 } }
local function swing(t)
	local z, x = math.sin(t * 0.8) * 0.004, math.sin(t * 0.63 + 1) * 0.003
	for _, im in ipairs(IMPULSES) do
		local a = t - im[1]
		if a > 0 then
			local e = im[2] * math.exp(-0.45 * a)
			z += e * math.sin(2.55 * a); x += e * 0.55 * math.sin(2.55 * a + 1.2)
		end
	end
	return x, z
end
local SHAKES = { { HOP_LAND[1], 0.003 }, { HOP_LAND[2], 0.005 }, { HOP_LAND[3], 0.007 }, { T.open, 0.012 } }
local function shakeCam(t)
	local s = rattleK(t) * 0.0018 * math.sin(t * 61)
	for _, im in ipairs(SHAKES) do
		local a = t - im[1]
		if a > 0 then s += im[2] * math.exp(-9 * a) * math.sin(a * 48) end
	end
	return s * 0.4
end

-- swatch: rise out of box → one spin → hover (box-local metres, Roblox axes)
local function swatchPose(t)
	local a = easeOutExpo(clamp((t - T.rise) / 1.0))
	local sr = clamp((t - T.spin) / 1.3)
	local s = sr < 0.5 and 8 * sr ^ 4 or 1 - (-2 * sr + 2) ^ 4 / 2
	local after = t - T.spin - 1.3
	local sway = sstep(0, 0.8, after)
	local py = 0.115 + (0.53 - 0.115) * a
	local pz = 0.075 + (0.03 - 0.075) * a
	py += math.sin((t - T.rise - 0.6) * 2.2) * 0.009 * sstep(T.rise + 0.6, T.rise + 1.0, t)
	local yaw = s * (2 * pi - 0.32) + math.sin(after * 0.9) * 0.22 * sway
	local pitch = -0.1 * a + math.sin(s * pi) * 0.06 + math.sin(after * 1.3 + 1) * 0.025 * sway
	local roll = math.sin(s * pi * 2) * 0.04 + math.sin(after * 1.1) * 0.02 * sway
	if after > 0 then pitch += math.exp(-6 * after) * math.sin(after * 14) * 0.025 end
	return Vector3.new(0, py, pz), yaw, -pitch, -roll, (0.5 + 0.32 * a) / 0.82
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
local CAM_M = {
	{ 0, { 0.34, 1.5, 2.05 }, { 0.06, 1.17, 0 } },
	{ 1.8, { 0.3, 1.46, 1.9 }, { 0.05, 1.15, 0 } },
	{ 3.85, { 0.16, 1.38, 1.55 }, { 0.03, 1.1, 0.05 } },
	{ T.open + 1.0, { 0.06, 1.5, 1.32 }, { 0, 1.12, 0.04 } },
	{ T.spin, { 0.04, 1.42, 1.36 }, { 0, 1.33, 0 } },
	{ T.move, { -0.14, 1.46, 1.42 }, { 0.12, 1.3, 0.02 } },
	{ T.move + 0.9, { -0.15, 1.45, 1.58 }, { 0.27, 1.24, 0.06 } },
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
		st.latches[i] = { obj = l, rel = rel(l), seed = i * 2.1, t0 = T.latch + (i - 1) * 0.08 }
	end
	st.swatch = scene:FindFirstChild("Swatch")
	if st.swatch then
		st.swatchRot = rel(st.swatch).Rotation
		st.swatchParts = {}
		if st.swatch:IsA("BasePart") then
			table.insert(st.swatchParts, st.swatch); st.swatchSize = st.swatch.Size
		else
			st.swatchScale = st.swatch:GetScale()
		end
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
	st.dustEvents = { { HOP_LAND[1], 6 }, { HOP_LAND[2], 9 }, { HOP_LAND[3], 12 }, { T.open, 18 } }
	cache[scene] = st
	return st
end

local function hinge(boxCF, rel, angle)
	return boxCF * CFrame.new(rel.Position) * CFrame.Angles(angle, 0, 0) * rel.Rotation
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
	st.toolbox:PivotTo(boxCF)
	if st.lid then st.lid:PivotTo(hinge(boxCF, st.lidRel, lidAngle(t))) end
	for _, l in ipairs(st.latches) do l.obj:PivotTo(hinge(boxCF, l.rel, -latchAngle(t, l.t0, l.seed))) end

	if st.lamp then
		local sx, sz = swing(t)
		st.lamp:PivotTo(st.lampRest * CFrame.Angles(-sx, 0, -sz))
	end

	-- swatch
	if st.swatch then
		local visible = t >= T.rise
		for _, p in ipairs(st.swatchParts) do p.LocalTransparencyModifier = visible and 0 or 1 end
		if visible then
			local pos, yaw, pitch, roll, k = swatchPose(t)
			if st.swatchScale then st.swatch:ScaleTo(st.swatchScale * k) else st.swatch.Size = st.swatchSize * k end
			st.swatch:PivotTo(st.baseCF * CFrame.new(pos * S) * CFrame.fromEulerAnglesYXZ(pitch, yaw, roll) * st.swatchRot)
		end
	end

	-- lights
	local p = sstep(T.open, T.open + 0.35, t)
	local focus = sstep(T.spin - 0.2, T.spin + 0.3, t) * (1 - sstep(T.move + 0.2, T.land + 0.4, t))
	local pulse = 1 + 0.08 * math.sin(t * 4.6) + 0.04 * math.sin(t * 11.3)
	local leak = t < T.open and (rattleK(t) * math.max(0, math.sin(t * 21)) * 0.5 + sstep(T.open - 0.18, T.open - 0.03, t) * 0.8) or 0
	setLight(st, "LampLight", (1 - 0.55 * p) * (1 - 0.35 * focus))
	setLight(st, "RimLight", 1 - 0.3 * p)
	setLight(st, "WallLight", 1 - 0.6 * p)
	setLight(st, "LeftCool", 1 + 0.33 * p)
	setLight(st, "BoxLight", (0.9 * p * pulse + 0.3 * leak + 1.6 * punch(t - T.open)) * (1 - 0.3 * focus))
	setLight(st, "PurpleRoom", p * (1 - 0.4 * focus))
	setLight(st, "PurpleFill", p * (1 - 0.3 * focus))
	setLight(st, "Reveal", sstep(T.rise + 0.3, T.spin, t) * (1 + 0.15 * focus))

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
	cam.FieldOfView = CFG.FOV + 2.4 * punch(t - T.open) - 1.2 * focus

	-- look
	Lighting.Ambient = CFG.Ambient:Lerp(CFG.AmbientOpen, p)
	local bloom, dof, cc = Lighting:FindFirstChild("Case_Bloom"), Lighting:FindFirstChild("Case_DOF"), Lighting:FindFirstChild("Case_Color")
	if bloom then bloom.Intensity = CFG.BloomIdle + (CFG.BloomOpen - CFG.BloomIdle) * p end
	if cc then cc.TintColor = CFG.TintIdle:Lerp(CFG.TintOpen, p) end
	if dof then
		local fp = (t < T.rise + 0.3 or not st.swatch) and st.baseCF:PointToWorldSpace(Vector3.new(0, 0.18 * S, 0)) or st.swatch:GetPivot().Position
		dof.FocusDistance = (cp - fp).Magnitude
	end

	if card then card:SetTag(1 - sstep(T.rise, T.rise + 0.3, t)) end
end

local LIGHT_KEYS = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale" }
local function setEffects(on)
	for _, n in ipairs({ "Case_Bloom", "Case_DOF", "Case_Color" }) do
		local e = Lighting:FindFirstChild(n)
		if e then e.Enabled = on end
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

	local card = CaseCard.new(player)
	local ctrl = { T = T }
	local t, prevT, shown, stopped = 0, -1, false, false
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
	function ctrl:Replay() t, prevT, shown = 0, -1, false; card:Hide() end

	card.OnEquip = data.onEquip
	card.OnCollect = function()
		if data.onCollect then data.onCollect() end
		ctrl:Stop()
	end

	conn = RunService.RenderStepped:Connect(function(dt)
		t += math.min(dt, 0.1)
		apply(st, t, prevT, cam, card)
		if not shown and t >= T.card then shown = true; card:Show(data) end
		prevT = t
	end)
	return ctrl
end

return CaseOpening
