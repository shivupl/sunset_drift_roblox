--!strict
-- The menu's PLATES (docs/superpowers/specs/2026-09-26-number-plates-design.md
-- §5), in the frame every screen shares (ui-flow, 2026-10-12; it was the
-- old spawn menu's panel on the UITheme tokens, and the owner: "tapping
-- plates/settings jumps to the old menu whose style is different").
--   * The sub-tabs pick the plate style being searched: KSA, DUBAI, ABU
--     DHABI, KUWAIT.
--   * The search box: letters and digits in either script. PlateText
--     answers at once; the server (PlateQuery) is asked for the price and
--     whether the plate is free once typing pauses. The plate typed (or the
--     style's sample) is the subject, big in the middle, in the rear plate
--     format of the car you are in.
--   * Under it your plates as blocks: the one on your car edged green with
--     ON CAR; tap another to fit it.
--   * BUY with the price opens the confirm sheet; only its BUY charges
--     (UI_SYSTEM.md: nothing is ever charged from a single tap).
-- What you own comes from Player attributes the server sets (Plates,
-- PlateEquipped, PlateDefault); nothing here is trusted by the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlateText = require(Shared:WaitForChild("PlateText"))
local PlateConfig = require(Shared:WaitForChild("PlateConfig"))
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local CarPlateMounts = require(Shared:WaitForChild("CarPlateMounts"))

local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent.Parent
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local Hover = require(Client:WaitForChild("Hover"))
-- The overhaul (2026-11-11): the search, its price chips and the plate on
-- the feature panel are drawn from the theme (client UI).
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local StorePlates = require(UI:WaitForChild("Screens"):WaitForChild("StorePlates"))

local Plates = {}

-- The store's look, on the LocalPlayer (Menu/Today walks it): unset or
-- "stage" is the owner's pick of 2026-11-19 for this page (concept store4/
-- plates_1_poster, "this one ... do this one"; UI/Screens/StorePlates): the
-- page draws itself, a banner with the plate on the car, the regions and the
-- search on one line, a row of plate cards and a poster with the action.
-- Any other value keeps the page as it was (the store screen's own panel:
-- the plate on a stage, the regions as sub-tabs, a grid, a foot).
local LOOK_ATTRIBUTE = "StoreToday"

-- The shelf: plates offered for sale under your own (the shop's one look
-- since the owner kept SHELF over COUNTER, 2026-11-09),
-- this many from each price tier of the style picked (a tier is a count of
-- digits: PlateConfig.prices). The second of a tier is a repeat (77, 777)
-- where the tier has one, so the shelf shows that those cost double
-- (PlateConfig.repeatMultiplier). They are ideas, not stock: a tap puts
-- one in the search box and the server says whether it is still free.
local IDEAS_PER_TIER = 2
-- Tries at an idea nobody on this client owns or was shown already.
local IDEA_TRIES = 6

-- Seconds typing must pause before the server is asked.
local QUERY_DELAY = 0.35

local MESSAGES: { [string]: string } = {
	done = "Done",
	taken = "Someone else owns this plate",
	cash = "Not enough cash. Nothing was charged",
	unavailable = "The plate shop is unavailable right now. Nothing was charged",
	pending = "Your purchase is finishing. It will show in a moment",
	owned = "You already own this plate",
	notowned = "You don't own this plate",
	busy = "One moment, then try again",
}

-- What each style's search box expects, as a hint, and the plate shown
-- until a valid one is typed, so picking a style shows its design at once
-- (owner, 2026-09-27).
-- (Each had a sentence under the empty box too, "3 letters and a number,
-- Arabic or English"; it went with the other small lines: the owner,
-- 2026-11-09, Page.STAT_ROW. The box's placeholder shows the form, and a
-- plate typed wrong still gets its reason under the box.)
local HINTS: { [string]: { placeholder: string, sample: string } } = {
	SA = { placeholder = "ABJ 7   ·   حبأ ٧", sample = "SA:ABJ-1234" },
	DU = { placeholder = "A 12345", sample = "DU:A-12345" },
	AD = { placeholder = "20 10234", sample = "AD:20-10234" },
	KW = { placeholder = "10 23456", sample = "KW:10-23456" },
}

type Status = "hint" | "checking" | "free" | "taken" | "owned" | "error"

function Plates.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local queryRemote = remotes:WaitForChild("PlateQuery") :: RemoteFunction
	local actionRemote = remotes:WaitForChild("PlateAction") :: RemoteFunction
	local style = "SA"
	local query = ""
	local asked = 0
	-- The plate typed, once it is one: its key, price and whether the
	-- server said it is free.
	local typed: { key: string?, price: number?, free: boolean } = { key = nil, price = nil, free = false }
	local status: Status = "hint"
	local message = ""
	local statusLabel: TextLabel? = nil
	-- The search box, to put a shelf plate in it.
	local queryBox: TextBox? = nil
	-- The shelf: its ideas by style (drawn again each time the page comes
	-- up), and the tier a PC's chip narrows them to (a count of digits).
	local rng = Random.new()
	local ideas: { [string]: { string } } = {}
	local tier: number? = nil

	local function money(n: number): string
		return Parts.money(n)
	end

	local function staged(): boolean
		local look = player:GetAttribute(LOOK_ATTRIBUTE)
		return look == nil or look == "" or look == "stage"
	end
	-- The page drawn now ("stage"), painted again on every refresh.
	local built: StorePlates.Built? = nil
	local introNext = false

	-- A plate as a player reads it, with its country: "KSA ABJ 7".
	local function shown(key: string): string
		local t = PlateText.typed(key)
		if not t then
			return key
		end
		local code = PlateText.styleOf(key)
		for _, st in PlateText.STYLES do
			if st.code == code then
				return `{st.name} {t}`
			end
		end
		return t
	end

	local function styleName(code: string?): string
		for _, st in PlateText.STYLES do
			if st.code == code then
				return st.name
			end
		end
		return ""
	end

	local function format(): PlateStyles.Format
		local id = shell.hooks.current()
		local mounts = if id then CarPlateMounts.cars[id] else nil
		local rear = if mounts then mounts.rear else nil
		return if rear then rear.format else "short"
	end

	local function ownedKeys(): { string }
		local raw = player:GetAttribute("Plates")
		local out: { string } = {}
		if type(raw) == "string" then
			for k in string.gmatch(raw, "[^,]+") do
				table.insert(out, k)
			end
		end
		return out
	end

	local function owns(key: string): boolean
		return table.find(ownedKeys(), key) ~= nil
	end

	local function equipped(): string?
		local e = player:GetAttribute("PlateEquipped")
		return if type(e) == "string" and e ~= "" then e else nil
	end

	local function default(): string?
		local d = player:GetAttribute("PlateDefault")
		return if type(d) == "string" then d else nil
	end

	-- The key on the car now: the one fitted, or the session's default.
	local function onCar(): string?
		return equipped() or default()
	end

	local function paintStatus()
		local l = statusLabel
		if not l then
			return
		end
		-- Nothing typed: no line (the list takes its room).
		l.Visible = message ~= ""
		l.Text = message
		l.TextColor3 = if status == "free"
			then Theme.color.gold
			elseif status == "taken" or status == "error" then Theme.color.error
			elseif status == "owned" then Theme.color.owned
			else Theme.color.textDim
	end

	local function setStatus(s: Status, text: string)
		status, message = s, text
		paintStatus()
		shell.refresh()
	end

	local function act(what: string, key: string): string
		-- The server normalises what it is sent as typed text, and a key
		-- ("SA:ABJ-7") is not typed text, so send the plate as a player
		-- would type it, with its style.
		local t = if key == "" then "" else (PlateText.typed(key) or "")
		local keyStyle = if key == "" then nil else PlateText.styleOf(key)
		local ok, reply = pcall(function()
			return actionRemote:InvokeServer(what, t, keyStyle)
		end)
		return if ok and type(reply) == "table" then (reply.status or "unavailable") else "unavailable"
	end

	local function search()
		asked += 1
		local mine = asked
		typed = { key = nil, price = nil, free = false }
		if query == "" then
			setStatus("hint", "")
			return
		end
		local searching = style
		local key, reason = PlateText.normalise(searching, query)
		if not key then
			setStatus("error", reason or "Not a plate")
			return
		end
		if owns(key) then
			typed = { key = key, price = nil, free = false }
			setStatus("owned", "✓ Yours already")
			return
		end
		local price = PlateText.price(key) :: number
		typed = { key = key, price = price, free = false }
		setStatus("checking", `{money(price)} · checking…`)
		task.delay(QUERY_DELAY, function()
			if mine ~= asked then
				return
			end
			local text = query
			local ok, reply = pcall(function()
				return queryRemote:InvokeServer(text, searching)
			end)
			if mine ~= asked then
				return
			end
			if not ok or type(reply) ~= "table" then
				setStatus("error", MESSAGES.unavailable)
			elseif reply.status == "ok" then
				typed = { key = reply.key, price = reply.price, free = reply.available == true }
				if typed.free then
					setStatus("free", `{money(reply.price)} · free to buy`)
				else
					setStatus("taken", MESSAGES.taken)
				end
			elseif reply.status == "invalid" then
				setStatus("error", reply.reason or "Not a plate")
			else
				setStatus("error", MESSAGES[reply.status] or MESSAGES.unavailable)
			end
		end)
	end

	-- What the middle shows: the plate typed; else the one on your car,
	-- if it is of the style picked; else the style's sample, so picking a
	-- style shows its design at once.
	local function subjectKey(): string
		local key = typed.key
		if key then
			return key
		end
		local mine = onCar()
		if mine and PlateText.styleOf(mine) == style then
			return mine
		end
		return HINTS[style].sample
	end

	-- The style's tiers, dearest first: a count of digits and its price.
	local function tiers(code: string): { { digits: number, price: number } }
		local out: { { digits: number, price: number } } = {}
		local byDigits: { [number]: number } = PlateConfig.prices[code] or {}
		for digits, price in pairs(byDigits) do
			table.insert(out, { digits = digits, price = price })
		end
		table.sort(out, function(a, b)
			return a.digits < b.digits
		end)
		return out
	end

	-- A plate of `code` with `digits` digits, as a player would type it;
	-- `rep`: its digits all the same.
	local function ideaText(code: string, digits: number, rep: boolean): string
		local number: string
		if rep then
			number = string.rep(tostring(rng:NextInteger(1, 9)), digits)
		else
			number = tostring(rng:NextInteger(10 ^ (digits - 1), 10 ^ digits - 1))
		end
		if code == "SA" then
			local letters = ""
			for _ = 1, 3 do
				letters ..= PlateText.SA_LETTERS[rng:NextInteger(1, #PlateText.SA_LETTERS)].latin
			end
			return `{letters} {number}`
		elseif code == "DU" then
			return `{string.char(rng:NextInteger(65, 90))} {number}`
		elseif code == "AD" then
			return `{rng:NextInteger(4, 22)} {number}`
		end
		return `{rng:NextInteger(1, 89)} {number}`
	end

	-- The shelf's plates for `code`: IDEAS_PER_TIER from each tier, dearest
	-- tier first. PlateText says each is a plate; none is one you own.
	local function makeIdeas(code: string): { string }
		local out: { string } = {}
		local seen: { [string]: boolean } = {}
		for _, t in tiers(code) do
			for n = 1, IDEAS_PER_TIER do
				for _ = 1, IDEA_TRIES do
					local key = PlateText.normalise(code, ideaText(code, t.digits, n == 2 and t.digits > 1))
					if key and not seen[key] and not owns(key) and PlateText.price(key) then
						seen[key] = true
						table.insert(out, key)
						break
					end
				end
			end
		end
		return out
	end

	local function shelf(): { string }
		local list = ideas[style]
		if not list then
			list = makeIdeas(style)
			ideas[style] = list
		end
		local out: { string } = {}
		for _, key in list do
			local p = PlateText.parts(key)
			if p and not owns(key) and (tier == nil or #p.digits == tier) then
				table.insert(out, key)
			end
		end
		return out
	end

	local function isIdea(key: string): boolean
		local list = ideas[style]
		return key ~= "" and list ~= nil and table.find(list, key) ~= nil and not owns(key)
	end

	-- A shelf plate into the search box, as if typed: the subject shows it
	-- and the server is asked whether it is free.
	local function ask(key: string)
		local text = PlateText.typed(key) or ""
		local box = queryBox
		if box and box.Parent then
			box.Text = text -- its Text signal runs the search
		else
			query = text
			search()
		end
	end

	local function plateEntry(key: string, name: string): Types.Entry
		return {
			key = key,
			slot = "plate",
			name = name,
			price = 0,
			rare = false,
			shape = "wide",
			fades = false,
			draw = function(tile: Frame)
				-- The plate art is the swatch, edges and all.
				tile.BackgroundTransparency = 1
				local edge = tile:FindFirstChildOfClass("UIStroke")
				if edge then
					edge:Destroy()
				end
				PlateStyles.draw(tile, if key == "" then default() else key, format())
			end,
		}
	end

	local page: Page.Page
	page = {
		tab = { id = "plates", label = "PLATES", arabic = "لوحات", icon = Parts.ICON.plates },
		blur = 16,
		dim = 0.5,
		views = function()
			local out: { Types.ViewDef } = {}
			if staged() then
				-- The page draws its regions itself.
				return out
			end
			for _, st in PlateText.STYLES do
				table.insert(out, { id = st.code, label = st.name })
			end
			return out
		end,
		view = function()
			return style
		end,
		setView = function(id: string)
			if id ~= style and HINTS[id] then
				style = id
				tier = nil
				shell.fill()
				search()
			end
		end,
		note = function()
			return nil
		end,
		entries = function()
			local out: { Types.Entry } = {}
			if default() then
				table.insert(out, plateEntry("", "Default"))
			end
			for _, k in ownedKeys() do
				table.insert(out, plateEntry(k, shown(k)))
			end
			-- The shelf: plates for sale, after your own.
			for _, k in shelf() do
				local e = plateEntry(k, PlateText.typed(k) or k)
				e.price = PlateText.price(k) or 0
				table.insert(out, e)
			end
			return out
		end,
		stateOf = function(e: Types.Entry): Types.EntryState
			if isIdea(e.key) then
				-- For sale: its price; chosen while it is the one asked for.
				return { chosen = typed.key == e.key, disabled = false, word = money(e.price), kind = "price" }
			end
			local on = if e.key == "" then equipped() == nil else equipped() == e.key
			return {
				chosen = on,
				disabled = false,
				word = if on then "ON CAR" elseif e.key == "" then "THIS SESSION" else "✓ OWNED",
				kind = if on then "oncar" elseif e.key == "" then "note" else "owned",
			}
		end,
		tap = function(e: Types.Entry)
			if isIdea(e.key) then
				ask(e.key)
				return
			end
			local on = if e.key == "" then equipped() == nil else equipped() == e.key
			if on then
				return
			end
			task.spawn(function()
				local s = act(if e.key == "" then "unequip" else "equip", e.key)
				if s == "done" then
					shell.sound("fit")
				else
					shell.toast(MESSAGES[s] or MESSAGES.unavailable, "error")
				end
				shell.refresh()
			end)
		end,
		foot = function(): Types.Foot
			local key, price = typed.key, typed.price
			if key and price and typed.free and not owns(key) then
				return { name = shown(key), rare = false, action = "buy", price = price }
			end
			-- Nothing to buy: the action stays, grey, saying why (the
			-- garage's ON YOUR CAR), so no layout shows a hole there.
			local fitted = onCar()
			local why = if status == "checking"
				then "CHECKING…"
				elseif status == "taken" then "TAKEN"
				elseif status == "owned" then "YOURS"
				elseif status == "error" then "CAN'T BUY"
				else "ON YOUR CAR"
			return {
				name = if fitted then shown(fitted) else "",
				rare = false,
				action = "oncar",
				price = 0,
				label = why,
			}
		end,
		action = function()
			local key, price = typed.key, typed.price
			if not key or not price or not typed.free or owns(key) then
				return
			end
			shell.sheet({
				title = "BUY THIS PLATE",
				name = shown(key),
				rare = false,
				what = "Yours alone: nobody else can own it",
				price = price,
				entry = plateEntry(key, shown(key)),
			}, function()
				-- The search this buy is for: a reply that comes back after
				-- a new one was typed leaves that one alone.
				local mine = asked
				local s = act("buy", key)
				if s == "done" then
					shell.sound("buy")
					shell.toast(`Bought {shown(key)}`, "done")
					-- A plate bought goes on the car you are in.
					act("equip", key)
					if mine == asked then
						typed.free = false
						setStatus("owned", "✓ Yours already")
					end
				else
					shell.toast(MESSAGES[s] or MESSAGES.unavailable, "error")
					if s == "taken" and mine == asked then
						typed.free = false
						setStatus("taken", MESSAGES.taken)
					end
				end
			end)
		end,
		subject = function()
			local key = subjectKey()
			return PlateText.typed(key) or key, styleName(PlateText.styleOf(key))
		end,
		starred = function()
			return nil
		end,
		star = function() end,
		form = function()
			if staged() then
				return function(parent: Frame, width: number, _shade: boolean, _scroller: string?, height: number?): Types.Form
					statusLabel = nil
					local byKey: { [string]: Types.Entry } = {}
					local cards: { StorePlates.Card } = {}
					for _, e in page.entries() do
						byKey[e.key] = e
						-- A card's name is the plate's characters alone (the list
						-- before named an owned one with its region too).
						local name = if e.key == "" then e.name else (PlateText.typed(e.key) or e.name)
						table.insert(cards, { key = e.key, name = name, draw = e.draw, picked = false, word = "", kind = "none" })
					end
					local styles: { { id: string, label: string } } = {}
					for _, st in PlateText.STYLES do
						table.insert(styles, { id = st.code, label = st.name })
					end
					local made = StorePlates.build(parent, width, height, {
						touch = shell.touch(),
						intro = introNext,
						format = format(),
						styles = styles,
						style = style,
						setStyle = function(id: string)
							shell.sound("tab")
							page.setView(id)
						end,
						placeholder = HINTS[style].placeholder,
						query = query,
						box = function(box: TextBox)
							queryBox = box
							box:GetPropertyChangedSignal("Text"):Connect(function()
								if box.Text ~= query then
									query = box.Text
									search()
								end
							end)
						end,
						status = function(): (string, Color3)
							-- (A free plate's price is on the banner and the action.)
							return if status == "free" then "" else message,
								if status == "free" then Theme.color.gold
									elseif status == "taken" or status == "error" then Theme.color.error
									elseif status == "owned" then Theme.color.owned
									else Theme.color.textDim
						end,
						subject = function(): StorePlates.Subject
							local key = subjectKey()
							local price = typed.price
							local mine = owns(key) or onCar() == key
							local buying = typed.key == key and price ~= nil and not mine
							return {
								key = key,
								name = PlateText.typed(key) or key,
								region = styleName(PlateText.styleOf(key)),
								tag = if buying and price then money(price) elseif onCar() == key then "ON CAR" elseif mine then "YOURS" else "",
								coin = buying,
								owned = mine,
							}
						end,
						cards = cards,
						state = function(key: string)
							local e = byKey[key]
							if not e then
								return { picked = false, word = "", kind = "none" :: any }
							end
							local st = page.stateOf(e)
							local kind: any = if st.kind == "price" then "price"
								elseif st.kind == "oncar" or st.kind == "owned" then "yours"
								else "note"
							-- One card is picked: the plate the banner shows (the list
							-- before lit both the one on the car and the one asked for).
							local shownKey = subjectKey()
							local picked = if key == "" then default() == shownKey else key == shownKey
							return { picked = picked, word = (string.gsub(st.word, "^✓%s*", "")), kind = kind }
						end,
						pick = function(key: string)
							local e = byKey[key]
							if e and not shell.busy() then
								shell.sound("tap")
								page.tap(e)
							end
						end,
						foot = function()
							local f = page.foot()
							if f.action == "buy" then
								return { text = `BUY  {money(f.price)}`, enabled = true }
							end
							return { text = f.label or "ON YOUR CAR", enabled = false }
						end,
						act = function()
							shell.sound("tap")
							page.action()
						end,
						tap = shell.tap,
						busy = shell.busy,
					})
					introNext = false
					built = made
					return { root = made.root, fills = true }
				end
			end
			return function(parent: Frame, width: number): Types.Form
				local touch = shell.touch()
				local rtl = Loc.rtl()
				local boxH = if touch then 34 else 40
				local lineH = if touch then 14 else 16
				local chipsH = if touch then 0 else 30
				-- A fixed height: the screen puts the plates under it.
				local height = boxH + 4 + lineH + (if chipsH > 0 then 4 + chipsH else 0)
				local f = Make.frame(parent, "Search")
				f.Size = UDim2.fromOffset(width, height)
				local field = Make.frame(f, "Field", Theme.color.panel, Theme.alpha.panel)
				field.Size = UDim2.new(1, 0, 0, boxH)
				Make.corner(field, Theme.radius.md)
				local edge = Make.stroke(field, Theme.color.line, Theme.stroke.hair, 0)
				local glass = Make.image(field, "Icon", Make.art.search, Theme.color.gold)
				glass.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0.5)
				glass.Position = UDim2.new(if rtl then 1 else 0, if rtl then -12 else 12, 0.5, 0)
				glass.Size = UDim2.fromOffset(16, 16)
				local box = Instance.new("TextBox")
				box.Name = "Query"
				box.BackgroundTransparency = 1
				box.ClearTextOnFocus = false
				box.Text = query
				box.PlaceholderText = HINTS[style].placeholder
				box.PlaceholderColor3 = Theme.color.textOff
				box.TextColor3 = Theme.color.text
				box.FontFace = Theme.type.title.font
				box.TextSize = Theme.type.title.size
				box.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
				box.Position = UDim2.fromOffset(if rtl then 8 else 36, 0)
				box.Size = UDim2.new(1, -44, 1, 0)
				box.Parent = field
				queryBox = box
				box:GetPropertyChangedSignal("Text"):Connect(function()
					if box.Text ~= query then
						query = box.Text
						search()
					end
				end)
				-- Under the confirm the box gives its focus back, so the plate
				-- being bought cannot change under it.
				box.Focused:Connect(function()
					if shell.busy() then
						box:ReleaseFocus()
						return
					end
					edge.Color = Theme.color.gold
				end)
				box.FocusLost:Connect(function()
					edge.Color = Theme.color.line
				end)
				local line = Make.text(f, "Status", "", Theme.type.small, Theme.color.textDim)
				line.Position = UDim2.fromOffset(4, boxH + 4)
				line.Size = UDim2.new(1, -8, 0, lineH)
				line.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
				statusLabel = line
				paintStatus()
				-- A PC's price tiers under the box: what a plate of the style
				-- costs by its digits; a chip narrows the shelf to its tier
				-- (again: all of them). A phone has no room for the row: its
				-- shelf plates carry their own prices.
				if chipsH > 0 then
					local chips = Make.frame(f, "Tiers")
					chips.Position = UDim2.fromOffset(0, boxH + 4 + lineH + 4)
					chips.Size = UDim2.new(1, 0, 0, chipsH)
					Make.list(chips, false, 8, rtl)
					for i, t in tiers(style) do
						local on = tier == t.digits
						local chip = Instance.new("TextButton")
						chip.Name = "Tier_" .. t.digits
						chip.LayoutOrder = i
						chip.AutoButtonColor = false
						chip.Text = ""
						chip.BorderSizePixel = 0
						chip.BackgroundColor3 = if on then Theme.color.text else Theme.color.panel
						chip.BackgroundTransparency = if on then 0 else Theme.alpha.panel
						chip.AutomaticSize = Enum.AutomaticSize.X
						chip.Size = UDim2.fromOffset(0, chipsH)
						Make.corner(chip, Theme.radius.sm)
						local chipEdge = Make.stroke(chip, Theme.color.line, Theme.stroke.hair, if on then 1 else 0)
						Make.pad(chip, 0, 10, 0, 10)
						Make.list(chip, false, 6, rtl)
						local word = Make.text(chip, "Digits", `{t.digits} {if t.digits == 1 then "DIGIT" else "DIGITS"}`, Theme.type.label, if on then Theme.color.ink else Theme.color.textDim)
						word.AutomaticSize = Enum.AutomaticSize.X
						word.Size = UDim2.fromScale(0, 1)
						word.TextTruncate = Enum.TextTruncate.None
						local price = Make.text(chip, "Price", money(t.price), Theme.type.number, if on then Theme.color.ink else Theme.color.gold)
						price.LayoutOrder = 1
						price.AutomaticSize = Enum.AutomaticSize.X
						price.Size = UDim2.fromScale(0, 1)
						price.TextTruncate = Enum.TextTruncate.None
						chip.Parent = chips
						chip.Activated:Connect(function()
							if shell.busy() then
								return
							end
							shell.sound("tab")
							tier = if tier == t.digits then nil else t.digits
							shell.fill()
							shell.refresh()
						end)
						Hover.watch(chip, function(over: boolean)
							if not on then
								chipEdge.Color = if over then Theme.color.text else Theme.color.line
							end
						end)
					end
				end
				return { root = f, fills = false }
			end
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			-- The plate, big, in the middle of the feature panel (the store's
			-- screen gives the panel its soft light).
			local holder = Make.frame(frame, "Plate")
			holder.Size = UDim2.fromScale(1, 1)
			local art = Make.frame(holder, "Art")
			art.AnchorPoint = Vector2.new(0.5, 0.5)
			art.Position = UDim2.fromScale(0.5, 0.45)
			art.Size = UDim2.new(0.86, 0, 0.6, 0)
			local _ = touch
			local drawn: string? = nil
			return {
				refresh = function()
					local key = subjectKey()
					local sig = key .. "|" .. format()
					if sig ~= drawn then
						local first = drawn == nil
						drawn = sig
						PlateStyles.draw(art, key, format())
						if not first then
							Motion.arrive(art, Vector2.new(0, Theme.slide * 0.4))
						end
					end
				end,
				destroy = function()
					holder:Destroy()
				end,
			}
		end,
		paint = function()
			local b = built
			if b and b.root.Parent and staged() then
				b.paint()
			end
		end,
		shown = function()
			-- A new shelf each time the shop comes up.
			table.clear(ideas)
			tier = nil
			introNext = true
			page.stageless, page.footless, page.bleed = staged(), staged(), staged()
			search()
		end,
		-- "stage": the page draws itself across the store's panel, its plate
		-- on the banner and its action on the poster.
		stageless = staged(),
		footless = staged(),
		bleed = staged(),
	}

	for _, name in { "Plates", "PlateEquipped", "PlateDefault" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			-- A plate bought or fitted elsewhere: the list.
			if shell.showing() ~= "plates" then
				return
			end
			if name == "Plates" then
				shell.fill()
			end
			shell.refresh()
		end)
	end
	return page
end

return Plates
