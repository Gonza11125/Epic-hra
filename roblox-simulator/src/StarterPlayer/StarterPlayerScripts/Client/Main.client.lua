-- ============================================================
--  MEGA COIN SIMULATOR – klient (HUD, mazlíčci, animace světa)
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Format = require(ReplicatedStorage.Shared:WaitForChild("Format"))
local UI = require(script.Parent:WaitForChild("UI"))
local Effects = require(script.Parent:WaitForChild("Effects"))
local Windows = require(script.Parent:WaitForChild("Windows"))

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local StateEvent = remotes:WaitForChild("State")
local FxEvent = remotes:WaitForChild("Fx")
local RequestFn = remotes:WaitForChild("Request")

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) end)

-- ------------------------------------------------------------
--  App – sdílený kontext pro všechny UI moduly
-- ------------------------------------------------------------
local App = { State = nil, ServerOffset = 0 }
local stateListeners = {}

function App.OnState(fn)
	table.insert(stateListeners, fn)
	if App.State then task.spawn(fn, App.State) end
end

function App.Request(action, a, b)
	local ok, res = pcall(function()
		return RequestFn:InvokeServer(action, a, b)
	end)
	if ok and type(res) == "table" then
		if not res.ok and res.msg then
			Effects.Notify(res.msg, "error")
		end
		return res.ok
	end
	return false
end

function App.Notify(text, kind)
	Effects.Notify(text, kind)
end

local soundCache = {}
function App.Play(name, pitch)
	if App.State and App.State.Settings.Sounds == false then return end
	local id = Config.Sounds[name]
	if name == "Error" then id = Config.Sounds.Click end
	if not id or id == "" then return end
	local s = soundCache[name]
	if not s then
		s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = name == "Coin" and 0.25 or 0.5
		s.Parent = SoundService
		soundCache[name] = s
	end
	s.PlaybackSpeed = pitch or (name == "Error" and 0.6 or 1)
	SoundService:PlayLocalSound(s)
end
UI.PlaySound = App.Play

-- ------------------------------------------------------------
--  Obrazovka + responzivní měřítko (mobil i PC)
-- ------------------------------------------------------------
local gui = UI.new("ScreenGui", { Name = "MegaUI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })
local root = UI.new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
local rootScale = UI.new("UIScale", { Parent = root })
App.Root = root
App.FxGui = UI.new("ScreenGui", { Name = "MegaFx", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5, Parent = player.PlayerGui })

local function rescale()
	local vp = workspace.CurrentCamera.ViewportSize
	local s = math.clamp(math.min(vp.X / 1280, vp.Y / 760), 0.5, 1.25)
	rootScale.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
end
function App.GetScale()
	return rootScale.Scale
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
rescale()

Effects.Init(App)

-- ------------------------------------------------------------
--  HUD – tlačítka vlevo
-- ------------------------------------------------------------
local windows -- vytvoří se níže
local menu = UI.new("Frame", { Name = "Menu", BackgroundTransparency = 1, Size = UDim2.fromOffset(196, 316), Position = UDim2.new(0, 18, 0.5, -10), AnchorPoint = Vector2.new(0, 0.5), Parent = root })
UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(88, 88), CellPadding = UDim2.fromOffset(14, 20), SortOrder = Enum.SortOrder.LayoutOrder, Parent = menu })

local menuDefs = {
	{ "Shop", "🛒", Color3.fromRGB(236, 34, 64) },
	{ "Pets", "🐾", Color3.fromRGB(255, 118, 0) },
	{ "Index", "📖", Color3.fromRGB(22, 118, 255) },
	{ "Rebirth", "🔁", Color3.fromRGB(30, 190, 52) },
	{ "Upgrades", "⚡", Color3.fromRGB(140, 50, 255) },
	{ "Daily", "🎁", Color3.fromRGB(240, 40, 150) },
}
local menuButtons = {}
for i, d in ipairs(menuDefs) do
	menuButtons[d[1]] = UI.SquareButton({
		Name = d[1], Text = d[1], Emoji = d[2], Color = d[3], LayoutOrder = i, Parent = menu,
		OnClick = function() windows[d[1]]:Toggle() end,
	})
end

function App.SetDailyBadge(on)
	menuButtons.Daily.Badge.Visible = on
end

-- Nastavení vpravo
local settingsBtn = UI.SquareButton({ Name = "Settings", Text = "Settings", Emoji = "⚙️", Color = Color3.fromRGB(64, 96, 220), Parent = root,
	OnClick = function() windows.Settings:Toggle() end })
