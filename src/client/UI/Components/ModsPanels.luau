--!strict
-- MODS, HIGHLIGHT (the owner, 2026-12-27, of the walkaround: "do a version
-- where each panel u hover over under bumper delete can be highlighted and not
-- labled"): the car is the menu. No tags: turn it, and the panel under the
-- pointer lights up; where one has been taken off, a ghost of it stands in its
-- place. A tap takes it off or puts it back (what cannot come off opens), and
-- its other choices lie along the foot. With a finger there is no pointer, so
-- the panels wear a thin outline until one is tapped.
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
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Make = require(UI:WaitForChild("Make"))
local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local ModsFoot = require(script.Parent:WaitForChild("ModsFoot"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPanels = {}

-- `lift`, `near`: as ModsWalk's. A lit panel: `fill` and `edge` are how clear
-- the wash and the line round it are, `idle` the line on a phone; `ghost`: how
-- clear a panel that is off (or glass) shows. `slop`: a press that moved
-- further (screen pixels) turned the car and is no tap; `flash`: how long a
-- tapped panel stays lit where nothing hovers, seconds.
local M = {
	lift = 0.05, near = 0.7,
	fill = 0.62, edge = 0, idle = 0.25, ghost = 0.5,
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
			warn(`[ModsPanels] mesh {meshId} would not come: {made}`)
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

function ModsPanels.build(area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods): ModsKit.Layer
	local root = Make.frame(area.root, "ModsPanels")
	root.Size = UDim2.fromScale(1, 1)
	local foot = ModsFoot.new(root, area, ctx, mods)
	local folder = Instance.new("Folder")
	folder.Name = "ModsPanels"
	folder.Parent = Workspace

	local carId = mods.carId
	local entry = ConfigLoader.entry(carId)
	local perM = VehicleRig.scaleOf(entry) / ConfigLoader.forCar(carId).units.metersPerStud
	local kit = CarMods.kitOf(carId) :: CarMods.Kit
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
	local mute: Panel? = nil -- just tapped: what was done to it shows, not its light
	local flash: { panel: Panel, till: number }? = nil
	local press: { input: InputObject, at: Vector2 }? = nil

	mods.room(ModsKit.offset(area, area.left, area.right), M.lift, M.near)
	mods.park(ModsFoot.start)

	----------------------------------------------------------------
	-- The shapes.
	----------------------------------------------------------------
	local frame = store[CarMods.panels(carId)[1].pieces[1]] -- the piece the body's place is read from
	for _, def in CarMods.panels(carId) do
		local panel: Panel = { def = def, hits = {} }
		table.insert(panels, panel)
		for _, name in def.pieces do
			local own = store[name]
			local piece = (own or kit.pieces[name]) :: VehicleRig.BodyPiece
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
		if panel.def.with then
			add(panel.def.with)
		end
		-- (Cut or beaten: the kit's piece in the panel's place.)
		local slot = panel.def.slots[1]
		local now = mods.choices()[slot]
		if now and not panel.def.pair and not isOff(panel.def) then
			for name, piece in kit.pieces do
				if piece.slot == slot and piece.option == now then
					add(name)
				end
			end
		end
		return out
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
			local row = if panel.def.slots[1] then CarMods.row(carId, panel.def.slots[1]) else nil
			-- (The grille has no place of its own with the bumper off.)
			if not (panel.def.id == "grille" and row and CarMods.stopped(row, choices)) then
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
						local tyre = body:FindFirstChild("Tyre_" .. hit.wheel)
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
				over = if p and (mouse - p.at).Magnitude > M.slop then nil else under(mouse)
				if over ~= mute then
					mute = nil
				end
			end
			local lit = if over ~= mute then over else nil
			local f = flash
			if f then
				if os.clock() < f.till then
					lit = f.panel
				else
					flash = nil
				end
			end
			for _, panel in panels do
				local on = panel == lit
				-- (Gold on a phone, to show on a white car; the wheels would show
				-- through the arches.)
				if on or not (hovers or panel.def.wheels) then
					for _, hit in panel.hits do
						if faces(hit) then
							local own = solids(panel, hit, body)
							for _, part in own do
								light(part, if on then M.fill else 1, if on then M.edge else M.idle, if on then Theme.color.text else Theme.color.gold)
							end
							if on and #own == 0 then
								if panel.def.solid and not isOff(panel.def) then
									-- Part of a bigger piece: drawn over it, in the car's paint.
									local paint = body:FindFirstChild("P107")
									hit.part.Color = if paint and paint:IsA("BasePart") then paint.Color else Theme.color.text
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
	local function whole()
		foot.whole(function()
			foot.place({ name = ModsKit.name(CarMods.zones(carId)[1]), slots = {}, cards = "builds", back = whole })
		end)
	end

	local function strike(panel: Panel)
		local def = panel.def
		local slot = def.slots[1]
		local row = if slot then CarMods.row(carId, slot) else nil
		local choices = mods.choices()
		local option = CarMods.struck(def, choices)
		if row and option and not CarMods.stopped(row, choices) then
			mods.set(row, option, def.shot or GarageConfig.FULL)
		else
			mods.shot(def.shot or GarageConfig.FULL)
		end
		mute = panel
		if not hovers then
			flash = { panel = panel, till = os.clock() + M.flash }
		end
		foot.place({
			name = if def.cards then ModsKit.name(CarMods.zones(carId)[#CarMods.zones(carId)]) else "",
			slots = def.slots,
			cards = def.cards,
			shot = def.shot or GarageConfig.FULL,
			back = function()
				mods.shot(GarageConfig.FULL)
				whole()
			end,
		})
	end

	local began = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		local t = input.UserInputType
		if processed or ctx.busy() or (t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch) then
			return
		end
		local at = Vector2.new(input.Position.X, input.Position.Y)
		press = if mods.free(at) then { input = input, at = at } else nil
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
			strike(panel)
		else
			whole()
		end
	end)

	whole()
	local stepping = RunService.RenderStepped:Connect(step)

	return {
		paint = foot.paint,
		destroy = function()
			alive = false
			stepping:Disconnect()
			began:Disconnect()
			ended:Disconnect()
			folder:Destroy()
			root:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsPanels
