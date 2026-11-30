-- ============================================================
--  MEGA COIN SIMULATOR – serverová logika
--  Všechno důležité (mince, vajíčka, rebirth, nákupy) počítá
--  server, takže to hráči nemůžou jednoduše podvádět.
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local DataService = require(script.Parent.DataService)
local World = require(script.Parent.World)

-- ------------------------------------------------------------
--  Remotes
-- ------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local StateEvent = Instance.new("RemoteEvent")
StateEvent.Name = "State"
StateEvent.Parent = remotes
local FxEvent = Instance.new("RemoteEvent")
FxEvent.Name = "Fx"
FxEvent.Parent = remotes
local RequestFn = Instance.new("RemoteFunction")
RequestFn.Name = "Request"
RequestFn.Parent = remotes

local spawnLocation = World.Build()
DataService.Start()
remotes.Parent = ReplicatedStorage -- až po postavení světa, klient na to čeká

local passes = {}        -- [player] = { Key = true }
local friendBoost = {}   -- [player] = 0..0.5
local dirty = {}         -- [player] = true
local cooldowns = {}     -- [player] = { action = time }
local rateTokens = {}    -- [player] = počet požadavků
local coinRng = Random.new()

local passById, productById = {}, {}
for _, p in ipairs(Config.GamePasses) do
	if p.Id ~= 0 then passById[p.Id] = p end
end
for _, p in ipairs(Config.Products) do
	if p.Id ~= 0 then productById[p.Id] = p end
end

-- ------------------------------------------------------------
--  Výpočty
-- ------------------------------------------------------------
local function hasPass(player, key)
	return passes[player] ~= nil and passes[player][key] == true
end

local function getStats(player, data)
	local petMult = 1
	local equipped = 0
	for _, pet in ipairs(data.Pets) do
		if pet.Equipped then
			local def = Config.Pets[pet.Name]
			if def then
				petMult = petMult + def.Bonus
				equipped = equipped + 1
			end
		end
	end
	local rebirthMult = Config.RebirthMultiplier(data.Rebirths)
	local valueMult = Config.ValueMultiplier(data.Upgrades.Value)
	local passMult = 1
	if hasPass(player, "DoubleCoins") then passMult = passMult * 2 end
	if hasPass(player, "VIP") then passMult = passMult * 1.5 end
	local friend = 1 + (friendBoost[player] or 0)

	local slots = Config.BaseEquipSlots
	if hasPass(player, "VIP") then slots = slots + 2 end
	if hasPass(player, "PetSlots") then slots = slots + 3 end

	return {
		PetMult = petMult,
		RebirthMult = rebirthMult,
		ValueMult = valueMult,
		PassMult = passMult,
		FriendBoost = friendBoost[player] or 0,
		Total = petMult * rebirthMult * valueMult * passMult * friend,
		EquipSlots = slots,
		Equipped = equipped,
		Magnet = Config.MagnetRange(data.Upgrades.Magnet, hasPass(player, "Magnet")),
		RebirthCost = Config.RebirthCost(data.Rebirths),
		NextRebirthMult = Config.RebirthMultiplier(data.Rebirths + 1),
		XPNeeded = Config.XPForLevel(data.Level),
	}
end

local function markDirty(player)
	dirty[player] = true
end

local function notify(player, text, kind)
	FxEvent:FireClient(player, "Notify", { Text = text, Kind = kind or "info" })
end

local function updateLeaderstats(player, data)
	local ls = player:FindFirstChild("leaderstats")
	if not ls then return end
	ls.Coins.Value = math.floor(data.Coins)
	ls.Rebirths.Value = data.Rebirths
end

local function updateCharacter(player)
	local data = DataService.Get(player)
	local char = player.Character
	if not data or not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = Config.WalkSpeed(data.Upgrades.Speed)
	end
	local head = char:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("VipTag")
	if head and hasPass(player, "VIP") and not tag then
		local bb = Instance.new("BillboardGui")
		bb.Name = "VipTag"
		bb.Size = UDim2.new(4, 0, 1, 0)
		bb.StudsOffset = Vector3.new(0, 2.6, 0)
		bb.MaxDistance = 80
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Text = "👑 VIP"
		t.TextScaled = true
		t.Font = Enum.Font.FredokaOne
		t.TextColor3 = Color3.fromRGB(255, 215, 60)
		local s = Instance.new("UIStroke")
		s.Thickness = 2
		s.Parent = t
		t.Parent = bb
		bb.Parent = head
	end