settingsBtn.Holder.Size = UDim2.fromOffset(76, 76)
settingsBtn.Holder.Position = UDim2.new(1, -96, 0.5, -60)

-- Aktivní boosty (ikonky gamepassů) vpravo pod nastavením
local boosts = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(60, 260), Position = UDim2.new(1, -86, 0.5, 40), Parent = root })
UI.new("UIListLayout", { Padding = UDim.new(0, 8), Parent = boosts })

-- ------------------------------------------------------------
--  HUD – mince a násobič vlevo dole
-- ------------------------------------------------------------
local wallet = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(340, 150), Position = UDim2.new(0, 18, 1, -18), AnchorPoint = Vector2.new(0, 1), Parent = root })

local coinPill = UI.Panel({ Color = Color3.fromRGB(58, 36, 150), Size = UDim2.fromOffset(330, 66), Position = UDim2.fromOffset(0, 10), Parent = wallet, Corner = UDim.new(1, 0), StrokeSize = 5, Gloss = true })
local coinScale = UI.new("UIScale", { Parent = coinPill })
local coinIconBg = UI.Panel({ Color = UI.Colors.Gold, Size = UDim2.fromOffset(78, 78), Position = UDim2.fromOffset(-10, -6), Parent = coinPill, Corner = UDim.new(1, 0), StrokeSize = 5, Gloss = true })
local coinIcon = UI.new("TextLabel", { BackgroundTransparency = 1, Text = "💰", TextScaled = true, Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.14, 0.12), Parent = coinIconBg })
App.CoinTarget = coinIconBg
local coinText = UI.Text({ Text = "0", TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -96, 0.78, 0), Position = UDim2.new(0, 80, 0.11, 0), Stroke = 4, Parent = coinPill, MaxText = 46 })
UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 236, 90), Color3.fromRGB(255, 160, 0)), Parent = coinText })

local multPill = UI.Panel({ Color = UI.Colors.Green, Size = UDim2.fromOffset(250, 34), Position = UDim2.fromOffset(40, 84), Parent = wallet, Corner = UDim.new(1, 0), StrokeSize = 4, Gloss = true })
local multText = UI.Text({ Text = "", Size = UDim2.new(1, -20, 0.74, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = multPill, MaxText = 22 })
local friendText = UI.Text({ Text = "", TextColor3 = Color3.fromRGB(90, 255, 120), TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.fromOffset(300, 22), Position = UDim2.fromOffset(46, 124), Parent = wallet, MaxText = 20, Stroke = 3 })

local displayedCoins = 0
function App.BumpCoins()
	coinScale.Scale = 1.12
	UI.tween(coinScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	coinIcon.Rotation = -20
	UI.tween(coinIcon, 0.3, { Rotation = 0 }, Enum.EasingStyle.Back)
end

-- ------------------------------------------------------------
--  HUD – level dole uprostřed
-- ------------------------------------------------------------
local levelHolder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(420, 70), Position = UDim2.new(0.5, 0, 1, -20), AnchorPoint = Vector2.new(0.5, 1), Parent = root })
local levelBadge = UI.Panel({ Color = UI.Colors.Blue, Size = UDim2.fromOffset(150, 34), Position = UDim2.new(0.5, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0), Parent = levelHolder, Corner = UDim.new(1, 0), StrokeSize = 4, Gloss = true })
levelBadge.ZIndex = 3
local levelText = UI.Text({ Text = "LEVEL 1", Size = UDim2.new(1, -16, 0.74, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4, Parent = levelBadge })
local xpBar = UI.ProgressBar({ Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 38), Color = UI.Colors.Cyan, Parent = levelHolder })

