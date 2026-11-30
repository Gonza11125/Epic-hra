-- ============================================================
--  DataService – bezpečné ukládání postupu hráče (DataStore)
--  * načtení s opakováním, při selhání hráče raději vyhodí,
--    než aby mu přepsal uložený postup prázdnými daty
--  * autosave každou minutu, uložení při odchodu i vypnutí serveru
-- ============================================================

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local DataService = {}

local DEFAULT = {
	Version = 1,
	Coins = 0,
	TotalCoins = 0,
	Rebirths = 0,
	Level = 1,
	XP = 0,
	MaxZone = 1,
	Pets = {},
	NextPetId = 1,
	Discovered = {},
	Hatched = 0,
	Upgrades = { Magnet = 0, Speed = 0, Value = 0 },
	Daily = { Last = 0, Streak = 0 },
	Settings = { Music = true, Sounds = true, LowGraphics = false, HidePlayers = false, HidePets = false },
	Purchases = {},
	PlayTime = 0,
}

local profiles = {}   -- [player] = data
local canSave = {}    -- [player] = true pokud se data korektně načetla
local store = nil

local ok = pcall(function()
	store = DataStoreService:GetDataStore(Config.DataStoreKey)
end)
if not ok then
	warn("[DataService] DataStore nedostupný – ve Studiu zapni Game Settings > Security > Enable Studio Access to API Services")
end

local function deepCopy(t)
	if type(t) ~= "table" then return t end
	local c = {}
	for k, v in pairs(t) do c[k] = deepCopy(v) end
	return c
end

local function reconcile(data, template)
	for k, v in pairs(template) do
		if data[k] == nil then
			data[k] = deepCopy(v)
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil then
			reconcile(data[k], v)
		end
	end
	return data
end

local function keyFor(player)
	return "Player_" .. player.UserId
end

function DataService.Load(player)
	local data, loaded = nil, false
	if store then
		local attempts = RunService:IsStudio() and 1 or 4
		for attempt = 1, attempts do
			local success, result = pcall(function()
				return store:GetAsync(keyFor(player))
			end)
			if success then
				data = result
				loaded = true
				break
			end
			warn("[DataService] Načtení selhalo (" .. attempt .. "): " .. tostring(result))
			if attempt < attempts then task.wait(attempt) end
		end
	end

	if not loaded and not RunService:IsStudio() then
		player:Kick("Nepodařilo se načíst tvůj postup. Zkus se připojit znovu za chvíli.")
		return nil
	end

	if type(data) ~= "table" then
		data = deepCopy(DEFAULT)
	end
	reconcile(data, DEFAULT)

	if not player.Parent then return nil end
	profiles[player] = data
	canSave[player] = loaded
	return data
end

function DataService.Get(player)
	return profiles[player]
end

function DataService.Save(player)
	local data = profiles[player]
	if not data or not canSave[player] or not store then
		return false
	end
	local success, err = pcall(function()
		store:UpdateAsync(keyFor(player), function()
			return data
		end)
	end)
	if not success then
		warn("[DataService] Uložení selhalo: " .. tostring(err))
	end
	return success
end

function DataService.Release(player)
	DataService.Save(player)
	profiles[player] = nil
	canSave[player] = nil
end

function DataService.Start()
	task.spawn(function()
		while true do
			task.wait(60)
			for _, player in ipairs(Players:GetPlayers()) do
				task.spawn(DataService.Save, player)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for _, player in ipairs(Players:GetPlayers()) do
			pending = pending + 1
			task.spawn(function()
				DataService.Save(player)
				pending = pending - 1
			end)
		end
		local start = os.clock()
		while pending > 0 and os.clock() - start < 25 do
			task.wait()
		end
	end)
end

return DataService
