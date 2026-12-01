-- ============================================================
--  MEGA COIN SIMULATOR – hlavní nastavení hry
--  Všechno, co chceš ladit (ceny, šance, ID gamepassů), je tady.
-- ============================================================

local Config = {}

Config.GameName = "MEGA COIN SIMULATOR"

-- Klíč DataStore. Když ho změníš, všichni hráči začnou od nuly.
Config.DataStoreKey = "MegaCoinSim_v1"

-- ------------------------------------------------------------
--  MONETIZACE
--  1) Na create.roblox.com -> tvoje hra -> Monetization vytvoř
--     Passes a Developer Products.
--  2) Sem vlož jejich ID (číslo z URL). Dokud je ID 0, tlačítko
--     v obchodě jen ukáže upozornění.
-- ------------------------------------------------------------
Config.GamePasses = {
	{ Key = "DoubleCoins", Id = 0, Name = "2x Coins",      Emoji = "💰", Price = 149, Color = Color3.fromRGB(255, 196, 40),  Desc = "Every coin is worth double. Forever." },
	{ Key = "VIP",         Id = 0, Name = "VIP",           Emoji = "👑", Price = 299, Color = Color3.fromRGB(255, 120, 40),  Desc = "x1.5 coins, +2 pet slots and VIP tag." },
	{ Key = "Lucky",       Id = 0, Name = "Lucky Eggs",    Emoji = "🍀", Price = 199, Color = Color3.fromRGB(80, 220, 90),   Desc = "x2 chance for Rare pets and better." },
	{ Key = "Magnet",      Id = 0, Name = "Super Magnet",  Emoji = "🧲", Price = 99,  Color = Color3.fromRGB(255, 80, 90),   Desc = "x2.5 coin pickup range." },
	{ Key = "PetSlots",    Id = 0, Name = "+3 Pet Equips", Emoji = "🐾", Price = 179, Color = Color3.fromRGB(170, 100, 255), Desc = "Equip 3 more pets at once." },
}

Config.Products = {
	{ Key = "CoinsSmall",  Id = 0, Name = "Bag of Coins",   Emoji = "💰", Price = 25,  Minutes = 5,  Color = Color3.fromRGB(255, 200, 50) },
	{ Key = "CoinsMedium", Id = 0, Name = "Chest of Coins", Emoji = "🧰", Price = 99,  Minutes = 25, Color = Color3.fromRGB(255, 160, 40) },
	{ Key = "CoinsLarge",  Id = 0, Name = "Vault of Coins", Emoji = "🏦", Price = 299, Minutes = 90, Color = Color3.fromRGB(255, 110, 60) },
	{ Key = "SkipRebirth", Id = 0, Name = "Skip Rebirth",   Emoji = "⏩", Price = 49,  Color = Color3.fromRGB(170, 90, 255) },
}

-- Ve Studiu (Play Test) se budeš tvářit, že vlastníš všechny gamepassy.
Config.StudioOwnsAllPasses = false

-- ------------------------------------------------------------
--  RARITY
-- ------------------------------------------------------------
Config.RarityOrder = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
Config.Rarities = {
	Common    = { Color = Color3.fromRGB(190, 198, 210), Dark = Color3.fromRGB(96, 104, 120) },
	Uncommon  = { Color = Color3.fromRGB(96, 226, 90),   Dark = Color3.fromRGB(30, 120, 40) },
	Rare      = { Color = Color3.fromRGB(70, 170, 255),  Dark = Color3.fromRGB(20, 80, 170) },
	Epic      = { Color = Color3.fromRGB(190, 90, 255),  Dark = Color3.fromRGB(96, 30, 160) },
	Legendary = { Color = Color3.fromRGB(255, 200, 40),  Dark = Color3.fromRGB(190, 110, 0) },
	Mythic    = { Color = Color3.fromRGB(255, 70, 120),  Dark = Color3.fromRGB(150, 10, 60) },
	Secret    = { Color = Color3.fromRGB(40, 40, 52),    Dark = Color3.fromRGB(0, 0, 0) },
}
Config.LuckyRarities = { Rare = true, Epic = true, Legendary = true, Mythic = true, Secret = true }

