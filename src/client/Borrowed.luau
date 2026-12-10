--!strict
-- What the server says about cars driven without owning them (server
-- Rentals): the rentals (attribute Rentals, "id:until" in os.time seconds)
-- and this session's test drive (TestDrive, TestDriveEnds). Times are read
-- against the server's clock (Workspace:GetServerTimeNow), so a client whose
-- own clock is off still counts down right.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shop = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shop"))

local Borrowed = {}

local player = Players.LocalPlayer

function Borrowed.now(): number
	return Workspace:GetServerTimeNow()
end

-- Seconds left on a rental of `carId`; nil when it is not rented now.
function Borrowed.rentLeft(carId: string): number?
	local all = Shop.rentals(tostring(player:GetAttribute("Rentals") or ""))
	local t = all[carId]
	if not t then
		return nil
	end
	local left = t - Borrowed.now()
	return if left > 0 then left else nil
end

-- The car on a test drive now and the seconds it has left; nil for none.
function Borrowed.trial(): (string?, number)
	local id = player:GetAttribute("TestDrive")
	local ends = player:GetAttribute("TestDriveEnds")
	if type(id) ~= "string" or id == "" or type(ends) ~= "number" then
		return nil, 0
	end
	local left = ends - Borrowed.now()
	if left <= 0 then
		return nil, 0
	end
	return id, left
end

-- Whether the player may drive `carId` without owning it now.
function Borrowed.drivable(carId: string): boolean
	if Borrowed.rentLeft(carId) then
		return true
	end
	local id = Borrowed.trial()
	return id == carId
end

-- "24:10", "1:05", "0:09".
function Borrowed.clock(seconds: number): string
	local s = math.max(math.ceil(seconds), 0)
	local h = s // 3600
	local m = (s % 3600) // 60
	local r = s % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, r)
	end
	return string.format("%d:%02d", m, r)
end

return Borrowed
