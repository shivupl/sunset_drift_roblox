--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type RemoteTable = {
	DriveStart: RemoteEvent, -- server -> client (carModel or nil if not replicated yet, carName)
	DriveStop: RemoteEvent, -- server -> client
	ExitCar: RemoteEvent, -- client -> server
	SpawnCar: RemoteEvent, -- client -> server (catalog car id): spawn it and seat me in it
	ReloadConfig: RemoteEvent, -- client -> server
	SubmitSlide: RemoteEvent, -- client -> server (points claimed for a finished slide)
	SlideResult: RemoteEvent, -- server -> client (points banked, cash earned; 0,0 = dropped)
	CarLamps: RemoteEvent, -- client -> server (head, brake, reverse: booleans for the car I drive)
	Horn: RemoteEvent, -- client -> server (true while held)
	ExhaustPops: RemoteEvent, -- client -> server (kind, style, seed, scale: a burst, single pop or cut from the car I drive); server -> every other client (that car's Model, kind, style, seed, scale) (CarControls, ExhaustPops)
	TireSmoke: RemoteEvent, -- client -> server (TireHeat.pack of the car I drive's four smoke levels, on change): stamped on the car as its TireSmoke attribute (CarControls)
	PlateQuery: RemoteFunction, -- client -> server (typed plate text, style "SA" | "DU", default "SA") -> { status, key, price, available, reason } (PlateService)
	PlateAction: RemoteFunction, -- client -> server ("buy" | "equip" | "unequip", plate text, style) | ("roll", nil, style): the first plate's free roll -> { status, reason, key } (PlateService)
	SetSky: RemoteEvent, -- client -> server (SkyConfig id): the time of day I picked, saved in my profile (SkyService)
	CosmeticsAction: RemoteFunction, -- client -> server ("buy", id) | ("equip", carId, slot, id) | ("plate", carId, plateKey?) -> { status } (CosmeticsService)
	GarageAction: RemoteFunction, -- client -> server ("driveIn" | "driveOut" | "release") -> { status } (GarageService)
	ShopAction: RemoteFunction, -- client -> server ("buyCar", carId) | ("buySet", setId) | ("wish", itemId, on) | ("starter", carId) | Studio only: ("testBuy", itemId | setId) | Studio and testers: ("testPass", passKey) -> { status } (ShopService)
	StoreSeen: RemoteEvent, -- client -> server ("open" | "view"): the store's funnel for analytics, nothing else (ShopService)
	CaseAction: RemoteFunction, -- client -> server ("open") | ("craft", itemId) -> { status, item, tier, duplicate, scrap, cash, streak } (CaseService)
	PearlMesh: RemoteFunction, -- client -> server (catalog car id) -> the car's Pearl shell, MeshData.Piece (MeshPost)
	Loaded: RemoteEvent, -- client -> server: my loading screen has lifted (World.letGo)
	CaseAnnounce: RemoteEvent, -- server -> every client (displayName, plateKey?, itemId, tier): a drop worth telling the server (CaseService)
	AdminAction: RemoteFunction, -- client -> server (Shared.Admin action table, target UserId?) -> { status }; admins only (AdminService)
}

local Remotes = {}

function Remotes.create(): RemoteTable
	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing then
		existing:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	local function ev(name: string): RemoteEvent
		local e = Instance.new("RemoteEvent")
		e.Name = name
		e.Parent = folder
		return e
	end
	local function fn(name: string): RemoteFunction
		local f = Instance.new("RemoteFunction")
		f.Name = name
		f.Parent = folder
		return f
	end
	local t: RemoteTable = {
		DriveStart = ev("DriveStart"),
		DriveStop = ev("DriveStop"),
		ExitCar = ev("ExitCar"),
		SpawnCar = ev("SpawnCar"),
		ReloadConfig = ev("ReloadConfig"),
		SubmitSlide = ev("SubmitSlide"),
		SlideResult = ev("SlideResult"),
		CarLamps = ev("CarLamps"),
		Horn = ev("Horn"),
		ExhaustPops = ev("ExhaustPops"),
		TireSmoke = ev("TireSmoke"),
		PlateQuery = fn("PlateQuery"),
		PlateAction = fn("PlateAction"),
		SetSky = ev("SetSky"),
		CosmeticsAction = fn("CosmeticsAction"),
		GarageAction = fn("GarageAction"),
		ShopAction = fn("ShopAction"),
		StoreSeen = ev("StoreSeen"),
		CaseAction = fn("CaseAction"),
		PearlMesh = fn("PearlMesh"),
		Loaded = ev("Loaded"),
		CaseAnnounce = ev("CaseAnnounce"),
		AdminAction = fn("AdminAction"),
	}
	folder.Parent = ReplicatedStorage
	return t
end

return Remotes
