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
	local half = math.floor((WIDTH - 32 - 8) / 2)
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
	buy.root.Position = UDim2.fromOffset(half + 8, 0)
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

return Modal