end

local function updatePetsAttribute(player, data)
	local names = {}
	for _, pet in ipairs(data.Pets) do
		if pet.Equipped then table.insert(names, pet.Name) end
	end
	player:SetAttribute("Pets", HttpService:JSONEncode(names))
end

local function addCoins(player, data, amount)
	data.Coins = data.Coins + amount
	if amount > 0 then
		data.TotalCoins = data.TotalCoins + amount
	end
	updateLeaderstats(player, data)
	markDirty(player)
end

local function addXP(player, data, amount)
	data.XP = data.XP + amount
	local leveled = false
	while data.XP >= Config.XPForLevel(data.Level) do
		data.XP = data.XP - Config.XPForLevel(data.Level)
		data.Level = data.Level + 1
		leveled = true
	end
	if leveled then
		FxEvent:FireClient(player, "LevelUp", { Level = data.Level })
	end
	markDirty(player)
end

local function onCooldown(player, action, seconds)
	cooldowns[player] = cooldowns[player] or {}
	local now = os.clock()
	local last = cooldowns[player][action]
	if last and now - last < seconds then
		return true
	end
	cooldowns[player][action] = now
	return false
end

-- ------------------------------------------------------------
--  Akce hráče
-- ------------------------------------------------------------
local Actions = {}

local function countEquipped(data)
	local n = 0
	for _, pet in ipairs(data.Pets) do
		if pet.Equipped then n = n + 1 end
	end
	return n
end

local function findPet(data, id)
	for index, pet in ipairs(data.Pets) do
		if pet.Id == id then return pet, index end
	end
	return nil
end

local function rollPet(player, egg)
	local lucky = hasPass(player, "Lucky")
	local total = 0
	local weights = {}
	for i, entry in ipairs(egg.Pets) do
		local w = entry[2]
		if lucky and Config.LuckyRarities[Config.Pets[entry[1]].Rarity] then
			w = w * 2
		end
		weights[i] = w
		total = total + w
	end
	local roll = coinRng:NextNumber() * total
	for i, entry in ipairs(egg.Pets) do
		roll = roll - weights[i]
		if roll <= 0 then return entry[1] end
	end
	return egg.Pets[1][1]
end

function Actions.Hatch(player, data, zoneIndex)
	zoneIndex = tonumber(zoneIndex)
	local zone = zoneIndex and Config.Zones[zoneIndex]
	if not zone then return false, "Unknown egg" end
	if zoneIndex > data.MaxZone then return false, "Unlock " .. zone.Name .. " first!" end
	if onCooldown(player, "Hatch", 1.4) then return false, nil end
	if #data.Pets >= Config.MaxPets then return false, "Your pet inventory is full! Delete some pets." end
	if data.Coins < zone.Egg.Price then return false, "Not enough coins! Need 💰" .. Format.Short(zone.Egg.Price) end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local egg = World.Eggs[zoneIndex]
	if not root or not egg or (root.Position - egg.Position).Magnitude > 30 then
		return false, "Get closer to the egg!"
	end

	addCoins(player, data, -zone.Egg.Price)
	local petName = rollPet(player, zone.Egg)
	local isNew = not data.Discovered[petName]
	data.Discovered[petName] = true
	data.Hatched = data.Hatched + 1

	local pet = { Id = "P" .. data.NextPetId, Name = petName, Equipped = false }
	data.NextPetId = data.NextPetId + 1
	table.insert(data.Pets, pet)

	local stats = getStats(player, data)
	if stats.Equipped < stats.EquipSlots then
		pet.Equipped = true
		updatePetsAttribute(player, data)
	end

	addXP(player, data, 10)
	FxEvent:FireClient(player, "Hatch", { Pet = petName, New = isNew, Zone = zoneIndex })
	markDirty(player)
	return true
