--!strict
-- The MODS page's own controls (ModsPlain): its letters, a word that shrinks to
-- its room, a bare button, and Both / Front / Rear over the stance's sliders.
-- The owner, 2026-12-27: "no need to follow the rest of the UI so closely. make
-- sure its just presented as cleanly as possible", so one upright face, sentence
-- case, and words that can be tapped are never faint. (The looks BOARD and DOCK,
-- which had more of these, went the same day: "just finalize to panel 3/3".)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsForm = {}

ModsForm.color = {
	sheet = Color3.fromHex("#16111D"),
	ink = Theme.color.text,
	dark = Color3.fromHex("#16111D"), -- words on cream
}
ModsForm.font = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
-- How see-through: the sheet, a track, words that are not picked.
ModsForm.alpha = { sheet = 0.03, track = 0.88, quiet = 0.12 }
-- A track, drawing pixels: its corner, its words, its height.
local S = { corner = 10, text = 15, control = 36 }
local C, A = ModsForm.color, ModsForm.alpha

function ModsForm.text(parent: Instance, name: string, text: string, size: number): TextLabel
	return Make.text(parent, name, text, { font = ModsForm.font, size = size }, C.ink)
end

-- As large as `size`, smaller (over two lines too, with TextWrapped) down to
-- `least` where its room is short. A UITextSizeConstraint is in the screen's
-- pixels whatever UIScale it is under (measured 2026-12-27: 15 at 0.86 and at
-- 1.15), so the garage's scale goes into it, or a big window has small words in
-- big boxes. Under 1 (a phone) it stays out: the words keep their size there.
function ModsForm.fit(t: TextLabel, size: number, least: number)
	local k = 1
	local at: Instance? = t.Parent
	while at do
		local scale = at:FindFirstChildOfClass("UIScale")
		k *= if scale then scale.Scale else 1
		at = at.Parent
	end
	t.TextTruncate = Enum.TextTruncate.None
	t.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize = math.floor(size * math.max(k, 1) + 0.5), least
	cap.Parent = t
end

function ModsForm.button(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = C.ink
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Parent = parent
	return b
end

-- Both, Front, Rear: the end of the car the stance's sliders are for
-- (ModsStance.at). Words on one track, the thumb under the picked one. `h`: how
-- high it is.
export type Ends = { h: number, paint: () -> () }
function ModsForm.ends(parent: Instance, ctx: Types.Ctx, w: number, changed: () -> ()): Ends
	local options = ModsStance.ends
	local root = Make.frame(parent, "Ends", C.ink, A.track)
	root.Size = UDim2.fromOffset(w, S.control)
	Make.corner(root, S.corner)
	local inset = 3
	local each, tall = (w - 2 * inset) / #options, S.control - 2 * inset
	local function at(i: number): UDim2
		return UDim2.fromOffset(inset + (i - 1) * each, inset)
	end
	local thumb = Make.frame(root, "Thumb", C.ink, 0)
	thumb.Size = UDim2.fromOffset(each, tall)
	Make.corner(thumb, S.corner - inset + 1)
	local labels: { TextLabel } = {}
	local shown: number? = nil
	for i, o in options do
		local b = ModsForm.button(root, "Option_" .. o.id)
		b.Position = at(i)
		b.Size = UDim2.fromOffset(each, tall)
		b.ZIndex = 2
		local label = ModsForm.text(b, "Label", o.name, S.text)
		label.Size = UDim2.new(1, -6, 1, 0)
		label.Position = UDim2.fromOffset(3, 0)
		label.TextXAlignment = Enum.TextXAlignment.Center
		ModsForm.fit(label, S.text, 10)
		labels[i] = label
		ctx.tap(b, nil, function()
			ModsStance.at = o.id
			changed()
		end)
		Hover.watch(b, function(over: boolean)
			if shown ~= i then
				label.TextTransparency = if over then 0 else A.quiet
			end
		end)
	end
	return {
		h = S.control,
		paint = function()
			for i, o in options do
				local on = o.id == ModsStance.at
				labels[i].TextColor3 = if on then C.dark else C.ink
				labels[i].TextTransparency = if on then 0 else A.quiet
				if on and shown ~= i then
					if shown then
						Motion.play(thumb, Theme.motion.panel, { Position = at(i) })
					else
						thumb.Position = at(i)
					end
					shown = i
				end
			end
		end,
	}
end

return ModsForm
