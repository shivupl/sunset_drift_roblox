--!strict
-- Admin: the owner's admin panel (2026-12-19: "can u make me an admin
-- pannel"; picked: give cash and items, only my account). Who may use it,
-- and what each action does to a profile.
local Admin = require(script.Parent.Parent.Admin)
local AdminConfig = require(script.Parent.Parent.AdminConfig)
local Tests = require(script.Parent)
type T = Tests.T

local function profile(): Admin.Profile
	return { cash = 500, cars = {}, cosmetics = {}, looks = {} }
end

local known: Admin.Known = {
	cars = { kamri07 = true, tahu = true, lekzas = true },
	starters = { kamri07 = true },
	items = { paint_oud = true, finish_matte = true, rims_chrome = true },
}

return function(t: T)
	-- Who: the game's creator (a user), anyone listed,
	-- and anyone in Studio. Nobody else.
	local cfg = AdminConfig
	t.ok(Admin.allowed(42, { studio = false, creatorType = "User", creatorId = 42 }, cfg), "the game's creator")
	t.ok(not Admin.allowed(7, { studio = false, creatorType = "User", creatorId = 42 }, cfg), "another player")
	t.ok(Admin.allowed(7, { studio = true, creatorType = "User", creatorId = 42 }, cfg), "anyone in Studio")
	t.ok(not Admin.allowed(99, { studio = false, creatorType = "Group", creatorId = 99 }, cfg), "a group's id is not a player's")
	local listed = { userIds = { 7 }, creator = true, studio = true }
	t.ok(Admin.allowed(7, { studio = false, creatorType = "User", creatorId = 42 }, listed), "a listed id")
	local closed = { userIds = {}, creator = false, studio = false }
	t.ok(not Admin.allowed(42, { studio = true, creatorType = "User", creatorId = 42 }, closed), "all switched off: nobody")
	-- A playtest account gets the free packs and is no admin.
	t.ok(Admin.tester(7, { testers = { 7 } }), "a listed tester")
	t.ok(not Admin.tester(8, { testers = { 7 } }), "another player is no tester")
	for _, id in cfg.testers do
		t.ok(not Admin.allowed(id, { studio = false, creatorType = "User", creatorId = 42 }, cfg), "a tester is not an admin")
	end
	t.eq(#cfg.userIds, 0, "no one listed by default: the owner only")

	-- Cash.
	local p = profile()
	t.ok(Admin.apply(p, { kind = "addCash", amount = 10_000 }, known), "add cash")
	t.eq(p.cash, 10_500, "added")
	t.ok(Admin.apply(p, { kind = "setCash", amount = 0 }, known), "set cash")
	t.eq(p.cash, 0, "set")
	t.ok(Admin.apply(p, { kind = "addCash", amount = -300 }, known), "take cash")
	t.eq(p.cash, 0, "never below 0")
	t.ok(not Admin.apply(p, { kind = "addCash", amount = 0 / 0 }, known), "nan refused")
	t.ok(not Admin.apply(p, { kind = "setCash", amount = 1e12 }, known), "past the cap refused")
	t.ok(not Admin.apply(p, { kind = "addCash", amount = "5" :: any }, known), "a string refused")
	t.ok(Admin.apply(p, { kind = "addCash", amount = 2.7 }, known), "a fraction")
	t.eq(p.cash, 2, "rounded down")

	-- Cars.
	p = profile()
	t.ok(Admin.apply(p, { kind = "car", id = "tahu", on = true }, known), "give a car")
	t.ok(table.find(p.cars, "tahu") ~= nil, "owned")
	t.ok(not Admin.apply(p, { kind = "car", id = "tahu", on = true }, known), "already owned: nothing to write")
	t.eq(#p.cars, 1, "listed once")
	t.ok(not Admin.apply(p, { kind = "car", id = "nope", on = true }, known), "an unknown car refused")
	t.ok(not Admin.apply(p, { kind = "car", id = "kamri07", on = true }, known), "a starter is everyone's already")
	t.ok(Admin.apply(p, { kind = "car", id = "tahu", on = false }, known), "take a car")
	t.eq(#p.cars, 0, "gone")
	t.ok(Admin.apply(p, { kind = "allCars" }, known), "every car")
	t.eq(#p.cars, 2, "every car but the starters")
	t.ok(not Admin.apply(p, { kind = "allCars" }, known), "all owned: nothing to write")

	-- Items.
	p = profile()
	p.looks.kamri07 = { paint = "paint_oud", finish = "finish_matte" }
	t.ok(Admin.apply(p, { kind = "item", id = "paint_oud", on = true }, known), "give an item")
	t.ok(table.find(p.cosmetics, "paint_oud") ~= nil, "owned")
	t.ok(not Admin.apply(p, { kind = "item", id = "paint_oud", on = true }, known), "already owned")
	t.ok(not Admin.apply(p, { kind = "item", id = "nope", on = true }, known), "an unknown item refused")
	t.ok(Admin.apply(p, { kind = "item", id = "paint_oud", on = false }, known), "take an item")
	t.eq(#p.cosmetics, 0, "gone")
	t.eq(p.looks.kamri07.paint, nil, "and off the car that wore it")
	t.eq(p.looks.kamri07.finish, "finish_matte", "the rest of the look stays")
	t.ok(Admin.apply(p, { kind = "allItems" }, known), "every item")
	t.eq(#p.cosmetics, 3, "all three")

	-- Anything else.
	t.ok(not Admin.apply(p, { kind = "explode" } :: any, known), "an unknown action refused")
	t.ok(not Admin.apply(p, nil :: any, known), "no action refused")
end