-- ------------------------------------------------------------
--  MAZLÍČCI (Bonus = kolik přidají k násobiči mincí)
-- ------------------------------------------------------------
Config.Pets = {
	Doggy      = { Emoji = "🐶", Rarity = "Common",    Bonus = 0.25 },
	Kitty      = { Emoji = "🐱", Rarity = "Common",    Bonus = 0.35 },
	Bunny      = { Emoji = "🐰", Rarity = "Uncommon",  Bonus = 0.7 },
	Foxy       = { Emoji = "🦊", Rarity = "Rare",      Bonus = 1.5 },
	Unicorn    = { Emoji = "🦄", Rarity = "Legendary", Bonus = 5 },

	Lizard     = { Emoji = "🦎", Rarity = "Common",    Bonus = 2 },
	Camel      = { Emoji = "🐪", Rarity = "Uncommon",  Bonus = 3.5 },
	Scorpion   = { Emoji = "🦂", Rarity = "Rare",      Bonus = 7 },
	Cobra      = { Emoji = "🐍", Rarity = "Epic",      Bonus = 14 },
	SandDragon = { Emoji = "🐲", Rarity = "Legendary", Bonus = 35 },

	Penguin    = { Emoji = "🐧", Rarity = "Common",    Bonus = 15 },
	Owl        = { Emoji = "🦉", Rarity = "Uncommon",  Bonus = 28 },
	IceWolf    = { Emoji = "🐺", Rarity = "Rare",      Bonus = 50 },
	Shark      = { Emoji = "🦈", Rarity = "Epic",      Bonus = 100 },
	FrostDragon= { Emoji = "🐉", Rarity = "Mythic",    Bonus = 300 },

	Alien      = { Emoji = "👽", Rarity = "Rare",      Bonus = 160 },
	Robot      = { Emoji = "🤖", Rarity = "Epic",      Bonus = 320 },
	Octo       = { Emoji = "🐙", Rarity = "Legendary", Bonus = 750 },
	Ghost      = { Emoji = "👻", Rarity = "Mythic",    Bonus = 2000 },
	CosmicKing = { Emoji = "👑", Rarity = "Secret",    Bonus = 12000 },
}

-- ------------------------------------------------------------
--  ZÓNY A VAJÍČKA
-- ------------------------------------------------------------
Config.ZoneLength = 180
Config.ZoneWidth = 160

Config.Zones = {
	{
		Name = "Sunny Meadow", Emoji = "🌻", Price = 0, CoinValue = 5,
		Ground = Color3.fromRGB(72, 178, 52), Material = Enum.Material.Grass, Accent = Color3.fromRGB(255, 196, 20),
		Terrain = Enum.Material.Grass, Patch = Enum.Material.LeafyGrass, PatchColor = Color3.fromRGB(52, 148, 40),
		Path = Enum.Material.Cobblestone, PathColor = Color3.fromRGB(150, 138, 124),
		Shore = Enum.Material.Sand, Cliff = Enum.Material.Rock, CliffColor = Color3.fromRGB(118, 104, 92),
		Pickup = "Coin",
		Egg = { Name = "Basic Egg", Price = 100, Color = Color3.fromRGB(255, 236, 180),
			Pets = { { "Doggy", 50 }, { "Kitty", 30 }, { "Bunny", 15 }, { "Foxy", 4.5 }, { "Unicorn", 0.5 } } },
	},
	{
		Name = "Golden Desert", Emoji = "🏜️", Price = 2500, CoinValue = 40,
		Ground = Color3.fromRGB(240, 190, 92), Material = Enum.Material.Sand, Accent = Color3.fromRGB(255, 120, 20),
		Terrain = Enum.Material.Sand, Patch = Enum.Material.Sand, PatchColor = Color3.fromRGB(240, 190, 92),
		Path = Enum.Material.Limestone, PathColor = Color3.fromRGB(226, 186, 130),
		Shore = Enum.Material.Sand, Cliff = Enum.Material.Sandstone, CliffColor = Color3.fromRGB(200, 120, 64),
		Pickup = "Coin",
		Egg = { Name = "Desert Egg", Price = 2500, Color = Color3.fromRGB(255, 150, 40),
			Pets = { { "Lizard", 50 }, { "Camel", 30 }, { "Scorpion", 15 }, { "Cobra", 4.6 }, { "SandDragon", 0.4 } } },
	},
	{
		Name = "Crystal Caves", Emoji = "💎", Price = 75000, CoinValue = 300,
		Ground = Color3.fromRGB(56, 66, 118), Material = Enum.Material.Slate, Accent = Color3.fromRGB(20, 200, 255),
		Terrain = Enum.Material.Slate, Patch = Enum.Material.Glacier, PatchColor = Color3.fromRGB(100, 196, 255),
		Path = Enum.Material.Glacier, PathColor = Color3.fromRGB(100, 196, 255),
		Shore = Enum.Material.Rock, Cliff = Enum.Material.Rock, CliffColor = Color3.fromRGB(118, 104, 92),
		Pickup = "Gem",
		Egg = { Name = "Crystal Egg", Price = 50000, Color = Color3.fromRGB(40, 190, 255),
			Pets = { { "Penguin", 50 }, { "Owl", 30 }, { "IceWolf", 15 }, { "Shark", 4.8 }, { "FrostDragon", 0.2 } } },
	},
	{
		Name = "Galaxy Island", Emoji = "🌌", Price = 3000000, CoinValue = 2500,
		Ground = Color3.fromRGB(78, 42, 128), Material = Enum.Material.Basalt, Accent = Color3.fromRGB(210, 60, 255),
		Terrain = Enum.Material.Basalt, Patch = Enum.Material.Asphalt, PatchColor = Color3.fromRGB(40, 36, 96),
		Path = Enum.Material.Pavement, PathColor = Color3.fromRGB(48, 56, 120),
		Shore = Enum.Material.Basalt, Cliff = Enum.Material.Basalt, CliffColor = Color3.fromRGB(78, 42, 128),
		Pickup = "Star",
		Egg = { Name = "Galaxy Egg", Price = 1500000, Color = Color3.fromRGB(170, 70, 255),
			Pets = { { "Alien", 55 }, { "Robot", 30 }, { "Octo", 12 }, { "Ghost", 2.99 }, { "CosmicKing", 0.01 } } },
	},
}

