--!strict
-- What is loaded ahead (PreloadConfig, client Ahead) and the mesh fetch
-- under it (BodyBuilder): nothing may hold a black screen for long, and a
-- mesh that will not come must neither hang a car nor stay lost.
local Shared = script.Parent.Parent
local PreloadConfig = require(Shared.PreloadConfig)
local BodyBuilder = require(Shared.BodyBuilder)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	t.ok(PreloadConfig.settleSeconds <= 3, "the black waits for the last pictures 3 s at the most")
	t.ok(PreloadConfig.stallSeconds < PreloadConfig.settleSeconds, "a stall ends before the wait does")
	t.ok(PreloadConfig.viewMeshSeconds <= 10, "a view waits for meshes 10 s at the most")
	t.ok(PreloadConfig.warmSeconds <= PreloadConfig.settleSeconds, "a car picked is up as soon as a visit would be")
	t.ok(PreloadConfig.firstWaitSeconds < PreloadConfig.waitSeconds, "the first taps are held back less")
	t.ok(PreloadConfig.meshesAtOnce >= 1 and PreloadConfig.picturesAtOnce >= 1, "something is fetched")
	t.ok(PreloadConfig.warmAgainSeconds < 60, "drawn again before the engine lets it go")

	-- A car of generated pieces only asks for no uploaded mesh.
	local bare: any = { body = { pieces = { { mesh = "None/None", sizeM = { 1, 1, 1 }, offsetM = { 0, 0, 0 } } }, wheelPieces = {} } }
	t.ok(BodyBuilder.fetched(bare), "no uploaded mesh: nothing to fetch")
	local began = os.clock()
	t.ok(BodyBuilder.fetch(bare, 4, function()
		return false
	end), "no uploaded mesh: fetched at once, even while held")
	t.ok(os.clock() - began < 0.5, "no uploaded mesh: no wait")
end