-- ------------------------------------------------------------
--  Zóna – banner nahoře při vstupu
-- ------------------------------------------------------------
local zoneBanner = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.fromOffset(360, 56), Position = UDim2.new(0.5, 0, 0, -80), AnchorPoint = Vector2.new(0.5, 0), Parent = root, Corner = UDim.new(1, 0), StrokeSize = 5, Gloss = true })
local zoneText = UI.Text({ Text = "", Size = UDim2.new(1, -30, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = zoneBanner, Stroke = 3 })
local currentZone = 0
local function showZone(i)
	local zone = Config.Zones[i]
	zoneText.Text = zone.Emoji .. " " .. zone.Name
	UI.setColor(zoneBanner, UI.darken(zone.Accent, 0.8))
	UI.tween(zoneBanner, 0.4, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
	task.delay(2.5, function()
		if currentZone == i then
			UI.tween(zoneBanner, 0.3, { Position = UDim2.new(0.5, 0, 0, -80) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
	end)
end

windows = Windows.Build(App)

-- Klávesové zkratky na PC
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	local map = { [Enum.KeyCode.F] = "Pets", [Enum.KeyCode.G] = "Shop", [Enum.KeyCode.R] = "Rebirth", [Enum.KeyCode.U] = "Upgrades" }
	local name = map[input.KeyCode]
	if name then windows[name]:Toggle() end
	if input.KeyCode == Enum.KeyCode.Escape then UI.CloseAll() end
end)

-- ------------------------------------------------------------
--  Nastavení (lokální efekty)
-- ------------------------------------------------------------
local music
local hidePlayers, hidePets = false, false

function App.ApplySetting(key, value)
	if key == "Music" then
		if Config.MusicId ~= "" then
			if not music then
				music = Instance.new("Sound")
				music.SoundId = Config.MusicId
				music.Looped = true
				music.Volume = 0.3
				music.Parent = SoundService
			end
			if value then music:Play() else music:Stop() end
		end
	elseif key == "LowGraphics" then
		for _, name in ipairs({ "Bloom", "SunRays" }) do
			local e = Lighting:FindFirstChild(name)
			if e then e.Enabled = not value end
		end
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if atm then
			if atm:GetAttribute("BaseDensity") == nil then atm:SetAttribute("BaseDensity", atm.Density) end
			atm.Density = value and 0 or atm:GetAttribute("BaseDensity")
		end
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("ParticleEmitter") or d:IsA("Sparkles") then
				d.Enabled = not value
			elseif d:IsA("PointLight") then
				d.Enabled = not value
			end
		end
	elseif key == "HidePlayers" then
		hidePlayers = value
	elseif key == "HidePets" then
		hidePets = value
	end
end

local appliedSettings = {}

-- ------------------------------------------------------------
--  Brány zón – lokálně se otevřou, když je máš odemčené
-- ------------------------------------------------------------
local function updateGates(maxZone)
	local map = workspace:FindFirstChild("Map")
	if not map then return end
	for i = 2, #Config.Zones do
		local folder = map:FindFirstChild("Zone" .. i)
		local gate = folder and folder:FindFirstChild("Gate" .. i)
		if gate then
			local open = i <= maxZone
			local wall = gate:FindFirstChild("Wall")
			if wall then
				wall.CanCollide = not open
				wall.Transparency = open and 1 or 0
			end
			local anchor = gate:FindFirstChild("PromptAnchor")
			if anchor then
				local prompt = anchor:FindFirstChildOfClass("ProximityPrompt")
				if prompt then prompt.Enabled = not open end
				local label = anchor:FindFirstChild("Label")
				if label then label.Enabled = not open end
			end
		end
	end
end

-- ------------------------------------------------------------
--  Příjem stavu ze serveru
-- ------------------------------------------------------------
local lastMaxZone = nil
StateEvent.OnClientEvent:Connect(function(state)
	App.State = state
	App.ServerOffset = state.ServerTime - os.time()

	for key, value in pairs(state.Settings) do
		if appliedSettings[key] ~= value then
			appliedSettings[key] = value
			App.ApplySetting(key, value)
		end
	end

	multText.Text = "🔁 " .. state.Rebirths .. " Rebirths  •  " .. Format.Mult(state.Stats.Total) .. " Coins"
	if state.Stats.FriendBoost > 0 then
		friendText.Text = "👥 FRIEND BOOST: +" .. math.floor(state.Stats.FriendBoost * 100 + 0.5) .. "%"
	else
		friendText.Text = "👥 Play with friends: +10% each!"
	end
	levelText.Text = "LEVEL " .. state.Level
	xpBar:Set(state.XP / state.Stats.XPNeeded, Format.Short(state.XP) .. " / " .. Format.Short(state.Stats.XPNeeded) .. " XP")

	for _, c in ipairs(boosts:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for _, pass in ipairs(Config.GamePasses) do
		if state.Passes[pass.Key] then
			local tile = UI.Panel({ Color = pass.Color, Size = UDim2.fromOffset(52, 52), Parent = boosts, Corner = UDim.new(0, 14), StrokeSize = 4, Gloss = true })
			UI.new("TextLabel", { BackgroundTransparency = 1, Text = pass.Emoji, TextScaled = true, Size = UDim2.fromScale(0.76, 0.76), Position = UDim2.fromScale(0.12, 0.12), Parent = tile })
		end
	end

	if lastMaxZone ~= state.MaxZone then
		lastMaxZone = state.MaxZone
		updateGates(state.MaxZone)
	end

	for _, fn in ipairs(stateListeners) do
		task.spawn(fn, state)
	end
end)

-- ------------------------------------------------------------
--  Efekty ze serveru
-- ------------------------------------------------------------
FxEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "Coins" then
		Effects.CoinsCollected(data)
	elseif kind == "Hatch" then
		UI.CloseAll()
		Effects.Hatch(data)
	elseif kind == "Notify" then
		Effects.Notify(data.Text, data.Kind)
	elseif kind == "LevelUp" then
		App.Play("Success", 1.2)
		Effects.Banner("LEVEL UP!", "You are now level " .. data.Level, UI.Colors.Blue, "⭐")
	elseif kind == "ZoneUnlocked" then
		local zone = Config.Zones[data.Zone]
		App.Play("Success")
		Effects.Confetti(90)
		Effects.Banner(zone.Name .. " unlocked!", "Coins here are worth way more 💰", zone.Accent, zone.Emoji)
	elseif kind == "Rebirth" then
		App.Play("Success", 0.8)
		Effects.Confetti(120)
		UI.CloseAll()
		Effects.Banner("REBIRTH!", "Coins forever " .. Format.Mult(data.Mult), UI.Colors.Green, "🔁")
	elseif kind == "Reward" then
		App.Play("Success")
		Effects.Confetti(70)
		local sub = data.Amount and ("+💰 " .. Format.Short(data.Amount)) or "Thank you for the support! ❤️"
		Effects.Banner(data.Title or "Reward!", sub, UI.Colors.Gold, data.Emoji or "🎁")
	end
end)

-- ------------------------------------------------------------
--  Plynulé počítadlo mincí
-- ------------------------------------------------------------
RunService.RenderStepped:Connect(function(dt)
	if not App.State then return end
	local target = App.State.Coins
	if math.abs(target - displayedCoins) < 1 then
		displayedCoins = target
	else
		displayedCoins = displayedCoins + (target - displayedCoins) * math.min(1, dt * 10)
	end
	coinText.Text = Format.Commas(displayedCoins)
end)

-- ------------------------------------------------------------
--  Animace světa: rotující mince, vznášející se vajíčka, planety
-- ------------------------------------------------------------
local spinBase = {}
local function trackSpin(part)
	spinBase[part] = { Pos = part.Position, Phase = math.random() * 6.28 }
end
for _, p in ipairs(CollectionService:GetTagged("Spin")) do trackSpin(p) end
CollectionService:GetInstanceAddedSignal("Spin"):Connect(function(p)
	trackSpin(p)
	-- malé „vyskočení“ nové mince
	local info = spinBase[p]
	if info then info.Born = os.clock() end
end)
CollectionService:GetInstanceRemovedSignal("Spin"):Connect(function(p) spinBase[p] = nil end)

local floatBase = {}
for _, tag in ipairs({ "Float", "EggBob" }) do
	for _, p in ipairs(CollectionService:GetTagged(tag)) do floatBase[p] = { CF = p.CFrame, Phase = math.random() * 6.28, Egg = tag == "EggBob" } end
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(p)
		floatBase[p] = { CF = p.CFrame, Phase = math.random() * 6.28, Egg = tag == "EggBob" }
	end)
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local camPos = workspace.CurrentCamera.CFrame.Position
	for part, info in pairs(spinBase) do
		if part.Parent then
			local pos = info.Pos
			if (pos - camPos).Magnitude < 220 then
				local y = math.sin(t * 2 + info.Phase) * 0.35
				local grow = 1
				if info.Born then
					grow = math.min(1, (t - info.Born) / 0.35)
					if grow >= 1 then info.Born = nil end
				end
				local cf = CFrame.new(pos + Vector3.new(0, y + (1 - grow) * 3, 0)) * CFrame.Angles(0, t * 2.2 + info.Phase, 0)
				if part.Name == "Gem" then
					cf = cf * CFrame.Angles(math.rad(45), 0, math.rad(45))
				end
				part.CFrame = cf
			end
		else
			spinBase[part] = nil
		end
	end
	for part, info in pairs(floatBase) do
		if part.Parent then
			if info.Egg then
				part.CFrame = info.CF * CFrame.new(0, math.sin(t * 1.5 + info.Phase) * 0.6, 0) * CFrame.Angles(0, math.sin(t * 0.8) * 0.3, math.sin(t * 2.3) * 0.05)
			else
				part.CFrame = info.CF * CFrame.new(0, math.sin(t * 0.6 + info.Phase) * 2, 0)
			end
		else
			floatBase[part] = nil
		end
	end
end)

-- ------------------------------------------------------------
--  Mazlíčci, kteří tě následují (vykreslení na klientovi = plynulé)
-- ------------------------------------------------------------
local petFolder = Instance.new("Folder")
petFolder.Name = "LocalPets"
petFolder.Parent = workspace

local petModels = {} -- [player] = { list = {..}, key = string }

local function makePet(name)
	local def = Config.Pets[name]
	if not def then return nil end
	local rar = Config.Rarities[def.Rarity]
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.Parent = petFolder

	local ring = Instance.new("Part")
	ring.Name = "Ring"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.SmoothPlastic
	ring.Color = def.Rarity == "Secret" and Color3.fromRGB(30, 20, 50) or rar.Color
	ring.Transparency = 0
	ring.Size = Vector3.new(0.15, 2.6, 2.6)
	ring.Parent = p

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(3.4, 0, 3.4, 0)
	bb.LightInfluence = 0
	bb.MaxDistance = 150
	bb.Adornee = p
	bb.Parent = p
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = def.Emoji
	label.TextScaled = true
	label.Parent = bb
	return p
end

local function syncPets(plr)
	local raw = plr:GetAttribute("Pets") or "[]"
	local entry = petModels[plr]
	local hidden = hidePets and plr ~= player
	local key = raw .. (hidden and "#h" or "")
	if entry and entry.key == key then return end
	if entry then
		for _, m in ipairs(entry.list) do m:Destroy() end
	end
	entry = { list = {}, key = key }
	petModels[plr] = entry
	if hidden then return end
	local ok, names = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(names) ~= "table" then return end
	for _, name in ipairs(names) do
		local m = makePet(name)
		if m then table.insert(entry.list, m) end
	end
end

Players.PlayerRemoving:Connect(function(plr)
	local entry = petModels[plr]
	if entry then
		for _, m in ipairs(entry.list) do m:Destroy() end
	end
	petModels[plr] = nil
end)

local lastHideApply = 0
RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	local alpha = 1 - math.exp(-dt * 9)
	for _, plr in ipairs(Players:GetPlayers()) do
		syncPets(plr)
		local entry = petModels[plr]
		local char = plr.Character
		local rootPart = char and char:FindFirstChild("HumanoidRootPart")
		if entry and rootPart then
			local n = #entry.list
			for i, pet in ipairs(entry.list) do
				local angle = (i - (n + 1) / 2) * 0.55
				local radius = 5 + math.floor((i - 1) / 5) * 2.5
				local offset = CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, radius)
				local bob = math.abs(math.sin(t * 6 + i)) * 0.6
				local flat = CFrame.new(rootPart.Position) * CFrame.Angles(0, select(2, rootPart.CFrame:ToEulerAnglesYXZ()), 0)
				local goal = flat * offset * CFrame.new(0, -1 + bob, 0)
				pet.CFrame = pet.CFrame:Lerp(goal, alpha)
				local ring = pet:FindFirstChild("Ring")
				if ring then
					ring.CFrame = CFrame.new(pet.Position.X, rootPart.Position.Y - 2.85, pet.Position.Z) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
		end
	end

	-- skrývání ostatních hráčů
	if t - lastHideApply > 0.5 then
		lastHideApply = t
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and plr.Character then
				for _, d in ipairs(plr.Character:GetDescendants()) do
					if d:IsA("BasePart") or d:IsA("Decal") then
						d.LocalTransparencyModifier = hidePlayers and 1 or 0
					end
				end
			end
		end
	end

	-- v jaké jsem zóně?
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if myRoot then
		local L = Config.ZoneLength
		local z = math.clamp(math.floor((myRoot.Position.X + L / 2) / L) + 1, 1, #Config.Zones)
		if z ~= currentZone then
			currentZone = z
			showZone(z)
		end
	end
end)

print("[MegaCoinSim] Client ready ✔")
