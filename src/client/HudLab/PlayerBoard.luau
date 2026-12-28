--!strict
-- The player list on Tab (the owner, 2026-12-28: "in tab menu put player
-- name and number plate"): everyone in the server with the plate they are
-- driving on, drawn as the plate itself (Shared.PlateStyles), so it reads
-- as the back of their car. Tab opens and closes it; it hangs under the
-- cash in the same corner, shows with the HUD and goes under every screen.
--
-- A desktop's only: it stands in for Roblox's own list there, which can
-- draw a plate as nothing but words. A phone keeps Roblox's list, opened
-- from Roblox's own menu, with the plate's words in a column (the server's
-- leaderstats: PlateService).
--
-- The plate is the player attribute PlateShown (server PlateService): the
-- plate on the car they are in, or the one they would drive on.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local UI = script.Parent.Parent:WaitForChild("UI")
local Loc = require(UI:WaitForChild("Loc"))
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local PlayerBoard = {}

local KEY = Enum.KeyCode.Tab
local SHOWN = "PlateShown"

-- Reference pixels (Theme.ref.pc). `top` clears the cash (its chip is 30
-- tall in Roblox's top bar, above this gui's own top); `foot` is what the
-- speedometer takes under it.
local K = {
	width = 312, top = 12, edge = 20, foot = 250,
	head = 40, row = 50, gap = 4, pad = 8,
	face = 32, plate = 38,
	-- How far it drops in as it opens.
	drop = 10,
}

local player = Players.LocalPlayer
local gui: ScreenGui? = nil
local allowed = false -- the HUD is up (HudLab)
local open = false
local dirty = false
local built: { RBXScriptConnection } = {}

local function touch(): boolean
	return UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
end

local function row(parent: Instance, who: Player, order: number)
	local mine = who == player
	local r = Make.frame(parent, `Player_{who.UserId}`, if mine then Theme.color.panelHi else Theme.color.block, if mine then 0 else 0.35)
	r.Size = UDim2.new(1, 0, 0, K.row)
	r.LayoutOrder = order
	Make.corner(r, Theme.radius.sm)
	if mine then
		Make.stroke(r, Theme.color.gold, Theme.stroke.hair, 0.35)
	end
	local face = Make.image(r, "Face", `rbxthumb://type=AvatarHeadShot&id={who.UserId}&w=48&h=48`)
	face.AnchorPoint = Vector2.new(0, 0.5)
	face.Position = UDim2.new(0, K.pad, 0.5, 0)
	face.Size = UDim2.fromOffset(K.face, K.face)
	face.BackgroundColor3 = Theme.color.line
	face.BackgroundTransparency = 0.4
	Make.corner(face, Theme.radius.pill)
	local size = PlateStyles.sizeM(nil, "short")
	local plateW = math.floor(K.plate * size.X / size.Y)
	local name = Make.text(r, "Name", who.DisplayName, Theme.type.title, Theme.color.text)
	name.Position = UDim2.fromOffset(K.pad * 2 + K.face + 2, 0)
	name.Size = UDim2.new(1, -(K.pad * 4 + K.face + 2 + plateW), 1, 0)
	local spot = Make.frame(r, "Plate")
	spot.AnchorPoint = Vector2.new(1, 0.5)
	spot.Position = UDim2.new(1, -K.pad, 0.5, 0)
	spot.Size = UDim2.fromOffset(plateW, K.plate)
	local key = who:GetAttribute(SHOWN)
	local art = PlateStyles.draw(spot, if type(key) == "string" then key else nil, "short")
	if art then
		Make.corner(art, 3)
	end
end

-- Takes the list down. Returns how far down it was scrolled.
local function clear(): Vector2
	for _, c in built do
		c:Disconnect()
	end
	table.clear(built)
	local g = gui
	local old = g and g:FindFirstChild("Board")
	local rows = old and old:FindFirstChild("Rows")
	local at = if rows and rows:IsA("ScrollingFrame") then rows.CanvasPosition else Vector2.zero
	if old then
		old:Destroy()
	end
	return at
end

local build: (arrive: boolean) -> ()
-- Any number of changes in a frame draw it once.
local function redraw()
	if dirty or not open then
		return
	end
	dirty = true
	task.defer(function()
		dirty = false
		build(false)
	end)
end

function build(arrive: boolean)
	local at = clear()
	local g = gui
	if not g or not open or not allowed then
		return
	end
	local s, room = Theme.fit(false, g.AbsoluteSize)
	local list = Players:GetPlayers()
	-- You first, then by name.
	table.sort(list, function(a, b)
		if (a == player) ~= (b == player) then
			return a == player
		end
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)
	local rows = #list * K.row + (#list - 1) * K.gap
	local rowsShown = math.min(rows, math.max(K.row, room.Y - K.top - K.foot - K.head))
	local board = Make.frame(g, "Board", Theme.color.ground, Theme.alpha.panel)
	board.AnchorPoint = Vector2.new(1, 0)
	board.Size = UDim2.fromOffset(K.width, K.head + rowsShown + K.pad)
	Make.scale(board).Scale = s
	Make.corner(board, Theme.radius.md)
	Make.stroke(board, Theme.color.line, Theme.stroke.hair, 0.4)
	local rest = UDim2.new(1, -math.floor(K.edge * s), 0, math.floor(K.top * s))
	board.Position = rest
	local en, ar = Loc.both("players.title")
	local title = Make.text(board, "Title", en, Theme.type.title)
	title.Position = UDim2.fromOffset(K.pad + 4, 0)
	title.Size = UDim2.new(0.5, 0, 0, K.head)
	local arabic = Make.text(board, "Arabic", ar, Theme.type.arabic, Theme.color.textDim)
	arabic.AnchorPoint = Vector2.new(1, 0)
	arabic.Position = UDim2.new(1, -(K.pad + 4), 0, 0)
	arabic.Size = UDim2.new(0.5, 0, 0, K.head)
	arabic.TextXAlignment = Enum.TextXAlignment.Right
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Rows"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(K.pad, K.head)
	scroll.Size = UDim2.new(1, -2 * K.pad, 0, rowsShown)
	scroll.CanvasSize = UDim2.fromOffset(0, rows)
	scroll.ScrollingEnabled = rows > rowsShown
	scroll.ScrollBarThickness = if rows > rowsShown then 3 else 0
	scroll.ScrollBarImageColor3 = Theme.color.gold
	-- The outline of your own row is drawn outside it: not clipped.
	scroll.ClipsDescendants = rows > rowsShown
	scroll.Parent = board
	Make.list(scroll, true, K.gap)
	scroll.CanvasPosition = at -- (somebody's new plate must not throw it back to the top)
	for i, who in list do
		row(scroll, who, i)
		table.insert(built, who:GetAttributeChangedSignal(SHOWN):Connect(redraw))
		table.insert(built, who:GetPropertyChangedSignal("DisplayName"):Connect(redraw))
	end
	if arrive then
		board.Position = rest - UDim2.fromOffset(0, K.drop)
		Motion.play(board, Theme.motion.panel, { Position = rest })
	end
end

local function set(on: boolean)
	open = on
	build(on)
end

-- With the HUD (HudLab: nothing covering the screen, CLEAR UI off).
function PlayerBoard.setShown(on: boolean)
	if allowed == on then
		return
	end
	allowed = on
	build(false)
end

-- Roblox's own list: a phone's; off on a desktop, where Tab is this one's.
-- Its screen's corner also takes clicks while it is on (GaragePanel).
local function native()
	local want = touch()
	task.spawn(function()
		for _ = 1, 10 do
			if pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, want) then
				return
			end
			task.wait(0.5)
		end
	end)
	if want and open then
		set(false)
	end
end

function PlayerBoard.start()
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaPlayers"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false -- under Roblox's top bar, the cash's row
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.DisplayOrder = 6 -- the HUD's, under every screen
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(redraw)
	Players.PlayerAdded:Connect(redraw)
	Players.PlayerRemoving:Connect(function()
		task.defer(redraw)
	end)
	Loc.changed(redraw)
	native()
	if RunService:IsStudio() then
		player:GetAttributeChangedSignal("ForceTouch"):Connect(native)
	end
	UserInputService.InputBegan:Connect(function(io: InputObject)
		-- Tab reaches here marked as Roblox's own whichever list is on, so
		-- it is typing that is asked for, not the mark.
		if io.KeyCode == KEY and allowed and not touch() and not UserInputService:GetFocusedTextBox() then
			set(not open)
		end
	end)
end

return PlayerBoard