end

function Actions.UnlockZone(player, data, zoneIndex)
	zoneIndex = tonumber(zoneIndex)
	local zone = zoneIndex and Config.Zones[zoneIndex]
	if not zone then return false, "Unknown zone" end
	if zoneIndex <= data.MaxZone then return false, "Already unlocked" end
	if zoneIndex ~= data.MaxZone + 1 then return false, "Unlock " .. Config.Zones[data.MaxZone + 1].Name .. " first!" end
	if data.Coins < zone.Price then return false, "Not enough coins! Need 💰" .. Format.Short(zone.Price) end

	addCoins(player, data, -zone.Price)
	data.MaxZone = zoneIndex
	addXP(player, data, 50)
	FxEvent:FireClient(player, "ZoneUnlocked", { Zone = zoneIndex })
	markDirty(player)
	return true
end

local function doRebirth(player, data)
	data.Coins = 0
	data.MaxZone = 1
	data.Rebirths = data.Rebirths + 1
	updateLeaderstats(player, data)
	local char = player.Character
	if char then
		char:PivotTo(spawnLocation.CFrame + Vector3.new(0, 5, 0))
	end
	FxEvent:FireClient(player, "Rebirth", { Rebirths = data.Rebirths, Mult = Config.RebirthMultiplier(data.Rebirths) })
	markDirty(player)
end

function Actions.Rebirth(player, data)
	local cost = Config.RebirthCost(data.Rebirths)
	if data.Coins < cost then return false, "You need 💰" .. Format.Short(cost) .. " to rebirth" end
	if onCooldown(player, "Rebirth", 2) then return false, nil end
	doRebirth(player, data)
	return true
end

function Actions.Upgrade(player, data, key)
	local def
	for _, u in ipairs(Config.Upgrades) do
		if u.Key == key then def = u end
	end
	if not def then return false, "Unknown upgrade" end
	local level = data.Upgrades[key] or 0
	if level >= def.Max then return false, "Already maxed!" end
	local cost = Config.UpgradeCost(key, level)
	if data.Coins < cost then return false, "Not enough coins!" end
	addCoins(player, data, -cost)
	data.Upgrades[key] = level + 1
	updateCharacter(player)
	markDirty(player)
	return true
end

function Actions.Equip(player, data, id)
	local pet = findPet(data, id)
	if not pet then return false, "Pet not found" end
	if pet.Equipped then return true end
	local stats = getStats(player, data)
	if stats.Equipped >= stats.EquipSlots then return false, "All pet slots are full!" end
	pet.Equipped = true
	updatePetsAttribute(player, data)
	markDirty(player)
	return true
end

function Actions.Unequip(player, data, id)
	local pet = findPet(data, id)
	if not pet then return false, "Pet not found" end
	pet.Equipped = false
	updatePetsAttribute(player, data)
	markDirty(player)
	return true
end

