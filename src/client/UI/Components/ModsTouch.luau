--!strict
-- The car's own panels as buttons, for the MODS looks (ModsBoard, ModsDock,
-- and PANEL through ModsMenu.touch).
-- The owner, 2026-12-27: "do a version where each panel u
-- hover over under bumper delete can be highlighted and not labled". The panel
-- under the pointer lights up, one the menu points at does too (`show`), and
-- where one has been taken off a ghost of it stands in its place. A tap goes
-- to the look (`Use.tap`). Any click, on the menu or the car, puts the light
-- and the ghost out until the pointer goes to something else, so what the click
-- did is seen plainly (the owner, the same day: "only highlight while i hover
-- but when i clikc like remove the highlight effecr cuz somtimes its confusing
-- and hard to see if the thing is actually there or now"). With a finger there is no pointer: the tapped panel
-- lights for a moment.
--
-- The pointing: the car's pieces answer no rays, and their shapes are boxes (a
-- bumper's takes in half the nose), so each panel has an unseen copy of its
-- own mesh, cut to its real shape, that rides on the car (`Hit`). They answer
-- only the ray this file casts: the garage's camera looks for walls with one.
local AssetService = game:GetService("AssetService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsTouch = {}

-- A lit panel: `fill` and `edge` are how clear
-- the wash and the line round it are; `ghost`: how
-- clear a panel that is off (or glass) shows. `slop`: a press that moved
-- further (screen pixels) turned the car and is no tap; `flash`: how long a
-- tapped panel stays lit where nothing hovers, seconds.
local M = {
	fill = 0.62, edge = 0, ghost = 0.5,
	slop = 10, flash = 0.3, reach = 200,
}

type Hit = {
	part: BasePart,
	piece: string?, -- (nil: a wheel)
	wheel: string?,
	rel: CFrame, -- in the body's space; a wheel's, in its tyre's
	flank: Vector3, -- which way it looks from the car's middle, flat; zero: up
}
type Panel = { def: CarMods.Panel, hits: { Hit } }

export type Use = {
	-- A panel tapped, or the car's room beside them all (nil).
	tap: (def: CarMods.Panel?, at: Vector2) -> (),
}
export type Touch = {
	show: (ids: { string }?) -> (), -- light these, as if pointed at
	destroy: () -> (),
}

-- The shapes by mesh, kept: about two seconds each to cut the first time.
local shapes: { [number]: MeshPart } = {}
local function shape(meshId: number): MeshPart?
	if not shapes[meshId] then
		local ok, made = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromAssetId(meshId), {
				CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition,
				RenderFidelity = Enum.RenderFidelity.Automatic,
			})
		end)
		if not ok then
			warn(`[ModsTouch] mesh {meshId} would not come: {made}`)
			return nil
		end
		shapes[meshId] = made
	end
	return shapes[meshId]:Clone()
end

local function quiet(part: BasePart, name: string, parent: Instance)
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Transparency = 1
	part.Color = Theme.color.text
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = parent
end

