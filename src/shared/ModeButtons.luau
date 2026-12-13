--!strict
-- A small button for each drive mode of our own car, in place of the top
-- row's DRIFT and CLIPS tabs that stepped through them (client ModePick).
-- The owner, 2026-12-14, narrowing the modes down: "for clips and drift,
-- layout the modes as sepperate buttons. do it in a way at the top where it
-- doesnt blick my vivew. make them smaller buttons maybe".
--
-- Two blocks in the top corners, the middle of the screen left clear: the
-- arcade feels (ArcadeFeels.order) on the left, the recordings' modes
-- (ClipModes.order) on the right. Blue, as the top row's own-drive switches
-- were (anything on the A-Chassis kit is red). The one the car drives on
-- is filled; a recordings' mode tapped again goes off, back to the feel.
local ModeButtons = {
	-- false: no buttons, and the top row's DRIFT and CLIPS tabs step the
	-- modes again (where their own switches are on).
	on = true,
	-- The car starts on the first feel of ArcadeFeels.order where the feel
	-- it has is not on that list (2026-12-14: the list is Hajwala Control
	-- alone, and an unpicked car is on Main, which has no button; without
	-- this nothing would be lit and Kit Tap switched off would land on a
	-- drive that is not one of the three).
	startOnFirst = true,
	-- In the phone controls' units (KitTune.touch.designHeight, 354 to the
	-- screen's height). From the top of the screen and from its side.
	top = 44,
	side = 8,
	-- The left block starts further in: the STORE, GARAGE and CUSTOMIZE
	-- tiles stand in that corner (x 14 to 57 of 750 on the emulated phone;
	-- at 8 the block lay over them).
	leftSide = 58,
	-- One button; the kit row's are 92 by 34.
	size = Vector2.new(60, 20),
	gap = 3,
	-- Buttons across in each block (three keep both blocks clear of the
	-- KIT row in the middle on a phone).
	perRow = 3,
	-- The words shrink to fit, between these.
	textMax = 10,
	textMin = 6,
	-- Unlit: this clear, so the sky shows through.
	restAlpha = 0.45,
	-- On a tall desktop window the buttons stop growing here.
	maxUnit = 1.6,
	blue = Color3.fromRGB(38, 110, 230),
}

return ModeButtons