Config.CoinsPerZone = 45        -- kolik mincí leží naráz v jedné zóně
Config.ChestChance = 0.06       -- šance, že místo mince spadne truhla
Config.ChestMultiplier = 12

-- ------------------------------------------------------------
--  VYLEPŠENÍ ZA MINCE
-- ------------------------------------------------------------
Config.Upgrades = {
	{ Key = "Magnet", Name = "Magnet Range", Emoji = "🧲", Max = 10, BaseCost = 150, Growth = 2.2, Color = Color3.fromRGB(255, 80, 90) },
	{ Key = "Speed",  Name = "Walk Speed",   Emoji = "👟", Max = 10, BaseCost = 200, Growth = 2.3, Color = Color3.fromRGB(70, 170, 255) },
	{ Key = "Value",  Name = "Coin Value",   Emoji = "💰", Max = 20, BaseCost = 500, Growth = 2.5, Color = Color3.fromRGB(255, 196, 40) },
}

function Config.UpgradeCost(key, level)
	for _, u in ipairs(Config.Upgrades) do
		if u.Key == key then
			return math.floor(u.BaseCost * (u.Growth ^ level))
		end
	end
	return math.huge
end

function Config.MagnetRange(level, hasPass)
	local r = 7 + 2.5 * level
	if hasPass then r = r * 2.5 end
	return r
end

function Config.WalkSpeed(level)
	return 18 + 2 * level
end

function Config.ValueMultiplier(level)
	return 1 + 0.25 * level
end

-- ------------------------------------------------------------
--  REBIRTH, LEVEL, DENNÍ ODMĚNY
-- ------------------------------------------------------------
function Config.RebirthCost(rebirths)
	return math.floor(100000 * (5 ^ rebirths))
end

function Config.RebirthMultiplier(rebirths)
	return 1 + 0.5 * rebirths
end

function Config.XPForLevel(level)
	return math.floor(25 * (level ^ 1.4))
end

Config.BaseEquipSlots = 3
Config.MaxPets = 60

Config.DailyRewards = { 1, 2, 3, 5, 8, 12, 20 } -- násobek „pár minut sbírání“

-- Odhad výdělku za X minut – podle toho se počítají balíčky mincí a denní odměny.
function Config.EstimateEarnings(maxZone, multiplier, minutes)
	local zone = Config.Zones[maxZone] or Config.Zones[1]
	return math.max(250, math.floor(zone.CoinValue * multiplier * 2.5 * 60 * minutes))
end

-- ------------------------------------------------------------
--  ZVUKY A HUDBA (vlastní ID nahraj na create.roblox.com)
-- ------------------------------------------------------------
Config.Sounds = {
	Click   = "rbxasset://sounds/electronicpingshort.wav",
	Coin    = "rbxasset://sounds/electronicpingshort.wav",
	Hatch   = "rbxasset://sounds/swoosh.wav",
	Success = "rbxasset://sounds/electronicpingshort.wav",
}
Config.MusicId = "" -- např. "rbxassetid://1234567890"

return Config
