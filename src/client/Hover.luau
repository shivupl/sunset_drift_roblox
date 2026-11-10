--!strict
-- Hover: what answers the pointer on a PC (ui-polish, 2026-11-09; the
-- owner: "mobile is a good place but PC needs some work still"). The whole
-- UI was drawn for a thumb: a press sank a button, and nothing said a
-- thing could be pressed before that. A mouse rests on things first, so on
-- a PC every pressable lifts a step under it (its glass lighter, its edge
-- brighter); each piece paints its own lift (Kit, Parts, TopBar).
--
-- One watcher for all of them rather than each piece's MouseEnter and
-- MouseLeave: those miss a list scrolled under a still pointer (the wheel)
-- and a leave when the piece is destroyed or covered, which left cards lit.
-- A few times a second it asks what is under the pointer and tells the
-- topmost watched piece it is over, and the one before it that it is not.
--   * A touch screen has no pointer: nothing is ever over (Hover.live).
--   * Anything marked with the attribute HoverBlock (a confirm sheet's
--     dim) hides what is under it from the pointer.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Hover = {}

-- The attribute that hides what is under a piece from the pointer.
Hover.BLOCK = "HoverBlock"
-- Seconds between looks while the pointer rests (a list may scroll under
-- it); a moving pointer is looked under every frame it moves.
local REST_SECONDS = 0.12

type Target = { fn: (over: boolean) -> () }

local targets: { [GuiObject]: Target } = {}
local count = 0
local over: GuiObject? = nil
local conn: RBXScriptConnection? = nil
local lastAt = Vector2.new(-1, -1)
local lastLook = 0

-- A pointer to answer: a mouse, on a screen that is not being drawn for
-- touch (a phone, or Studio's ForceTouch).
function Hover.live(): boolean
	if not UserInputService.MouseEnabled then
		return false
	end
	return not (UserInputService.TouchEnabled or Players.LocalPlayer:GetAttribute("ForceTouch") == true)
end

local function set(to: GuiObject?)
	local was = over
	if was == to then
		return
	end
	over = to
	if was then
		local t = targets[was]
		if t then
			task.spawn(t.fn, false)
		end
	end
	if to then
		local t = targets[to]
		if t then
			task.spawn(t.fn, true)
		end
	end
end

-- Whether `o` shows at `at`: GetGuiObjectsAtPosition also returns what a
-- clipping ancestor hides there (a card scrolled out of its list's window
-- but still under the pointer, behind the button the pointer is really
-- on), so each clipping ancestor must hold the point too.
local function showsAt(o: GuiObject, at: Vector2): boolean
	local p = o.Parent
	while p and p:IsA("GuiObject") do
		if p.ClipsDescendants then
			local a, sz = p.AbsolutePosition, p.AbsoluteSize
			if at.X < a.X or at.Y < a.Y or at.X > a.X + sz.X or at.Y > a.Y + sz.Y then
				return false
			end
		end
		p = p.Parent
	end
	return true
end

local function under(at: Vector2): GuiObject?
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return nil
	end
	local ok, found = pcall(function()
		return pg:GetGuiObjectsAtPosition(at.X, at.Y)
	end)
	if not ok or not found then
		return nil
	end
	for _, o in found do
		if targets[o] and showsAt(o, at) then
			return o
		end
		if o:GetAttribute(Hover.BLOCK) == true then
			return nil
		end
	end
	return nil
end

local function look()
	if not Hover.live() then
		set(nil)
		return
	end
	-- GetGuiObjectsAtPosition counts from under Roblox's top bar, the
	-- mouse's location from the screen's top.
	local at = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
	local now = os.clock()
	if at == lastAt and now - lastLook < REST_SECONDS then
		return
	end
	lastAt, lastLook = at, now
	set(under(at))
end

local function stop()
	local c = conn
	if c then
		c:Disconnect()
		conn = nil
	end
	set(nil)
end

-- `fn(true)` when the pointer comes over `gui` (and nothing watched is
-- over it), `fn(false)` when it leaves. Forgotten when `gui` is destroyed.
function Hover.watch(gui: GuiObject, fn: (over: boolean) -> ())
	if targets[gui] then
		targets[gui].fn = fn
		return
	end
	targets[gui] = { fn = fn }
	count += 1
	gui.Destroying:Once(function()
		if targets[gui] then
			targets[gui] = nil
			count -= 1
		end
		if over == gui then
			over = nil
		end
		if count <= 0 then
			stop()
		end
	end)
	if not conn then
		conn = RunService.Heartbeat:Connect(look)
	end
end

-- The piece under the pointer now, if it is watched.
function Hover.over(): GuiObject?
	return over
end

return Hover