function Actions.EquipBest(player, data)
	local stats = getStats(player, data)
	local sorted = {}
	for _, pet in ipairs(data.Pets) do
		pet.Equipped = false
		table.insert(sorted, pet)
	end
	table.sort(sorted, function(a, b)
		local da, db = Config.Pets[a.Name], Config.Pets[b.Name]
		return (da and da.Bonus or 0) > (db and db.Bonus or 0)
	end)
	for i = 1, math.min(stats.EquipSlots, #sorted) do
		sorted[i].Equipped = true
	end
	updatePetsAttribute(player, data)
	markDirty(player)
	return true
end

function Actions.Delete(player, data, id)
	local pet, index = findPet(data, id)
	if not pet then return false, "Pet not found" end
	table.remove(data.Pets, index)
	updatePetsAttribute(player, data)
	markDirty(player)
	return true
end

function Actions.ClaimDaily(player, data)
	local now = os.time()
	local since = now - data.Daily.Last
	if since < 20 * 3600 then return false, "Come back in " .. Format.Time(20 * 3600 - since) end
	if since > 48 * 3600 then
		data.Daily.Streak = 1
	else
		data.Daily.Streak = (data.Daily.Streak % #Config.DailyRewards) + 1
	end
	data.Daily.Last = now
	local stats = getStats(player, data)
	local reward = Config.EstimateEarnings(data.MaxZone, stats.Total, Config.DailyRewards[data.Daily.Streak])
	addCoins(player, data, reward)
	FxEvent:FireClient(player, "Reward", { Amount = reward, Title = "Day " .. data.Daily.Streak .. " reward!" })
	markDirty(player)
	return true
end

function Actions.Setting(player, data, key, value)
	if type(key) ~= "string" or type(value) ~= "boolean" or data.Settings[key] == nil then
		return false, nil
	end
	data.Settings[key] = value
	markDirty(player)
	return true
end

RequestFn.OnServerInvoke = function(player, action, a, b)
	rateTokens[player] = (rateTokens[player] or 0) + 1
	if rateTokens[player] > 20 then
		return { ok = false }
	end
	local data = DataService.Get(player)
	local fn = type(action) == "string" and Actions[action]
	if not data or not fn then
		return { ok = false }
	end
	local ok, success, msg = pcall(fn, player, data, a, b)
	if not ok then
		warn("[Request] " .. tostring(action) .. " error: " .. tostring(success))
		return { ok = false, msg = "Something went wrong" }
	end
	return { ok = success, msg = msg }
end

task.spawn(function()
	while true do
		task.wait(1)
		rateTokens = {}
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	local data = DataService.Get(player)
	if not data then return end
	local zone = prompt:GetAttribute("Zone")
	local success, msg
	if prompt.Name == "HatchPrompt" then
		success, msg = Actions.Hatch(player, data, zone)
	elseif prompt.Name == "UnlockPrompt" then
		success, msg = Actions.UnlockZone(player, data, zone)
	end
	if not success and msg then
		notify(player, msg, "error")
	end
end)

-- ------------------------------------------------------------
--  Sbírání mincí (server kontroluje vzdálenost = bez podvádění)
-- ------------------------------------------------------------
local collectAcc = 0
RunService.Heartbeat:Connect(function(dt)
	collectAcc = collectAcc + dt
	if collectAcc < 0.1 then return end
	collectAcc = 0

	local coins = World.GetCoins()
	for _, player in ipairs(Players:GetPlayers()) do
		local data = DataService.Get(player)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if data and root and hum and hum.Health > 0 then
			local stats = getStats(player, data)
			local r2 = stats.Magnet * stats.Magnet
			local rp = root.Position
			local collected = nil
			for _, coin in ipairs(coins) do
				if coin.Parent then
					local zone = coin:GetAttribute("Zone") or 1
					if zone <= data.MaxZone then
						local cp = coin.Position
						local dx, dz, dy = cp.X - rp.X, cp.Z - rp.Z, cp.Y - rp.Y
						if dx * dx + dz * dz <= r2 and math.abs(dy) < 14 then
							local amount = math.floor((coin:GetAttribute("Value") or 1) * stats.Total)
							collected = collected or {}
							table.insert(collected, { cp, amount, coin.Name == "Chest" })
							addCoins(player, data, amount)
							addXP(player, data, coin.Name == "Chest" and 8 or 1)
							coin:Destroy()
							World.CoinCount[zone] = World.CoinCount[zone] - 1
							task.delay(coinRng:NextNumber(1.5, 5), function()
								if World.CoinCount[zone] < Config.CoinsPerZone then
									World.SpawnCoin(zone, coinRng)
								end
							end)
						end
					end
				end
			end
			if collected then
				FxEvent:FireClient(player, "Coins", collected)
			end
		end
	end
end)

-- ------------------------------------------------------------
--  Posílání stavu klientovi
-- ------------------------------------------------------------
local function buildState(player, data)
	return {
		Coins = data.Coins,
		TotalCoins = data.TotalCoins,
		Rebirths = data.Rebirths,
		Level = data.Level,
		XP = data.XP,
		MaxZone = data.MaxZone,
		Pets = data.Pets,
		Discovered = data.Discovered,
		Hatched = data.Hatched,
		Upgrades = data.Upgrades,
		Daily = data.Daily,
		Settings = data.Settings,
		Passes = passes[player] or {},
		Stats = getStats(player, data),
		ServerTime = os.time(),
	}
end

task.spawn(function()
	while true do
		task.wait(0.15)
		for player in pairs(dirty) do
			dirty[player] = nil
			local data = DataService.Get(player)
			if data and player.Parent then
				StateEvent:FireClient(player, buildState(player, data))
			end
		end
	end
end)

-- ------------------------------------------------------------
--  Kamarádi = bonus
-- ------------------------------------------------------------
local function recomputeFriendBoost()
	local list = Players:GetPlayers()
	for _, p in ipairs(list) do
		local count = 0
		for _, o in ipairs(list) do
			if o ~= p then
				local ok, isFriend = pcall(function() return p:IsFriendsWith(o.UserId) end)
				if ok and isFriend then count = count + 1 end
			end
		end
		local boost = math.min(0.5, count * 0.1)
		if boost ~= friendBoost[p] then
			friendBoost[p] = boost
			markDirty(p)
		end
	end
end

-- ------------------------------------------------------------
--  Hráči
-- ------------------------------------------------------------
local function loadPasses(player)
	local owned = {}
	local studioAll = RunService:IsStudio() and Config.StudioOwnsAllPasses
	for _, p in ipairs(Config.GamePasses) do
		if studioAll then
			owned[p.Key] = true
		elseif p.Id ~= 0 then
			local ok, has = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, p.Id)
			end)
			if ok and has then owned[p.Key] = true end
		end
	end
	passes[player] = owned