function ModsTouch.new(ctx: Types.Ctx, mods: Types.Mods, use: Use): Touch
	local folder = Instance.new("Folder")
	folder.Name = "ModsTouch"
	folder.Parent = Workspace

	local carId = mods.carId
	local entry = ConfigLoader.entry(carId)
	local perM = VehicleRig.scaleOf(entry) / ConfigLoader.forCar(carId).units.metersPerStud
	local kit = CarMods.kitOf(carId) :: CarMods.Kit
	-- A wheel's place is its tyre's: the biggest of its pieces.
	local tyreName, biggest = "", 0
	for _, piece in entry.body.wheelPieces do
		if piece.sizeM[2] > biggest then
			tyreName, biggest = piece.name, piece.sizeM[2]
		end
	end
	local store: { [string]: VehicleRig.BodyPiece } = {}
	for _, piece in entry.body.pieces do
		store[piece.name] = piece
	end
	local function placed(piece: VehicleRig.BodyPiece): CFrame
		return VehicleRig.pieceCFrame(piece, 1, false, perM)
	end

	local panels: { Panel } = {}
	local alive = true
	local hovers = Hover.live()
	local over: Panel? = nil
	local mute: Panel? = nil -- just tapped: not lit until the pointer has left it
	-- Where the pointer was at the last click, or as this opened (a tap on the
	-- car can open a page): nothing on the car lights until it moves from there,
	-- though the camera turns another panel under it.
	local rest: Vector2? = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	local flash: { panel: Panel, till: number }? = nil
	local press: { input: InputObject, at: Vector2, moved: boolean }? = nil
	local shown: { string } = {}

	----------------------------------------------------------------
	-- The shapes.
	----------------------------------------------------------------
	-- The piece the body's place is read from (a caliper goes with its wheel).
	local frame = entry.body.pieces[1]
	for _, piece in entry.body.pieces do
		if not table.find(kit.caliperPieces, piece.name) then
			frame = piece
			break
		end
	end
	for _, def in CarMods.panels(carId) do
		local panel: Panel = { def = def, hits = {} }
		-- (Only a pointer finds these, on a list.)
		if def.listed and not hovers then
			continue
		end
		table.insert(panels, panel)
		for _, name in def.pieces do
			local own = store[name]
			local piece = (own or kit.pieces[name]) :: any
			local id = if own then own.meshId else CarMods.meshId(carId, name)
			if id then
				task.spawn(function()
					local part = shape(id)
					if not part then
						return
					elseif not alive then
						part:Destroy()
						return
					end
					local rel = placed(piece)
					part.Size = Vector3.new(piece.sizeM[1], piece.sizeM[2], piece.sizeM[3]) * perM
					quiet(part, name, folder)
					-- (In shares of a car 1.8 m by 4.7; the roof looks up.)
					local at = Vector3.new(rel.X / perM / 0.9, 0, rel.Z / perM / 2.35)
					local hit: Hit = { part = part, piece = name, wheel = nil, rel = rel, flank = if at.Magnitude > 0.35 then at.Unit else Vector3.zero }
					table.insert(panel.hits, hit)
				end)
			end
		end
		if def.wheels then
			for _, w in VehicleRig.WHEELS do
				local part = Instance.new("Part")
				part.Shape = Enum.PartType.Cylinder
				quiet(part, "Wheel_" .. w.name, folder)
				local hit: Hit = { part = part, piece = nil, wheel = w.name, rel = CFrame.identity, flank = Vector3.new(if w.left then -1 else 1, 0, 0) }
				table.insert(panel.hits, hit)
			end
		end
	end

	local function isOff(def: CarMods.Panel): boolean
		-- (Off: a tap would put it back. The dust is on the doors, not off them.)
		return def.tap ~= nil and def.tap ~= "on" and CarMods.struck(def, mods.choices()) ~= def.tap
			and not (def.pair and CarMods.struck(def, mods.choices()) == def.pair.both)
	end

	-- What a panel is drawn with now: the car's own solid parts for the
	-- Highlights, or else its shape as a ghost.
	local function solids(panel: Panel, hit: Hit, body: Instance): { BasePart }
		local out: { BasePart } = {}
		local function add(name: string)
			local part = body:FindFirstChild(name)
			if part and part:IsA("BasePart") and part.Transparency < 0.3 then
				table.insert(out, part)
			end
		end
		if hit.wheel then
			for _, piece in entry.body.wheelPieces do
				add(`{piece.name}_{hit.wheel}`)
			end
			return out
		end
		if hit.piece then
			add(hit.piece)
		end
		-- (Cut or beaten: the kit's piece in the panel's place.)
		local slot = panel.def.slot
		local now = if slot then mods.choices()[slot] else nil
		if now and not panel.def.listed and not panel.def.pair and not isOff(panel.def) then
			for name, piece in kit.pieces do
				if piece.slot == slot and piece.option == now then
					add(name)
				end
			end
		end
		return out
	end

	local function paintOf(body: Instance): Color3
		for _, part in body:GetChildren() do
			if part:IsA("BasePart") and part:GetAttribute("Painted") and part.Transparency < 0.3 then
				return part.Color
			end
		end
		return Theme.color.text
	end

	local lights: { Highlight } = {}
	local used = 0
	local function light(part: BasePart, fill: number, edge: number, line: Color3)
		used += 1
		local h: Highlight = lights[used] or Instance.new("Highlight")
		if not lights[used] then
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.FillColor = Theme.raised.primary.top
			h.Parent = folder
			lights[used] = h
		end
		h.Adornee = part
		h.FillTransparency, h.OutlineTransparency = fill, edge
		h.OutlineColor = line
		h.Enabled = true
	end

	----------------------------------------------------------------
	-- Every frame: the shapes after the car, what the pointer is on, the light.
	----------------------------------------------------------------
	local eye = Vector3.zero -- the camera, in the body's space
	local function faces(hit: Hit): boolean
		local flat = Vector3.new(eye.X, 0, eye.Z)
		return hit.flank == Vector3.zero or flat.Magnitude < 0.1 or hit.flank:Dot(flat.Unit) > -0.1
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local function under(pos: Vector2): Panel?
		local cam = Workspace.CurrentCamera
		if not cam or not mods.free(pos) then
			return nil
		end
		local choices = mods.choices()
		local of: { [Instance]: Panel } = {}
		local parts: { Instance } = {}
		for _, panel in panels do
			-- (The grille has no place of its own with the bumper off.)
			if not panel.def.listed and not (panel.def.id == "grille" and CarMods.stopped(carId, "grille", choices)) then
				for _, hit in panel.hits do
					if faces(hit) then
						hit.part.CanQuery = true
						of[hit.part] = panel
						table.insert(parts, hit.part)
					end
				end
			end
		end
		params.FilterDescendantsInstances = parts
		local ray = cam:ScreenPointToRay(pos.X, pos.Y)
		local found = Workspace:Raycast(ray.Origin, ray.Direction * M.reach, params)
		for _, part in parts do
			(part :: BasePart).CanQuery = false
		end
		return if found then of[found.Instance] else nil
	end

	local function step()
		local model = mods.car()
		local body = if model then model:FindFirstChild("Body") else nil
		local anchor = if body then body:FindFirstChild(frame.name) else nil
		local cam = Workspace.CurrentCamera
		used = 0
		if body and anchor and anchor:IsA("BasePart") and cam then
			local at = anchor.CFrame * placed(frame):Inverse()
			eye = at:PointToObjectSpace(cam.CFrame.Position)
			for _, panel in panels do
				for _, hit in panel.hits do
					hit.part.Transparency = 1
					if hit.wheel then
						local tyre = body:FindFirstChild(`{tyreName}_{hit.wheel}`)
						if tyre and tyre:IsA("BasePart") then
							hit.part.Size = tyre.Size
							hit.part.CFrame = tyre.CFrame
						end
					else
						hit.part.CFrame = at * hit.rel
					end
				end
			end
			if hovers then
				local mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
				local p = press
				-- (Nothing lights while the car is being turned.)
				if p and not p.moved and (mouse - p.at).Magnitude > M.slop then
					p.moved = true
				end
				over = if p and p.moved then nil else under(mouse)
				local still = rest
				if still and (mouse - still).Magnitude > M.slop then
					rest = nil
				end
				if not rest and over ~= mute then
					mute = nil
				end
			end
			local lit = if not rest and over ~= mute then over else nil
			local f = flash
			if f then
				if os.clock() < f.till then
					lit = f.panel
				else
					flash = nil
				end
			end
			for _, panel in panels do
				local on = panel == lit or table.find(shown, panel.def.id) ~= nil
				if on then
					for _, hit in panel.hits do
						if faces(hit) then
							local own = solids(panel, hit, body)
							for _, part in own do
								light(part, M.fill, M.edge, Theme.color.text)
							end
							if #own == 0 then
								if not isOff(panel.def) then
									-- Part of a bigger piece: drawn over it, in the car's paint. (A
									-- part not on yet: in its place, in its own colour.)
									local own = if panel.def.listed and hit.piece then kit.pieces[hit.piece] else nil
									hit.part.Color = (if own then own.color else nil) or paintOf(body)
									hit.part.Transparency = 0
									light(hit.part, M.fill, M.edge, Theme.color.text)
								else
									hit.part.Color = Theme.color.text
									hit.part.Transparency = M.ghost
								end
							end
						end
					end
				end
			end
		end
		for i = used + 1, #lights do
			lights[i].Enabled = false
			lights[i].Adornee = nil
		end
	end

	----------------------------------------------------------------
	-- The taps.
	----------------------------------------------------------------
	local began = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		local t = input.UserInputType
		-- (The menu's own clicks too: they come here as processed.)
		if t == Enum.UserInputType.MouseButton1 then
			shown = {}
			rest = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		end
		if processed or ctx.busy() or (t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch) then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		press = if mods.free(at) then { input = input, at = at, moved = false } else nil
	end)
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		local p = press
		if not p or (input ~= p.input and input.UserInputType ~= p.input.UserInputType) then
			return
		end
		press = nil
		local at = Vector2.new(input.Position.X, input.Position.Y)
		if ctx.busy() or (at - p.at).Magnitude > M.slop then
			return
		end
		local panel = under(at)
		if panel then
			mute = panel
			if not hovers then
				flash = { panel = panel, till = os.clock() + M.flash }
			end
		end
		use.tap(if panel then panel.def else nil, at)
	end)
	local stepping = RunService.RenderStepped:Connect(step)

	return {
		show = function(ids: { string }?)
			shown = ids or {}
		end,
		destroy = function()
			alive = false
			stepping:Disconnect()
			began:Disconnect()
			ended:Disconnect()
			folder:Destroy()
		end,
	}
end

return ModsTouch
