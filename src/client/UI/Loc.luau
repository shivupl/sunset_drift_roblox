--!strict
-- Every word a rebuilt screen shows comes through here (the brief,
-- 2026-11-11: "All strings through a LocalizationTable; full RTL mirroring
-- for Arabic"). The table is ReplicatedStorage.Shared.UI.Strings, a
-- LocalizationTable Rojo builds from src/shared/UI/Strings.csv: a key, the
-- English, the Arabic. Arabic entries not yet read by a native Gulf speaker
-- carry UNREVIEWED in their Context column (ref/garage-store-
-- presentation.md §11.1: the owner does not read Arabic).
--
-- The player's language is Roblox's; in Studio the LocalPlayer attribute
-- ForceLocale ("ar", "en") overrides it, to see the mirror without changing
-- the account's language.
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Loc = {}

local STRINGS_NAME = "Strings"
local FORCE_ATTRIBUTE = "ForceLocale"

local translators: { [string]: Translator } = {}

local function strings(): LocalizationTable?
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local ui = shared and shared:FindFirstChild("UI")
	local t = ui and ui:FindFirstChild(STRINGS_NAME)
	return if t and t:IsA("LocalizationTable") then t else nil
end

local function translator(locale: string): Translator?
	local have = translators[locale]
	if have then
		return have
	end
	local t = strings()
	if not t then
		return nil
	end
	local ok, tr = pcall(function(): Translator
		return t:GetTranslator(locale)
	end)
	if ok and tr then
		translators[locale] = tr
		return tr
	end
	return nil
end

-- The language the screens are in: "ar", "en", ...
function Loc.locale(): string
	local forced = Players.LocalPlayer:GetAttribute(FORCE_ATTRIBUTE)
	if type(forced) == "string" and forced ~= "" and RunService:IsStudio() then
		return forced
	end
	local id = LocalizationService.RobloxLocaleId
	return string.lower(string.sub(id, 1, 2))
end

-- Right to left: the layout mirrors (the rail, the action and the back
-- button change sides; the car, the camera and numbers do not).
function Loc.rtl(): boolean
	return Loc.locale() == "ar"
end

local function inLocale(locale: string, key: string, args: { [string]: any }?): string?
	local tr = translator(locale)
	if not tr then
		return nil
	end
	local ok, text = pcall(function(): string
		return tr:FormatByKey(key, args)
	end)
	return if ok and text ~= "" then text else nil
end

-- The words for `key` in the player's language, `{name}` places filled from
-- `args`. A key the table lacks comes back as `fallback` (or the key), so a
-- missing entry shows on screen instead of breaking it.
function Loc.t(key: string, args: { [string]: any }?, fallback: string?): string
	return inLocale(Loc.locale(), key, args) or inLocale("en", key, args) or fallback or key
end

-- The English and the Arabic of `key`, for a title set in both (UI_SYSTEM.md
-- "Arabic with English": the place names are bilingual whatever the
-- language).
function Loc.both(key: string): (string, string)
	return inLocale("en", key, nil) or key, inLocale("ar", key, nil) or ""
end

-- `f` runs when the language changes (Studio's ForceLocale).
function Loc.changed(f: () -> ()): RBXScriptConnection
	return Players.LocalPlayer:GetAttributeChangedSignal(FORCE_ATTRIBUTE):Connect(f)
end

return Loc
