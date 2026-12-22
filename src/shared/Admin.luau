--!strict
-- The admin panel's rules (the owner, 2026-12-19: "can u make me an admin
-- pannel"; picked: give cash and items, only my account). Who may use it,
-- and what each action does to a profile. Server AdminService runs the
-- actions in one durable write each (Economy.transact); client AdminPanel
-- is the panel. Kept here, apart from both, so it can be tested.
local Admin = {}

-- Cash an action may add or set at once, and the balance it may reach.
Admin.MAX_CASH = 1_000_000_000

export type Config = { creator: boolean, studio: boolean, userIds: { number } }

-- What the server knows about the game the player is in.
export type Context = {
	studio: boolean,
	creatorType: string, -- "User" | "Group" (Enum.CreatorType's name)
	creatorId: number,
}

-- The parts of a profile an action touches (Economy.Profile has them).
export type Profile = {
	cash: number,
	cars: { string },
	cosmetics: { string },
	looks: { [string]: { [string]: string? } },
}

-- What exists: catalog cars, the starters (everyone's already, never
-- listed in a profile), and cosmetic ids that may be owned (not stock).
export type Known = {
	cars: { [string]: any },
	starters: { [string]: any },
	items: { [string]: any },
}

export type Action =
	{ kind: "addCash", amount: number }
	| { kind: "setCash", amount: number }
	| { kind: "car", id: string, on: boolean }
	| { kind: "item", id: string, on: boolean }
	| { kind: "allCars" }
	| { kind: "allItems" }

function Admin.allowed(userId: number, ctx: Context, cfg: Config): boolean
	if cfg.studio and ctx.studio then
		return true
	end
	if table.find(cfg.userIds, userId) then
		return true
	end
	if cfg.creator then
		if ctx.creatorType == "User" and ctx.creatorId == userId then
			return true
		end
	end
	return false
end

-- A playtest account (AdminConfig.testers): the free packs, and no more.
function Admin.tester(userId: number, cfg: { testers: { number } }): boolean
	return table.find(cfg.testers, userId) ~= nil
end

local function amountOf(a: any): number?
	if type(a) ~= "number" or a ~= a or math.abs(a) > Admin.MAX_CASH then
		return nil
	end
	return math.floor(a)
end

-- Makes the change. False when there is nothing to change or the action is
-- not valid: the caller then writes nothing.
function Admin.apply(p: Profile, action: Action, known: Known): boolean
	if type(action) ~= "table" then
		return false
	end
	local a = action :: any
	if a.kind == "addCash" or a.kind == "setCash" then
		local n = amountOf(a.amount)
		if not n then
			return false
		end
		local to = if a.kind == "addCash" then p.cash + n else n
		p.cash = math.clamp(to, 0, Admin.MAX_CASH)
		return true
	elseif a.kind == "car" then
		local id = a.id
		if type(id) ~= "string" or not known.cars[id] or known.starters[id] then
			return false
		end
		local at = table.find(p.cars, id)
		if a.on == true and not at then
			table.insert(p.cars, id)
			return true
		elseif a.on == false and at then
			table.remove(p.cars, at)
			return true
		end
		return false
	elseif a.kind == "item" then
		local id = a.id
		if type(id) ~= "string" or not known.items[id] then
			return false
		end
		local at = table.find(p.cosmetics, id)
		if a.on == true and not at then
			table.insert(p.cosmetics, id)
			return true
		elseif a.on == false and at then
			table.remove(p.cosmetics, at)
			-- Off every car that wore it: it shows as stock there.
			for _, look in p.looks do
				for slot, value in look do
					if value == id then
						look[slot] = nil
					end
				end
			end
			return true
		end
		return false
	elseif a.kind == "allCars" or a.kind == "allItems" then
		local cars = a.kind == "allCars"
		local list = if cars then p.cars else p.cosmetics
		local added = false
		local ids: { string } = {}
		local source: { [string]: any } = if cars then known.cars else known.items
		for id in source do
			if not (cars and known.starters[id]) and not table.find(list, id) then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for _, id in ids do
			table.insert(list, id)
			added = true
		end
		return added
	end
	return false
end

return Admin
