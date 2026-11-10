--!strict
-- How the plate shop (the menu's PLATES, the top row's STORE) offers
-- plates (ui-polish, 2026-11-09; the owner: "work on the shop also ...
-- make a couple variations that are equally well thought through").
--
--   SHELF    browse first: under your own plates, plates you could buy,
--            each with its price, a few from every price tier of the style
--            picked (Plates' ideas); a tap puts one in the search box, where
--            the server says whether it is still free. On a PC the tiers
--            are chips under the box (one digit 500,000 ... four 20,000)
--            that filter the shelf.
--   COUNTER  search first, as it was: you ask for the plate you want, and
--            only your own plates are listed. A PC shows the tiers' prices
--            under the box, to read, not to press.
--
-- The choice is the LocalPlayer attribute ShopLook (it lasts the session),
-- picked in Settings' SHOP LAYOUT row.
local Players = game:GetService("Players")

export type Look = { id: string, name: string }

local ShopLooks = {}

ShopLooks.ATTRIBUTE = "ShopLook"

local list: { Look } = {
	{ id = "shelf", name = "SHELF" },
	{ id = "counter", name = "COUNTER" },
}
ShopLooks.list = list

function ShopLooks.current(): Look
	local id = Players.LocalPlayer:GetAttribute(ShopLooks.ATTRIBUTE)
	for _, l in list do
		if l.id == id then
			return l
		end
	end
	return list[1]
end

function ShopLooks.set(id: string)
	Players.LocalPlayer:SetAttribute(ShopLooks.ATTRIBUTE, id)
end

return ShopLooks
