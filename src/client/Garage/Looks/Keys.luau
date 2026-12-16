--!strict
-- Keys: a PC's keyboard for a screen drawn through the layouts (the menu,
-- the garage) (ui-polish, 2026-11-09; the owner: "mobile is a good place
-- but PC needs some work still"). Before, a PC's menu and garage took the
-- mouse only: M opened the menu and H folded the garage, and that was all
-- the keyboard did there. The line of keycaps under the panels that said so
-- (the legend) went on 2026-11-10 (the owner: "remove this"); the keys stay.
--
--   ARROWS     through the items. Where picking costs nothing (the menu's
--              cars) each one reached is picked, as a car select does; where
--              a tap fits or previews (the garage's items, a plate) the
--              arrows move a ring and ENTER taps what is ringed.
--   ENTER      the ringed item if it is not the one showing; else the
--              action (SPAWN THIS CAR, BUY); on a confirm sheet, its BUY.
--   E, Q       the next page or category, and the one before. (Not TAB:
--              Roblox's own player list takes it first.)
--   1 to 9     the sub-tabs, in order (COLOUR, FINISH, TINT; the filters).
--   BACKSPACE  a confirm sheet's CANCEL; else the screen's way out (the
--              garage's EXIT; the menu has M).
--   letters    the screen's own (the menu's C: CUSTOMIZE).
--
-- Bound through ContextActionService above the car's own keys
-- (Input/Keyboard: W A S D and the arrows drive, Q and E lean), and sunk,
-- so the arrows do not also steer a car left running under the menu, nor
-- Q and E lift it; W A S D still drive.
-- Nothing is bound on a touch screen, and a focused text box keeps its keys.
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Types = require(script.Parent:WaitForChild("Types"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Keys = {}

-- Over the car's keys (Input/Keyboard binds at High).
local PRIORITY = Enum.ContextActionPriority.High.Value + 50
-- A held arrow repeats after HOLD seconds, every EVERY seconds.
local HOLD = 0.35
local EVERY = 0.09

export type Host = {
	-- The screen is up and takes keys now (not folded away, not under
	-- another screen).
	live: () -> boolean,
	view: () -> Types.View?,
	ctx: () -> Types.Ctx?,
	sheet: () -> Parts.Sheet?,
	-- The arrows pick each item they reach (the menu's cars); false: they
	-- move a ring and ENTER taps what is ringed.
	browse: () -> boolean,
	-- BACKSPACE with no sheet up; nil: nothing.
	back: (() -> ())?,
	-- The screen's own letters.
	letters: { [Enum.KeyCode]: () -> () }?,
}

export type Bound = {
	-- The ring goes (a new tab or set was drawn).
	reset: () -> (),
	unbind: () -> (),
}

local NUMBERS: { Enum.KeyCode } = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
	Enum.KeyCode.Nine,
}

local ARROWS: { [Enum.KeyCode]: Vector2 } = {
	[Enum.KeyCode.Left] = Vector2.new(-1, 0),
	[Enum.KeyCode.Right] = Vector2.new(1, 0),
	[Enum.KeyCode.Up] = Vector2.new(0, -1),
	[Enum.KeyCode.Down] = Vector2.new(0, 1),
}

function Keys.bind(name: string, host: Host): Bound
	local ring: string? = nil
	local held: Enum.KeyCode? = nil
	local token = 0

	-- Where the ring (or with none, the item showing) is in the list.
	local function at(c: Types.Ctx, list: { Types.Entry }): number
		local r = ring
		if r then
			for i, e in list do
				if e.key == r then
					return i
				end
			end
		end
		for i, e in list do
			if c.stateOf(e).chosen then
				return i
			end
		end
		return 0
	end

	local function move(d: Vector2)
		local v, c = host.view(), host.ctx()
		if not v or not c or c.busy() then
			return
		end
		local cols, focus = v.cols, v.focus
		if not cols or not focus then
			return
		end
		local list = c.entries()
		if #list == 0 then
			return
		end
		local i = at(c, list)
		local to = 1
		if i > 0 then
			to = i + d.X + d.Y * cols()
			if to < 1 or to > #list then
				-- Off the list's end: a row down from the last full row
				-- lands on the last item; anywhere else it stays.
				to = if d.Y > 0 and i + cols() > #list and math.ceil(i / cols()) < math.ceil(#list / cols()) then #list else i
			end
		end
		local e = list[to]
		ring = e.key
		-- Picked as it is reached, the item's own green edge is the
		-- cursor: no ring over it, only brought into sight.
		local browse = host.browse()
		if browse then
			c.act.entry(e)
		end
		focus(ring, browse)
	end

	local function enter()
		local sh = host.sheet()
		if sh then
			sh.press("buy")
			return
		end
		local c = host.ctx()
		if not c or c.busy() then
			return
		end
		local r = ring
		if r and not host.browse() then
			for _, e in c.entries() do
				if e.key == r then
					local st = c.stateOf(e)
					if not st.chosen and not st.disabled then
						c.act.entry(e)
						return
					end
				end
			end
		end
		c.act.action()
	end

	local function tab(by: number)
		local c = host.ctx()
		if not c or c.busy() or host.sheet() then
			return
		end
		local now = c.tab()
		-- The view's own order where it has one (Types.View.tabOrder).
		local v = host.view()
		local order: { string } = {}
		if v and v.tabOrder then
			order = v.tabOrder()
		else
			for _, t in c.tabs do
				table.insert(order, t.id)
			end
		end
		local i = table.find(order, now)
		if i then
			c.act.tab(order[(i - 1 + by) % #order + 1])
		end
	end

	local function number(n: number)
		local c = host.ctx()
		if not c or c.busy() or host.sheet() then
			return
		end
		local views = c.views()
		local v = views[n]
		if v then
			c.act.view(v.id)
		end
	end

	local function back()
		local sh = host.sheet()
		if sh then
			sh.press("cancel")
			return
		end
		local fn = host.back
		if fn then
			fn()
		end
	end

	local function press(key: Enum.KeyCode)
		local d = ARROWS[key]
		if d then
			if not host.sheet() then
				move(d)
			end
		elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
			enter()
		elseif key == Enum.KeyCode.E then
			tab(1)
		elseif key == Enum.KeyCode.Q then
			tab(-1)
		elseif key == Enum.KeyCode.Backspace then
			back()
		else
			local n = table.find(NUMBERS, key)
			if n then
				number(n)
				return
			end
			local letters = host.letters
			local fn = if letters then letters[key] else nil
			if fn and not host.sheet() then
				fn()
			end
		end
	end

	local keys: { Enum.KeyCode } = { Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter, Enum.KeyCode.E, Enum.KeyCode.Q, Enum.KeyCode.Backspace }
	for k in ARROWS do
		table.insert(keys, k)
	end
	for _, k in NUMBERS do
		table.insert(keys, k)
	end
	if host.letters then
		for k in host.letters do
			table.insert(keys, k)
		end
	end

	local action = "HJ_Keys_" .. name
	local bound = false
	if not Kit.isTouch() then
		bound = true
		ContextActionService:BindActionAtPriority(action, function(_: string, state: Enum.UserInputState, io: InputObject): Enum.ContextActionResult
			if not host.live() or UserInputService:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end
			local key = io.KeyCode
			if state == Enum.UserInputState.Begin then
				press(key)
				if ARROWS[key] then
					-- Held, the arrow repeats.
					held = key
					token += 1
					local mine = token
					task.delay(HOLD, function()
						while held == key and token == mine and host.live() do
							press(key)
							task.wait(EVERY)
						end
					end)
				end
			elseif held == key then
				held = nil
			end
			return Enum.ContextActionResult.Sink
		end, false, PRIORITY, table.unpack(keys))
	end

	return {
		reset = function()
			ring = nil
			held = nil
			local v = host.view()
			local focus = if v then v.focus else nil
			if focus then
				focus(nil)
			end
		end,
		unbind = function()
			held = nil
			token += 1
			if bound then
				bound = false
				ContextActionService:UnbindAction(action)
			end
		end,
	}
end

return Keys
