--!strict
-- The UI's motion, played from Theme.motion: nothing a screen moves has a
-- timing of its own. Every move is eased (the spec §6: "No menu motion is
-- linear"), none waits for input, and each can be cut off by the next.
-- Under Roblox's Reduce Motion a move lands at once.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Motion = {}

local infos: { [Theme.Move]: TweenInfo } = {}

function Motion.calm(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

function Motion.info(move: Theme.Move): TweenInfo
	local have = infos[move]
	if not have then
		have = TweenInfo.new(move.seconds, move.style, move.dir)
		infos[move] = have
	end
	return have
end

-- Moves `o`'s properties to `goal`. Under Reduce Motion they are set.
function Motion.play(o: Instance, move: Theme.Move, goal: { [string]: any })
	if Motion.calm() then
		for k, v in goal do
			(o :: any)[k] = v
		end
		return
	end
	TweenService:Create(o, Motion.info(move), goal):Play()
end

-- A control under a press: its UIScale dips, and comes back with a little
-- overshoot.
function Motion.press(scale: UIScale, down: boolean)
	if down then
		Motion.play(scale, Theme.motion.pressDown, { Scale = Theme.pressScale })
	else
		Motion.play(scale, Theme.motion.pressUp, { Scale = 1 })
	end
end

-- A piece arriving: from `by` reference pixels away (x, y) and clear, to
-- where it is laid out and solid. `group` is the piece's CanvasGroup if it
-- has one (it fades as one); without it only the slide plays.
function Motion.arrive(o: GuiObject, by: Vector2, delay: number?)
	if Motion.calm() then
		return
	end
	local home = o.Position
	o.Position = home + UDim2.fromOffset(by.X, by.Y)
	local function go()
		if o.Parent then
			TweenService:Create(o, Motion.info(Theme.motion.panel), { Position = home }):Play()
		end
	end
	if delay and delay > 0 then
		task.delay(delay, go)
	else
		go()
	end
end

-- A number counting from `from` to `to` (the spec: "Count, don't jump");
-- `show` is called with each value on the way and with `to` last. Returns a
-- function that stops it where it is.
function Motion.count(from: number, to: number, show: (n: number) -> ()): () -> ()
	if from == to or Motion.calm() then
		show(to)
		return function() end
	end
	local move = Theme.motion.count
	local t0 = os.clock()
	local live = true
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		if not live then
			return
		end
		local a = math.clamp((os.clock() - t0) / move.seconds, 0, 1)
		show(from + (to - from) * TweenService:GetValue(a, move.style, move.dir))
		if a >= 1 then
			live = false
			conn:Disconnect()
			show(to)
		end
	end)
	return function()
		if live then
			live = false
			conn:Disconnect()
		end
	end
end

-- "No": the piece swings side to side and settles where it was
-- (Theme.shake). Still under Reduce Motion.
function Motion.shake(o: GuiObject)
	if Motion.calm() then
		return
	end
	local c = Theme.shake
	local home = o.Position
	local t0 = os.clock()
	local id = (tonumber(o:GetAttribute("Shake")) or 0) + 1
	o:SetAttribute("Shake", id)
	task.spawn(function()
		while o.Parent and o:GetAttribute("Shake") == id do
			local a = (os.clock() - t0) / c.seconds
			if a >= 1 then
				break
			end
			local dx = math.sin(a * c.cycles * 2 * math.pi) * (1 - a) * c.px
			o.Position = home + UDim2.fromOffset(math.floor(dx + 0.5), 0)
			RunService.RenderStepped:Wait()
		end
		if o.Parent and o:GetAttribute("Shake") == id then
			o.Position = home
		end
	end)
end

return Motion