end

local function onPlayerAdded(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local coins = Instance.new("NumberValue")
	coins.Name = "Coins"
	coins.Parent = ls
	local reb = Instance.new("IntValue")
	reb.Name = "Rebirths"
	reb.Parent = ls
	ls.Parent = player

	loadPasses(player)
	local data = DataService.Load(player)
	if not data then return end

	updateLeaderstats(player, data)
	updatePetsAttribute(player, data)
	player.CharacterAdded:Connect(function()
		task.wait(0.1)
		updateCharacter(player)
	end)
	if player.Character then updateCharacter(player) end

	markDirty(player)
	task.spawn(recomputeFriendBoost)

	task.spawn(function()
		while player.Parent do
			task.wait(60)
			local d = DataService.Get(player)
			if d then d.PlayTime = d.PlayTime + 60 end
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(player)
	DataService.Release(player)
	passes[player] = nil
	friendBoost[player] = nil
	dirty[player] = nil
	cooldowns[player] = nil
	task.defer(recomputeFriendBoost)
end)

-- ------------------------------------------------------------
--  Robux: gamepassy a developer products
-- ------------------------------------------------------------
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if not purchased then return end
	local def = passById[passId]
	if not def then return end
	passes[player] = passes[player] or {}
	passes[player][def.Key] = true
	updateCharacter(player)
	FxEvent:FireClient(player, "Reward", { Title = def.Name .. " unlocked!", Emoji = def.Emoji })
	markDirty(player)
end)

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = DataService.Get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if table.find(data.Purchases, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local def = productById[receipt.ProductId]
	if not def then
		warn("[Shop] Neznámý produkt " .. tostring(receipt.ProductId))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if def.Key == "SkipRebirth" then
		doRebirth(player, data)
	else
		local stats = getStats(player, data)
		local amount = Config.EstimateEarnings(data.MaxZone, stats.Total, def.Minutes or 5)
		addCoins(player, data, amount)
		FxEvent:FireClient(player, "Reward", { Amount = amount, Title = def.Name .. "!", Emoji = def.Emoji })
	end

	table.insert(data.Purchases, receipt.PurchaseId)
	while #data.Purchases > 50 do
		table.remove(data.Purchases, 1)
	end
	markDirty(player)

	if DataService.Save(player) or RunService:IsStudio() then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

print("[MegaCoinSim] Server ready ✔")
