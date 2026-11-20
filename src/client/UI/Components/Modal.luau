--!strict
-- The confirm before anything is spent (the owner, 2026-09-28: "Nothing is
-- bought without an explicit confirm"; kept through the overhaul,
-- 2026-11-11: "keep confirm"). The screen dims, a panel comes up in the
-- middle with the thing, its price, the cash now and the cash after, and
-- two buttons: CANCEL and the sunset BUY. Only BUY spends. Without the cash
-- the last row reads how much is short, in red, and BUY shakes its head
-- with the error sound instead of acting.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Loc = require(UI:WaitForChild("Loc"))
local Hover = require(UI.Parent:WaitForChild("Hover"))
local Button = require(script.Parent:WaitForChild("Button"))
local Panel = require(script.Parent:WaitForChild("Panel"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local Modal = {}

export type BuyInfo = {
	title: string, -- BUY THIS PAINT
	name: string,
	price: number,
	tier: string?,
	-- Paints the thing on a tile; nil: no picture.
	draw: ((tile: Frame) -> ())?,
	round: boolean?,
}
-- The shape the screens' controllers already hold a confirm by (it was
-- Looks/Parts' Sheet): `update` with the cash now and whether the purchase
-- is on its way; `press` is a keyboard's Enter or Backspace.
export type Sheet = {
	holder: Frame,
	update: (cash: number, working: boolean) -> (),
	press: (which: "buy" | "cancel") -> (),
}

local WIDTH = 340

function Modal.buy(gui: ScreenGui, scale: number, info: BuyInfo, onCancel: () -> (), onBuy: () -> ()): Sheet
	local holder = Make.frame(gui, "ConfirmSheet")
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = 20
	-- The dim takes every tap under the panel, and the pointer.
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Theme.color.scrim
	scrim.BackgroundTransparency = 1
	scrim.Position = UDim2.fromScale(-0.5, -0.5)
	scrim.Size = UDim2.fromScale(2, 2)
	scrim.ZIndex = 20
	scrim:SetAttribute(Hover.BLOCK, true)
	scrim.Parent = holder
	Motion.play(scrim, Theme.motion.fade, { BackgroundTransparency = Theme.alpha.scrim })

	local body = Make.frame(holder, "Body")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromOffset(0, 0)
	body.ZIndex = 21
	Make.scale(body).Scale = scale
	local panel = Panel.new(body, "Panel", { radius = Theme.radius.lg })
	panel.BackgroundTransparency = 0.04
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Size = UDim2.fromOffset(WIDTH, 0)
	panel.ZIndex = 21
	Make.pad(panel, 16, 16, 16, 16)
	Make.list(panel, true, 10)

	local title = Make.text(panel, "Title", info.title, Theme.type.label, Theme.color.textDim)
	title.LayoutOrder = 1
	title.Size = UDim2.new(1, 0, 0, 16)
	title.ZIndex = 22

	-- The thing: its picture, its tier's mark, its name.
	local head = Make.frame(panel, "Thing")
	head.LayoutOrder = 2
	head.Size = UDim2.new(1, 0, 0, 52)
	head.ZIndex = 22
	local x = 0
	local draw = info.draw
	if draw then
		local tile = Make.frame(head, "Tile", Color3.new(1, 1, 1), 0)
		tile.Size = UDim2.fromOffset(52, 52)
		tile.ClipsDescendants = true
		tile.ZIndex = 22
		Make.corner(tile, if info.round then Theme.radius.pill else Theme.radius.sm)
		Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
		pcall(function(): any
			draw(tile)
			return nil
		end)
		if info.round then
			for _, c in tile:GetChildren() do
				if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
					Make.corner(c, Theme.radius.pill)
				end
			end
		end
		x = 64
	end
	if info.tier and TierMark.rank(info.tier) > 1 then
		local mark = TierMark.new(head, info.tier, 16)
		mark.AnchorPoint = Vector2.new(0, 0.5)
		mark.Position = UDim2.new(0, x, 0.5, 0)
		mark.ZIndex = 22
		x += 22
	end
	local name = Make.text(head, "Name", info.name, Theme.type.title)
	name.Position = UDim2.fromOffset(x, 0)
	name.Size = UDim2.new(1, -x, 1, 0)
	name.ZIndex = 22

	local function row(order: number, key: string): TextLabel
		local r = Make.frame(panel, "Row" .. order)
		r.LayoutOrder = order
		r.Size = UDim2.new(1, 0, 0, 22)
		r.ZIndex = 22
		local k = Make.text(r, "Key", Loc.t(key), Theme.type.body, Theme.color.textDim)
		k.Size = UDim2.fromScale(0.5, 1)
		k.ZIndex = 22
		local v = Make.text(r, "Value", "", Theme.type.number)
		v.Position = UDim2.fromScale(0.5, 0)
		v.Size = UDim2.fromScale(0.5, 1)
		v.TextXAlignment = Enum.TextXAlignment.Right
		v.ZIndex = 22
		return v
	end
	local priceV = row(3, "modal.price")
	priceV.TextColor3 = Theme.color.gold
	local cashV = row(4, "modal.cash")
	local rule = Make.frame(panel, "Rule", Theme.color.line, 0.3)
	rule.LayoutOrder = 5
	rule.Size = UDim2.new(1, 0, 0, 1)
	rule.ZIndex = 22
	local afterV = row(6, "modal.after")

	local buttons = Make.frame(panel, "Buttons")
	buttons.LayoutOrder = 7
	buttons.Size = UDim2.new(1, 0, 0, Theme.minTarget + 4)
	buttons.ZIndex = 22
	-- The pair stand edge to edge, 8 between their slanted sides (their
	-- boxes overlap by the lean; apart, the gap was 8 and the lean).
	local pairLean = Make.lean(Theme.minTarget + 4)
	local half = math.floor((WIDTH - 32 - 8 + pairLean) / 2)
	local working, lacking = false, false
	local buy: Button.Button
	local function pressCancel()
		if not working then
			onCancel()
		end
	end
	local function pressBuy()
		if working then
			return
		end
		if lacking then
			Sound.play("error")
			Motion.shake(panel)
		else
			onBuy()
		end
	end
	local cancel = Button.new(buttons, {
		text = Loc.t("modal.cancel"),
		kind = "secondary",
		width = half,
		height = Theme.minTarget + 4,
		style = Theme.type.label,
		onActivated = pressCancel,
	})
	cancel.root.Name = "Cancel"
	cancel.root.ZIndex = 22
	cancel.label.ZIndex = 23
	buy = Button.new(buttons, {
		text = Loc.t("action.buy"),
		kind = "primary",
		width = half,
		height = Theme.minTarget + 4,
		sound = "",
		onActivated = pressBuy,
	})
	buy.root.Name = "Buy"
	buy.root.Position = UDim2.fromOffset(half + 8 - pairLean, 0)
	buy.root.ZIndex = 22
	buy.label.ZIndex = 23
	Motion.arrive(panel, Vector2.new(0, Theme.slide))

	return {
		holder = holder,
		press = function(which: "buy" | "cancel")
			if which == "buy" then
				pressBuy()
			else
				pressCancel()
			end
		end,
		update = function(cash: number, busy: boolean)
			working = busy
			local short = info.price - cash
			lacking = short > 0
			priceV.Text = Make.money(info.price)
			cashV.Text = Make.money(cash)
			afterV.Text = if lacking then Loc.t("modal.short", { amount = Make.money(short) }) else Make.money(cash - info.price)
			afterV.TextColor3 = if lacking then Theme.color.error else Theme.color.text
			buy.setText(if busy then "…" else Loc.t("action.buy"))
			-- Short of cash it stays pressable (it answers with the shake) but
			-- no longer wears the sunset.
			buy.setKind(if lacking then "secondary" else "primary")
			buy.setEnabled(not busy)
			cancel.setEnabled(not busy)
		end,
	}
end

-- A thing on the store's shelf, opened (the owner, 2026-11-18: "when u click
-- on it it should open another like confirm page/popup with this showing
-- [the car wearing it] ... also it should indicate somewhere, mod/paint,
-- etc"). The same sheet as `buy` to its screen (holder, update, press), and
-- still the confirm: a tap on a card only opens this; its own action is the
-- one that spends. At the left the car wearing the thing (`preview`; with no
-- car out, the thing itself, `draw`); at the right what kind of thing it is
-- beside its rarity's mark, its name, its price, the one action, and under
-- it TRY ON and the wishlist's star.
export type ItemInfo = {
	kind: string, -- PAINT, EXHAUST, SET
	name: string,
	tier: string?,
	-- Its own colour: the glow behind the car.
	color: Color3,
	-- What it costs in cash (0: not a cash price), and the price as written
	-- ("10,000", "R$ 99", "OWNED").
	price: number,
	priceText: string,
	priceKind: "cash" | "robux" | "owned",
	-- The action's words, and whether it can act at all (IN YOUR GARAGE
	-- cannot).
	action: string,
	enabled: boolean,
	-- A second action's words (TRY ON); nil for none.
	second: string?,
	-- The wishlist's star now: on, off, nil for none. Read on every update.
	starred: (() -> boolean?)?,
	-- Draws the car in the box; returns what clears it, or nil if there was
	-- no car to draw.
	preview: ((box: Frame) -> (() -> ())?)?,
	-- The thing itself on a tile, shown when there is no car.
	draw: ((tile: Frame) -> ())?,
	round: boolean?,
}
export type ItemActs = { close: () -> (), act: () -> (), second: () -> (), star: () -> () }

-- Reference pixels (a phone's 844 x 390 scaled by `scale`): the panel, the
-- picture's share of its width, the room round its parts.
local ITEM = { w = 560, h = 236, picture = 0.55, pad = 14, close = 34 }

function Modal.item(gui: ScreenGui, scale: number, info: ItemInfo, acts: ItemActs): Sheet
	local holder = Make.frame(gui, "ItemSheet")
	holder.Size = UDim2.fromScale(1, 1)
	holder.ZIndex = 20
	local working, lacking = false, false
	local function pressClose()
		if not working then
			acts.close()
		end
	end
	-- The dim takes every tap under the panel; a tap on it closes the sheet.
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Theme.color.scrim
	scrim.BackgroundTransparency = 1
	scrim.Position = UDim2.fromScale(-0.5, -0.5)
	scrim.Size = UDim2.fromScale(2, 2)
	scrim.ZIndex = 20
	scrim:SetAttribute(Hover.BLOCK, true)
	scrim.Parent = holder
	scrim.Activated:Connect(pressClose)
	Motion.play(scrim, Theme.motion.fade, { BackgroundTransparency = Theme.alpha.scrim })

	local body = Make.frame(holder, "Body")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Size = UDim2.fromOffset(0, 0)
	body.ZIndex = 21
	Make.scale(body).Scale = scale
	local panel = Panel.new(body, "Panel", { radius = Theme.radius.lg })
	panel.BackgroundTransparency = 0.03
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Size = UDim2.fromOffset(ITEM.w, ITEM.h)
	panel.ZIndex = 21
	Make.solid(panel)
	local function z(o: GuiObject, n: number)
		o.ZIndex = n
		for _, d in o:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex = math.max(d.ZIndex, n)
			end
		end
	end

	-- The picture: a dark floor, the thing's colour glowing low on it, the car.
	local pad = ITEM.pad
	local picW = math.floor(ITEM.w * ITEM.picture)
	local picture = Make.frame(panel, "Picture", Color3.new(1, 1, 1), 0)
	picture.Position = UDim2.fromOffset(pad, pad)
	picture.Size = UDim2.fromOffset(picW - pad, ITEM.h - 2 * pad)
	picture.ClipsDescendants = true
	picture.ZIndex = 22
	Make.corner(picture, Theme.radius.md)
	local floor = Instance.new("UIGradient")
	floor.Rotation = 90
	floor.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.panelHi),
		ColorSequenceKeypoint.new(0.62, Theme.color.block),
		ColorSequenceKeypoint.new(0.64, Theme.color.ground),
		ColorSequenceKeypoint.new(1, Theme.color.panel),
	})
	floor.Parent = picture
	local _, _, value = info.color:ToHSV()
	local glow = Make.image(picture, "Glow", Make.art.spot, if value < 0.25 then Theme.color.gold else info.color, 0.45)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.66)
	glow.Size = UDim2.fromScale(1.5, 1.1)
	glow.ZIndex = 22
	local stage = Make.frame(picture, "Stage")
	stage.Size = UDim2.fromScale(1, 1)
	stage.ZIndex = 23
	local clear: (() -> ())? = nil
	task.defer(function()
		-- (After a frame: the box has its size by then, which the car's
		-- eye is fitted to.)
		if not holder.Parent then
			return
		end
		local preview = info.preview
		if preview then
			clear = preview(stage)
			z(stage, 23)
		end
		local draw = info.draw
		if not clear and draw then
			local side = math.floor((ITEM.h - 2 * pad) * 0.5)
			local tile = Make.frame(stage, "Tile", Color3.new(1, 1, 1), 0)
			tile.AnchorPoint = Vector2.new(0.5, 0.5)
			tile.Position = UDim2.fromScale(0.5, 0.5)
			tile.Size = UDim2.fromOffset(side, side)
			tile.ClipsDescendants = true
			Make.corner(tile, if info.round then Theme.radius.pill else Theme.radius.md)
			Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
			pcall(function(): any
				draw(tile)
				return nil
			end)
			if info.round then
				for _, c in tile:GetChildren() do
					if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
						Make.corner(c, Theme.radius.pill)
					end
				end
			end
			z(tile, 23)
		end
	end)
	holder.Destroying:Once(function()
		local c = clear
		if c then
			c()
		end
	end)

	-- The words: the kind beside the rarity's mark, the name, the price.
	local colX = picW + pad
	local colW = ITEM.w - colX - pad
	local y = pad + 2
	local x = colX
	if info.tier and TierMark.rank(info.tier) > 1 then
		local mark = TierMark.new(panel, info.tier, 16)
		mark.AnchorPoint = Vector2.new(0, 0.5)
		mark.Position = UDim2.fromOffset(x, y + 11)
		z(mark, 22)
		x += 22
	end
	local chip = Make.text(panel, "Kind", info.kind, Theme.type.label, Theme.color.ink)
	chip.BackgroundColor3 = Theme.color.text
	chip.BackgroundTransparency = 0
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Position = UDim2.fromOffset(x, y)
	chip.Size = UDim2.fromOffset(0, 22)
	chip.TextTruncate = Enum.TextTruncate.None
	chip.ZIndex = 22
	Make.corner(chip, Theme.radius.sm)
	Make.pad(chip, 0, 8, 0, 8)
	if info.tier and TierMark.rank(info.tier) > 1 then
		local tier = Make.text(panel, "Tier", string.upper(info.tier), Theme.type.label, TierMark.color(info.tier))
		tier.AnchorPoint = Vector2.new(1, 0)
		tier.Position = UDim2.fromOffset(ITEM.w - pad - ITEM.close - 6, y)
		tier.Size = UDim2.fromOffset(90, 22)
		tier.TextXAlignment = Enum.TextXAlignment.Right
		tier.ZIndex = 22
	end
	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.AutoButtonColor = false
	close.BackgroundColor3 = Theme.color.block
	close.BackgroundTransparency = Theme.alpha.block
	close.BorderSizePixel = 0
	close.Text = "×"
	close.FontFace = Theme.type.title.font
	close.TextSize = 24
	close.TextColor3 = Theme.color.text
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.fromOffset(ITEM.w - pad + 4, pad - 6)
	close.Size = UDim2.fromOffset(ITEM.close, ITEM.close)
	close.ZIndex = 23
	Make.corner(close, Theme.radius.sm)
	close.Parent = panel
	close.Activated:Connect(pressClose)

	local nameSize = 34
	local name = Make.text(panel, "Name", string.upper(info.name), Theme.type.hero)
	name.Position = UDim2.fromOffset(colX, y + 30)
	name.Size = UDim2.fromOffset(colW, nameSize * 2 + 4)
	name.TextWrapped = true
	name.TextYAlignment = Enum.TextYAlignment.Top
	name.TextScaled = true
	name.ZIndex = 22
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = nameSize
	cap.MinTextSize = 14
	cap.Parent = name

	local buttonH = Theme.minTarget + 2
	local secondH = if info.second or info.starred then Theme.minTarget - 8 else 0
	local buttonsY = ITEM.h - pad - buttonH - (if secondH > 0 then secondH + 6 else 0)
	local priceH = 30
	local price = Make.frame(panel, "Price")
	price.AnchorPoint = Vector2.new(0, 1)
	price.Position = UDim2.fromOffset(colX, buttonsY - 8)
	price.AutomaticSize = Enum.AutomaticSize.X
	price.Size = UDim2.fromOffset(0, priceH)
	price.ZIndex = 22
	Make.list(price, false, 6)
	if info.priceKind == "cash" then
		local coin = Make.image(price, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(22, 22)
		coin.ZIndex = 22
	end
	local priceWord = Make.text(price, "Word", info.priceText, Theme.type.numberBig, if info.priceKind == "owned" then Theme.color.owned else Theme.color.gold)
	priceWord.LayoutOrder = 2
	priceWord.AutomaticSize = Enum.AutomaticSize.X
	priceWord.Size = UDim2.fromOffset(0, priceH)
	priceWord.TextTruncate = Enum.TextTruncate.None
	priceWord.ZIndex = 22
	-- Short of the cash: how much, in red, beside the price.
	local short = Make.text(price, "Short", "", Theme.type.label, Theme.color.error)
	short.LayoutOrder = 3
	short.AutomaticSize = Enum.AutomaticSize.X
	short.Size = UDim2.fromOffset(0, priceH)
	short.TextTruncate = Enum.TextTruncate.None
	short.ZIndex = 22

	local function pressAct()
		if working or not info.enabled then
			return
		end
		if lacking then
			Sound.play("error")
			Motion.shake(panel)
		else
			acts.act()
		end
	end
	local act = Button.new(panel, {
		text = info.action,
		kind = "primary",
		width = colW,
		height = buttonH,
		sound = "",
		onActivated = pressAct,
	})
	act.root.Name = "Act"
	act.root.Position = UDim2.fromOffset(colX, buttonsY)
	act.root.ZIndex = 22
	act.label.ZIndex = 23
	local second: Button.Button? = nil
	local star: Button.Button? = nil
	if secondH > 0 then
		-- The star is a slanted block as TRY ON is, the two edge to edge with
		-- 6 between their sides and its right on the action's (it was a square
		-- box: a wedge between it and TRY ON's slanted side, 6 px at the top
		-- and 14 at the foot).
		local secondLean = Make.lean(secondH)
		local starW = if info.starred then secondH + 8 + secondLean else 0
		local word = info.second
		if word then
			local b = Button.new(panel, {
				text = word,
				kind = "light",
				width = colW - (if starW > 0 then starW + 6 - secondLean else 0),
				height = secondH,
				style = Theme.type.label,
				onActivated = function()
					if not working then
						acts.second()
					end
				end,
			})
			b.root.Name = "Second"
			b.root.Position = UDim2.fromOffset(colX, buttonsY + buttonH + 6)
			b.root.ZIndex = 22
			b.label.ZIndex = 23
			second = b
		end
		if info.starred then
			local s = Button.new(panel, {
				text = "☆",
				-- (The raised block: the header's dark one is the sheet's own
				-- colour and did not show on it.)
				kind = "secondary",
				width = starW,
				height = secondH,
				style = { font = Theme.type.title.font, size = math.floor(secondH * 0.62) },
				sound = "",
				onActivated = function()
					if not working then
						acts.star()
					end
				end,
			})
			s.root.Name = "Star"
			s.root.Position = UDim2.fromOffset(colX + colW - starW, buttonsY + buttonH + 6)
			s.root.ZIndex = 22
			s.label.ZIndex = 23
			star = s
		end
	end
	Motion.arrive(panel, Vector2.new(0, Theme.slide))

	return {
		holder = holder,
		press = function(which: "buy" | "cancel")
			if which == "buy" then
				pressAct()
			else
				pressClose()
			end
		end,
		update = function(cash: number, busy: boolean)
			working = busy
			local gap = if info.priceKind == "cash" then info.price - cash else 0
			lacking = gap > 0
			short.Text = if lacking then Loc.t("modal.short", { amount = Make.money(gap) }) else ""
			act.setText(if busy then "…" else info.action)
			act.setKind(if lacking or not info.enabled then "secondary" else "primary")
			act.setEnabled(info.enabled and not busy)
			if second then
				second.setEnabled(not busy)
			end
			local s, read = star, info.starred
			if s and read then
				local on = read()
				s.root.Visible = on ~= nil
				-- (Gold in the words themselves: the button repaints its
				-- label's colour under a pointer.)
				s.setText(if on then `<font color="#{Theme.color.gold:ToHex()}">★</font>` else "☆")
			end
		end,
	}
end

return Modal
