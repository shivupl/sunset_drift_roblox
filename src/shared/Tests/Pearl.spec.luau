--!strict
-- Pearl: the pearlescent finish (the owner, 2026-12-18: "create some sort of
-- pearlescent paint finish like we see on many cars"). A panel facing the
-- camera shows the paint's own colour; a panel seen at a glancing angle
-- shifts toward a second hue and a pale sheen. Chrome is gone as a paint
-- finish the same day ("remove the chrome paint finish").
local Pearl = require(script.Parent.Parent.Pearl)
local CosmeticsConfig = require(script.Parent.Parent.CosmeticsConfig)
local CaseConfig = require(script.Parent.Parent.CaseConfig)
local Tests = require(script.Parent)
type T = Tests.T

local function dist(a: Color3, b: Color3): number
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B)
end

return function(t: T)
	local cfg = CosmeticsConfig.render.pearl
	local red = Color3.fromHex("#B3161E")
	local white = Color3.fromHex("#F2F2F0")
	local black = Color3.fromHex("#101012")

	t.ok(dist(Pearl.flop(red, 1, cfg), red) < 1e-4, "a panel facing the camera keeps the paint's colour")
	local last = 0
	for _, facing in { 0.8, 0.6, 0.4, 0.2, 0 } do
		local d = dist(Pearl.flop(red, facing, cfg), red)
		t.ok(d > last, `the shift grows as the panel turns away (facing {facing}: {d})`)
		last = d
	end
	t.ok(last >= 0.15, `a glancing red panel is clearly another colour ({last})`)
	local h0 = red:ToHSV()
	local h1, _, v1 = Pearl.flop(red, 0, cfg):ToHSV()
	local _, _, v0 = red:ToHSV()
	local dh = (h1 - h0 + 1.5) % 1 - 0.5
	t.ok(math.abs(dh) >= 0.02 and math.abs(dh) <= 0.2, `the hue moves, and not to the far side of the wheel ({dh})`)
	t.ok(v1 > v0, "a glancing panel is lighter")
	-- A paint with no hue to shift still pearls: the sheen tints it.
	t.ok(dist(Pearl.flop(white, 0, cfg), white) >= 0.03, "white pearls")
	t.ok(dist(Pearl.flop(black, 0, cfg), black) >= 0.08, "black pearls")
	-- Out-of-range facings are clamped.
	t.ok(dist(Pearl.flop(red, 2, cfg), red) < 1e-4, "facing over 1 is 1")
	t.ok(dist(Pearl.flop(red, -1, cfg), Pearl.flop(red, 0, cfg)) < 1e-4, "facing under 0 is 0")

	-- Which way a panel looks, from where it sits on the body.
	local half = Vector3.new(3, 2, 8)
	local side = Vector3.xAxis
	t.ok(Pearl.normal(Vector3.new(3, 0, 0), half, side):Dot(Vector3.xAxis) > 0.95, "a right door looks right")
	t.ok(Pearl.normal(Vector3.new(-3, 0, 0), half, side):Dot(-Vector3.xAxis) > 0.95, "a left door looks left")
	t.ok(Pearl.normal(Vector3.new(0, 2, 0), half, side):Dot(Vector3.yAxis) > 0.95, "a roof looks up")
	t.ok(Pearl.normal(Vector3.new(0, 0.2, -8), half, side):Dot(-Vector3.zAxis) > 0.9, "a bonnet at the nose looks along the car")
	t.ok(Pearl.normal(Vector3.new(0.05, 0.05, 0.1), half, side):Dot(side) > 0.99, "a one-piece body takes the car's side")
	t.ok(math.abs(Pearl.normal(Vector3.new(1, 1, 1), half, side).Magnitude - 1) < 1e-4, "a unit vector")

	-- The items.
	t.ok(CosmeticsConfig.byId.finish_chrome == nil, "Chrome is no longer a paint finish")
	local pearl = CosmeticsConfig.byId.finish_pearl
	t.ok(pearl ~= nil and pearl.pearl == true, "Pearl is a finish that pearls")
	t.eq(pearl.material, Enum.Material.Glass, "Pearl is a glass coat")
	t.eq(pearl.darken or 0, 0, "Pearl keeps the paint's colour face-on")
	t.eq(CaseConfig.items.finish_pearl, "legendary", "Pearl takes Chrome's place in the case")
	t.ok(CaseConfig.items.finish_chrome == nil, "the case no longer drops Chrome")
	for _, item in CosmeticsConfig.items do
		if item.pearl then
			t.eq(item.category, "finish", `{item.id}: only a finish pearls`)
		end
	end
end
