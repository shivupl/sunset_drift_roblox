--!strict
-- The numbers of the kit car's body on its springs (KitTune.sway; client
-- KitSway draws it).
local KitTune = require(script.Parent.Parent.KitTune)

return function(t: any)
	local s = KitTune.sway
	t.ok(s ~= nil, "the body sways")
	if not s then
		return
	end
	t.ok(s.damping > 0 and s.damping < 1, "a sway settles, and is one")
	t.ok(s.giveLeast > 0 and s.giveLeast < 1, "a slammed car still moves")
	-- The outer sill, 0.9 m from the middle, at the most lean a car with
	-- `clearM` under it takes, and the nose 2.2 m ahead at the most dive.
	t.ok(0.9 * math.tan(math.rad(s.rollMax)) < s.clearM, "leaning never puts a sill in the road")
	t.ok(2.2 * math.tan(math.rad(s.pitchMax)) < s.clearM, "braking never puts the nose in the road")
	t.ok(s.rollHz < 3 and s.pitchHz < 3 and s.heaveHz < 3, "springs, not a shiver")
	local g = KitTune.glide
	t.ok(g == nil or (g.slideFromDeg < g.slideToDeg and g.slideToDeg <= 15), "the glide is gone before a slide is open")
end
