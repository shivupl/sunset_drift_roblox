--!strict
local DriveChoices = require(script.Parent.Parent.DriveChoices)
local ArcadeFeels = require(script.Parent.Parent.ArcadeFeels)
local ClipModes = require(script.Parent.Parent.ClipModes)
local KitTune = require(script.Parent.Parent.KitTune)

return function(t: any)
	t.eq(#DriveChoices.choices, 3, "there are three drives to choose between")
	local seen: { [string]: boolean } = {}
	local kits, plain = 0, 0
	for _, c in DriveChoices.choices do
		t.ok(not seen[c.id], `{c.id} is listed once`)
		seen[c.id] = true
		t.ok(c.name ~= "" and c.arabic ~= "", `{c.id} has its name in both scripts`)
		t.ok(c.name == string.upper(c.name), `{c.id}'s name is in capitals`)
		if c.kit then
			kits += 1
			t.ok(KitTune.modes[c.kit] ~= nil and table.find(KitTune.order, c.kit) ~= nil, `{c.id}'s kit car is on the switch`)
			t.ok(c.feel == nil and c.clip == nil, `{c.id} is the kit car and nothing of our own drive`)
		else
			t.ok(c.feel ~= nil and ArcadeFeels.feels[c.feel :: string] ~= nil, `{c.id} names a feel`)
			t.ok(c.clip == nil or ClipModes.modes[c.clip :: string] ~= nil, `{c.id}'s recordings' mode exists`)
			if c.clip == nil then
				plain += 1
			end
		end
	end
	t.eq(kits, 1, "one of them is the kit car, the one with TUNE")
	t.eq(plain, 1, "one of them is a feel alone, what a car falls back to")
	t.ok(DriveChoices.find(DriveChoices.start) ~= nil, "a car starts on one of the three")
	t.ok(DriveChoices.find(DriveChoices.startOwn) ~= nil and (DriveChoices.find(DriveChoices.startOwn) :: any).kit == nil, "under a kit start, our own car is on one of our own drives")
	t.ok(DriveChoices.find("nope") == nil and DriveChoices.find(nil) == nil, "an unknown id is no choice")
	t.eq(DriveChoices.current(nil, nil).id, "tanteel", "our own car with no mode over its feel is Tanteel")
	t.eq(DriveChoices.current(nil, "kitTap").id, "takhmees", "with Kit Tap on it is Takhmees")
	t.eq(DriveChoices.current("loose16Swing", nil).id, "hajwala", "in the kit car it is Hajwala")
	t.eq(DriveChoices.current("loose16Swing", "kitTap").id, "hajwala", "the kit car wins over a mode left on our own car")
	t.eq(DriveChoices.current(nil, "cutUp").id, "tanteel", "a mode that is not a choice reads as the plain one")
	-- One layout since the owner's pick of 2026-12-15 (more while choosing).
	t.ok(#DriveChoices.looks >= 1, "the menu has a layout")
	t.ok(DriveChoices.choosing or #DriveChoices.looks == 1, "with the choosers off there is one layout")
	t.ok(DriveChoices.icons.names[DriveChoices.icons.pick] ~= nil, "the picked icon is one of the icons")
	for _, look in DriveChoices.parked do
		t.ok(table.find(DriveChoices.looks, look) == nil, `the parked layout {look} is off the button`)
	end
	for look in DriveChoices.pages do
		t.ok(table.find(DriveChoices.looks, look) ~= nil or table.find(DriveChoices.parked, look) ~= nil, `the page {look} is one of the menu's layouts, offered or parked`)
	end
	for _, look in { "tabs", "thirds", "slider" } do
		t.ok(DriveChoices.pages[look] == true and (DriveChoices :: any)[look] ~= nil, `{look} is a page and has its sizes`)
		local size = (DriveChoices :: any)[look].size
		t.ok(typeof(size) == "Vector2" and size.X <= 560 and size.Y <= 290, `{look} is a small panel, not the whole page`)
	end
	local last = 0
	for _, c in DriveChoices.choices do
		t.ok(c.level > last and c.level <= #DriveChoices.level.heights, `{c.id} asks more than the one before it, within the bars drawn`)
		last = c.level
		t.ok(c.tier ~= "" and c.tier == string.upper(c.tier), `{c.id} has its tier word, in capitals`)
		t.ok(type((DriveChoices.demo :: any)[c.move]) == "table" and (DriveChoices.demo :: any)[c.move].period > 0 and (DriveChoices.demo :: any)[c.move].rest ~= nil, `{c.id}'s picture drives a move the demo has`)
		t.ok(((DriveChoices.demo :: any)[c.move].speed or 0) > 0, `{c.id}'s move has a speed for its road`)
		t.ok(#c.about > 0 and #c.about <= 90, `{c.id} has a short line about it`)
		t.ok(table.find(DriveChoices.icons.names, c.emblem) ~= nil, `{c.id}'s emblem is one of the icons`)
	end
	local icons = DriveChoices.icons
	t.ok(#icons.names >= 2 and icons.names[icons.pick] ~= nil, "the button has icons to choose from, one of them showing")
end
