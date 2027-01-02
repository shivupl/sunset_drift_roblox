--!strict
-- The generated meshes (Shared.CarMeshes: 10 MB of numbers in scripts) that
-- no player needs to have before the game starts. A client runs nothing of
-- ours until all of ReplicatedStorage is down, so on a phone they were most
-- of what stood behind the loading screen (the owner, 2027-01-02: "the
-- loading screen is taking a while ... not everything has to load in the
-- loading screen").
--
-- Kept in the client's copy: the modules a car's body is built from
-- (a catalog piece with a `mesh` and no meshId, BodyBuilder). The rest goes
-- to ServerStorage as the server starts, before anyone is in: the Pearl
-- shells, sent one at a time when a car in that paint comes into view
-- (client PearlShell), and the data of pieces uploaded since, which nothing
-- reads in a game. The specs go too. In Edit it all stays where it was.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarCatalog = require(Shared.CarCatalog)
local PearlShells = require(Shared.PearlShells)

local MeshPost = {}

-- A client asks once for each shell and keeps it; more than this is not ours.
local PER_MINUTE = 40

local store: Folder? = nil

-- The names of the modules under CarMeshes that bodies are built from.
function MeshPost.bodies(): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, entry in CarCatalog.cars do
		for _, list in { entry.body.pieces, entry.body.wheelPieces } do
			for _, piece in list do
				local name = if piece.mesh and not piece.meshId then string.match(piece.mesh, "^([%w_]+)/") else nil
				if name then
					out[name] = true
				end
			end
		end
	end
	return out
end

-- Before the world is built, and before anyone is in.
function MeshPost.stow()
	local meshes = Shared:FindFirstChild("CarMeshes")
	if not meshes then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "CarMeshes"
	local keep = MeshPost.bodies()
	for _, module in meshes:GetChildren() do
		if not keep[module.Name] then
			module.Parent = folder
		end
	end
	folder.Parent = ServerStorage
	store = folder
	local tests = Shared:FindFirstChild("Tests")
	if tests then
		tests.Parent = ServerStorage
	end
end

-- PearlMesh (Remotes): a car's id -> its shell (MeshData.Piece), or nil.
function MeshPost.start(remote: RemoteFunction)
	local asked: { [Player]: { at: number, n: number } } = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		asked[player] = nil
	end)
	remote.OnServerInvoke = function(player: Player, carId: any): any
		local shell = if type(carId) == "string" then PearlShells[carId] else nil
		local module = if shell and store then store:FindFirstChild(shell.mesh) else nil
		if not module or not module:IsA("ModuleScript") then
			return nil
		end
		local now = os.clock()
		local before = asked[player]
		local n = if before and now - before.at <= 60 then before.n + 1 else 1
		asked[player] = { at = if n > 1 and before then before.at else now, n = n }
		if n > PER_MINUTE then
			return nil
		end
		return ((require :: any)(module) :: any).Shell
	end
end

return MeshPost
