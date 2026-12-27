--!strict
-- The kit car's glide (KitTune.glide; client KitGlide).
local KitTune = require(script.Parent.Parent.KitTune)

return function(t: any)
	local g = KitTune.glide
	t.ok(g == nil or (g.slideFromDeg < g.slideToDeg and g.slideToDeg <= 15), "the glide is gone before a slide is open")
end
