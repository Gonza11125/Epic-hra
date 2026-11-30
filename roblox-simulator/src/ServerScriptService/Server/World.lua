-- ============================================================
--  World – postaví celou mapu z kódu (nepotřebuješ nic modelovat)
--  4 zóny vedle sebe, voda okolo, dekorace, vajíčka, brány, mince
-- ============================================================

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)

local World = {}

local L, W = Config.ZoneLength, Config.ZoneWidth
local FONT = Enum.Font.FredokaOne

local mapFolder, coinFolder
World.Eggs = {}   -- [zone] = BasePart (vajíčko)
World.Gates = {}  -- [zone] = Model
World.CoinCount = {}

-- ------------------------------------------------------------
--  Pomocné funkce
-- ------------------------------------------------------------
local function make(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function part(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = parent or mapFolder
	return p
end

local function shade(c, f)
	return Color3.new(math.clamp(c.R * f, 0, 1), math.clamp(c.G * f, 0, 1), math.clamp(c.B * f, 0, 1))
end

function World.ZoneCenterX(i)
	return (i - 1) * L
end

function World.ZoneOfX(x)
	return math.clamp(math.floor((x + L / 2) / L) + 1, 1, #Config.Zones)
end

local function strokeText(props, parent)
	local t = make("TextLabel", {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
	}, parent)
	for k, v in pairs(props) do t[k] = v end
	make("UIStroke", { Thickness = 3, Color = Color3.fromRGB(20, 20, 35) }, t)
	return t
end

-- ------------------------------------------------------------
--  Osvětlení – tohle dělá polovinu „wow“ efektu
-- ------------------------------------------------------------
function World.SetupLighting()
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	Lighting.ClockTime = 14.3
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(80, 80, 105)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 170)
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.25

	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA("PostEffect") or c:IsA("Atmosphere") or c:IsA("Sky") then c:Destroy() end
	end
	make("Atmosphere", {
		Density = 0.28, Offset = 0.2, Color = Color3.fromRGB(200, 222, 255),
		Decay = Color3.fromRGB(110, 120, 150), Glare = 0.25, Haze = 1.2,
	}, Lighting)
	make("Sky", { SunAngularSize = 14, StarCount = 3000 }, Lighting)
	make("BloomEffect", { Name = "Bloom", Intensity = 0.7, Size = 28, Threshold = 1.25 }, Lighting)
	make("ColorCorrectionEffect", { Name = "Grade", Saturation = 0.22, Contrast = 0.08, Brightness = 0.02, TintColor = Color3.fromRGB(255, 250, 245) }, Lighting)
	make("SunRaysEffect", { Name = "SunRays", Intensity = 0.06, Spread = 0.8 }, Lighting)
	make("BlurEffect", { Name = "UIBlur", Size = 0 }, Lighting)
end

-- ------------------------------------------------------------
--  Dekorace
-- ------------------------------------------------------------
local function tree(pos, rng, parent)
	local h = rng:NextNumber(7, 12)
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 1.6, 1.6), CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color3.fromRGB(120, 78, 50), Material = Enum.Material.Wood }, parent)
	local greens = { Color3.fromRGB(70, 180, 70), Color3.fromRGB(95, 200, 80), Color3.fromRGB(60, 160, 90) }
	for i = 1, 3 do
		local s = rng:NextNumber(5, 8)
		part({ Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s),
			Position = pos + Vector3.new(rng:NextNumber(-2, 2), h + rng:NextNumber(-1, 2.5), rng:NextNumber(-2, 2)),
			Color = greens[rng:NextInteger(1, #greens)], Material = Enum.Material.Grass }, parent)
	end
end

local function flower(pos, rng, parent)
	local colors = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 220, 60), Color3.fromRGB(180, 120, 255), Color3.fromRGB(255, 255, 255) }
	part({ Size = Vector3.new(0.25, 1.2, 0.25), Position = pos + Vector3.new(0, 0.6, 0), Color = Color3.fromRGB(60, 150, 60), CanCollide = false, CastShadow = false }, parent)
	part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), Position = pos + Vector3.new(0, 1.3, 0), Color = colors[rng:NextInteger(1, #colors)], CanCollide = false, CastShadow = false }, parent)
end

local function rock(pos, rng, color, parent, scale)
	scale = scale or 1
	local s = rng:NextNumber(2, 5) * scale
	part({ Size = Vector3.new(s * 1.3, s, s), CFrame = CFrame.new(pos + Vector3.new(0, s * 0.35, 0)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)),
		Color = color, Material = Enum.Material.Rock }, parent)
end

local function cactus(pos, rng, parent)
	local h = rng:NextNumber(5, 9)
	local green = Color3.fromRGB(80, 160, 70)
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 1.8, 1.8), CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = green, Material = Enum.Material.Grass }, parent)
	part({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.8, 1.8, 1.8), Position = pos + Vector3.new(0, h, 0), Color = green, Material = Enum.Material.Grass }, parent)
	for side = -1, 1, 2 do
		local ah = rng:NextNumber(2, 3.5)
		local y = rng:NextNumber(h * 0.35, h * 0.6)
		part({ Size = Vector3.new(2, 1.2, 1.2), Position = pos + Vector3.new(side * 1.4, y, 0), Color = green, Material = Enum.Material.Grass }, parent)
		part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(ah, 1.2, 1.2), CFrame = CFrame.new(pos + Vector3.new(side * 2.2, y + ah / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = green, Material = Enum.Material.Grass }, parent)
	end
end

local function palm(pos, rng, parent)
	local h = rng:NextNumber(10, 14)
	local lean = rng:NextNumber(-0.25, 0.25)
	local top = pos + Vector3.new(lean * h, h, 0)
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, 1.3, 1.3), CFrame = CFrame.lookAt((pos + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0),
		Color = Color3.fromRGB(150, 110, 70), Material = Enum.Material.Wood }, parent)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		part({ Size = Vector3.new(1.4, 0.3, 6), CFrame = CFrame.new(top) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.35, 0, 0) * CFrame.new(0, 0, -3),
			Color = Color3.fromRGB(70, 170, 70), Material = Enum.Material.Grass, CanCollide = false }, parent)
	end
end

local function crystal(pos, rng, color, parent, glow)
	local count = rng:NextInteger(2, 4)
	for i = 1, count do
		local h = rng:NextNumber(4, 11)
		local w = rng:NextNumber(1.2, 2.4)
		part({ Size = Vector3.new(w, h, w), CFrame = CFrame.new(pos + Vector3.new(rng:NextNumber(-1.5, 1.5), h * 0.4, rng:NextNumber(-1.5, 1.5))) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), rng:NextNumber(-0.4, 0.4)),
			Color = color, Material = Enum.Material.Neon, Transparency = 0.15, CastShadow = false }, parent)
	end
	if glow then
		make("PointLight", { Color = color, Range = 16, Brightness = 1.5 }, part({ Size = Vector3.new(1, 1, 1), Position = pos + Vector3.new(0, 3, 0), Transparency = 1, CanCollide = false }, parent))
	end
end

local function planet(pos, rng, parent)
	local s = rng:NextNumber(6, 16)
	local colors = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 200, 90), Color3.fromRGB(170, 120, 255) }
	local c = colors[rng:NextInteger(1, #colors)]
	local p = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = pos, Color = c, Material = Enum.Material.SmoothPlastic, CanCollide = false }, parent)
	CollectionService:AddTag(p, "Float")
	if rng:NextNumber() < 0.6 then
		local ring = part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, s * 1.9, s * 1.9), CFrame = CFrame.new(pos) * CFrame.Angles(0.3, 0, 0.4),
			Color = shade(c, 1.2), Material = Enum.Material.Neon, Transparency = 0.45, CanCollide = false, CastShadow = false }, parent)
		CollectionService:AddTag(ring, "Float")
	end
end

local function decorate(i, rng, folder)
	local cx = World.ZoneCenterX(i)
	local egg = Vector3.new(cx - L / 2 + 38, 0, -46)
	local function randomEdgePos()
		for _ = 1, 30 do
			local x = cx + rng:NextNumber(-L / 2 + 8, L / 2 - 8)
			local z = rng:NextNumber(-W / 2 + 6, W / 2 - 6)
			local p = Vector3.new(x, 0, z)
			if math.abs(z) > 22 and (p - egg).Magnitude > 22 and math.abs(x - (cx - L / 2)) > 10 then
				return p
			end
		end
		return Vector3.new(cx, 0, W / 2 - 6)
	end

	if i == 1 then
		for _ = 1, 26 do tree(randomEdgePos(), rng, folder) end
		for _ = 1, 70 do flower(randomEdgePos(), rng, folder) end
		for _ = 1, 10 do rock(randomEdgePos(), rng, Color3.fromRGB(140, 140, 150), folder) end
	elseif i == 2 then
		for _ = 1, 18 do cactus(randomEdgePos(), rng, folder) end
		for _ = 1, 8 do palm(randomEdgePos(), rng, folder) end
		for _ = 1, 16 do rock(randomEdgePos(), rng, Color3.fromRGB(205, 140, 80), folder, 1.5) end
	elseif i == 3 then
		local cols = { Color3.fromRGB(90, 220, 255), Color3.fromRGB(180, 110, 255), Color3.fromRGB(120, 255, 220) }
		for n = 1, 26 do crystal(randomEdgePos(), rng, cols[rng:NextInteger(1, #cols)], folder, n % 4 == 0) end
		for _ = 1, 14 do rock(randomEdgePos(), rng, Color3.fromRGB(60, 66, 95), folder, 1.6) end
	else
		local cols = { Color3.fromRGB(240, 100, 255), Color3.fromRGB(120, 130, 255), Color3.fromRGB(255, 255, 255) }
		for n = 1, 18 do crystal(randomEdgePos(), rng, cols[rng:NextInteger(1, #cols)], folder, n % 3 == 0) end
		for _ = 1, 9 do
			planet(Vector3.new(cx + rng:NextNumber(-L / 2, L / 2), rng:NextNumber(45, 90), rng:NextNumber(-W / 2, W / 2)), rng, folder)
		end
		for _ = 1, 50 do
			local p = part({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.7, 0.7, 0.7),
				Position = Vector3.new(cx + rng:NextNumber(-L / 2, L / 2), rng:NextNumber(8, 40), rng:NextNumber(-W / 2, W / 2)),
				Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.Neon, CanCollide = false, CastShadow = false }, folder)
			CollectionService:AddTag(p, "Float")
		end
	end
end

-- ------------------------------------------------------------
--  Vajíčko na podstavci s tabulkou šancí
-- ------------------------------------------------------------
local function buildEgg(i, zone, folder)
	local cx = World.ZoneCenterX(i)
	local pos = Vector3.new(cx - L / 2 + 38, 0, -46)
	local egg = zone.Egg
	local model = make("Model", { Name = "EggStand" .. i }, folder)

	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 16, 16), CFrame = CFrame.new(pos + Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color3.fromRGB(245, 245, 250), Material = Enum.Material.Marble }, model)
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 16.8, 16.8), CFrame = CFrame.new(pos + Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = zone.Accent, Material = Enum.Material.Neon, CanCollide = false }, model)
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(2, 9, 9), CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = shade(zone.Accent, 0.8), Material = Enum.Material.SmoothPlastic }, model)

	local eggPart = part({ Name = "Egg", Size = Vector3.new(7, 9, 7), Position = pos + Vector3.new(0, 8.6, 0), Color = egg.Color, Material = Enum.Material.SmoothPlastic, CanCollide = false }, model)
	make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, eggPart)
	make("PointLight", { Color = egg.Color, Range = 14, Brightness = 1.2 }, eggPart)
	make("ParticleEmitter", { Rate = 4, Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }), Color = ColorSequence.new(egg.Color), LightEmission = 1 }, eggPart)
	eggPart:SetAttribute("Zone", i)
	eggPart:SetAttribute("Home", eggPart.CFrame)
	CollectionService:AddTag(eggPart, "EggBob")

	local prompt = make("ProximityPrompt", {
		Name = "HatchPrompt", ActionText = "Hatch", ObjectText = egg.Name .. "  💰" .. Format.Short(egg.Price),
		KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0, MaxActivationDistance = 16, RequiresLineOfSight = false,
	}, eggPart)
	prompt:SetAttribute("Zone", i)

	-- Tabulka s mazlíčky a šancemi
	local bb = make("BillboardGui", { Size = UDim2.new(16, 0, 9, 0), StudsOffset = Vector3.new(0, 10.5, 0), AlwaysOnTop = false, MaxDistance = 140, LightInfluence = 0 }, eggPart)
	local panel = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 32, 52), BackgroundTransparency = 0.15 }, bb)
	make("UICorner", { CornerRadius = UDim.new(0.08, 0) }, panel)
	make("UIStroke", { Thickness = 4, Color = zone.Accent }, panel)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 200)) }, panel)
	strokeText({ Text = egg.Name, Size = UDim2.fromScale(0.9, 0.2), Position = UDim2.fromScale(0.05, 0.03) }, panel)
	strokeText({ Text = "💰 " .. Format.Short(egg.Price), TextColor3 = Color3.fromRGB(255, 220, 70), Size = UDim2.fromScale(0.6, 0.14), Position = UDim2.fromScale(0.2, 0.22) }, panel)
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.94, 0.56), Position = UDim2.fromScale(0.03, 0.4) }, panel)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0.015, 0) }, row)
	local n = #egg.Pets
	for idx, entry in ipairs(egg.Pets) do
		local pet = Config.Pets[entry[1]]
		local rar = Config.Rarities[pet.Rarity]
		local card = make("Frame", { LayoutOrder = idx, Size = UDim2.fromScale(1 / n - 0.015, 1), BackgroundColor3 = rar.Color }, row)
		make("UICorner", { CornerRadius = UDim.new(0.15, 0) }, card)
		make("UIStroke", { Thickness = 2, Color = rar.Dark }, card)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150)) }, card)
		make("TextLabel", { BackgroundTransparency = 1, Text = pet.Emoji, TextScaled = true, Size = UDim2.fromScale(0.9, 0.62), Position = UDim2.fromScale(0.05, 0.03), Font = FONT }, card)
		strokeText({ Text = Format.Chance(entry[2]), Size = UDim2.fromScale(0.94, 0.3), Position = UDim2.fromScale(0.03, 0.66) }, card)
	end

	World.Eggs[i] = eggPart
end

-- ------------------------------------------------------------
--  Brána do další zóny
-- ------------------------------------------------------------
local function buildGate(i, zone, folder)
	local gx = World.ZoneCenterX(i) - L / 2
	local model = make("Model", { Name = "Gate" .. i }, folder)
	model:SetAttribute("Zone", i)

	local wall = part({ Name = "Wall", Size = Vector3.new(2, 44, W), Position = Vector3.new(gx, 22, 0), Color = zone.Accent,
		Material = Enum.Material.ForceField, Transparency = 0 }, model)
	for side = -1, 1, 2 do
		part({ Name = "Pillar", Size = Vector3.new(6, 48, 6), Position = Vector3.new(gx, 24, side * (W / 2 - 1)), Color = Color3.fromRGB(235, 235, 245), Material = Enum.Material.Marble }, model)
		part({ Name = "Cap", Shape = Enum.PartType.Ball, Size = Vector3.new(7, 7, 7), Position = Vector3.new(gx, 50, side * (W / 2 - 1)), Color = zone.Accent, Material = Enum.Material.Neon }, model)
	end

	local anchor = part({ Name = "PromptAnchor", Size = Vector3.new(1, 1, 1), Position = Vector3.new(gx - 3, 4, 0), Transparency = 1, CanCollide = false }, model)
	local prompt = make("ProximityPrompt", {
		Name = "UnlockPrompt", ActionText = "Unlock", ObjectText = zone.Name .. "  💰" .. Format.Short(zone.Price),
		KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0.3, MaxActivationDistance = 22, RequiresLineOfSight = false,
	}, anchor)
	prompt:SetAttribute("Zone", i)

	local bb = make("BillboardGui", { Name = "Label", Size = UDim2.new(30, 0, 12, 0), StudsOffset = Vector3.new(-2, 12, 0), MaxDistance = 220, LightInfluence = 0 }, anchor)
	strokeText({ Text = "🔒 " .. zone.Emoji .. " " .. zone.Name, Size = UDim2.fromScale(1, 0.5) }, bb)
	strokeText({ Text = "💰 " .. Format.Short(zone.Price), TextColor3 = Color3.fromRGB(255, 220, 70), Size = UDim2.fromScale(0.7, 0.4), Position = UDim2.fromScale(0.15, 0.55) }, bb)

	World.Gates[i] = model
end

-- ------------------------------------------------------------
--  Mince
-- ------------------------------------------------------------
function World.SpawnCoin(i, rng)
	local zone = Config.Zones[i]
	local cx = World.ZoneCenterX(i)
	local egg = Vector3.new(cx - L / 2 + 38, 0, -46)
	local x, z
	for _ = 1, 20 do
		x = cx + rng:NextNumber(-L / 2 + 8, L / 2 - 8)
		z = rng:NextNumber(-W / 2 + 8, W / 2 - 8)
		if (Vector3.new(x, 0, z) - egg).Magnitude > 13 then break end
	end

	local isChest = rng:NextNumber() < Config.ChestChance
	local p
	if isChest then
		p = part({ Name = "Chest", Size = Vector3.new(4, 2.8, 2.8), CFrame = CFrame.new(x, 1.4, z) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			Color = Color3.fromRGB(150, 90, 45), Material = Enum.Material.Wood, CanCollide = false, CanTouch = false, CanQuery = false }, coinFolder)
		local trim = part({ Size = Vector3.new(4.2, 0.5, 3), CFrame = p.CFrame * CFrame.new(0, 0.6, 0), Color = Color3.fromRGB(255, 205, 50), Material = Enum.Material.Neon, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, p)
		trim.Name = "Trim"
		make("Sparkles", { SparkleColor = Color3.fromRGB(255, 220, 90) }, p)
		p:SetAttribute("Value", zone.CoinValue * Config.ChestMultiplier)
		CollectionService:AddTag(p, "ChestBob")
	elseif zone.Pickup == "Gem" then
		p = part({ Name = "Gem", Size = Vector3.new(1.8, 1.8, 1.8), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(80, 230, 255),
			Material = Enum.Material.Neon, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, coinFolder)
		p:SetAttribute("Value", zone.CoinValue)
		CollectionService:AddTag(p, "Spin")
	elseif zone.Pickup == "Star" then
		p = part({ Name = "Star", Shape = Enum.PartType.Ball, Size = Vector3.new(2.2, 2.2, 2.2), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(255, 120, 240),
			Material = Enum.Material.Neon, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, coinFolder)
		p:SetAttribute("Value", zone.CoinValue)
		CollectionService:AddTag(p, "Spin")
	else
		p = part({ Name = "Coin", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 2.8, 2.8), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(255, 196, 30),
			Material = Enum.Material.Neon, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }, coinFolder)
		p:SetAttribute("Value", zone.CoinValue)
		CollectionService:AddTag(p, "Spin")
	end
	p:SetAttribute("Zone", i)
	World.CoinCount[i] = (World.CoinCount[i] or 0) + 1
	return p
end

function World.GetCoins()
	return coinFolder:GetChildren()
end

-- ------------------------------------------------------------
--  Postavení celé mapy
-- ------------------------------------------------------------
function World.Build()
	World.SetupLighting()

	local old = workspace:FindFirstChild("Map")
	if old then old:Destroy() end
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then baseplate:Destroy() end

	mapFolder = make("Folder", { Name = "Map" }, workspace)
	coinFolder = make("Folder", { Name = "Coins" }, workspace)

	local zoneCount = #Config.Zones
	local totalLen = zoneCount * L

	-- Voda okolo ostrovů
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	local waterCenter = CFrame.new(totalLen / 2 - L / 2, -10, 0)
	if terrain then
		terrain:FillBlock(waterCenter, Vector3.new(totalLen + 700, 14, W + 700), Enum.Material.Water)
		terrain:FillBlock(waterCenter * CFrame.new(0, -12, 0), Vector3.new(totalLen + 700, 10, W + 700), Enum.Material.Sand)
		terrain.WaterColor = Color3.fromRGB(40, 170, 220)
		terrain.WaterTransparency = 0.6
		terrain.WaterWaveSize = 0.12
		terrain.WaterReflectance = 0.6
	else
		part({ Size = Vector3.new(totalLen + 700, 1, W + 700), CFrame = waterCenter * CFrame.new(0, 6, 0), Color = Color3.fromRGB(40, 170, 220), Material = Enum.Material.Glass, Transparency = 0.2, CanCollide = false })
	end

	for i, zone in ipairs(Config.Zones) do
		local cx = World.ZoneCenterX(i)
		local folder = make("Folder", { Name = "Zone" .. i }, mapFolder)
		part({ Name = "Ground", Size = Vector3.new(L, 8, W), Position = Vector3.new(cx, -4, 0), Color = zone.Ground, Material = zone.Material }, folder)
		part({ Name = "Cliff", Size = Vector3.new(L, 30, W + 4), Position = Vector3.new(cx, -22.5, 0), Color = shade(zone.Ground, 0.6), Material = Enum.Material.Rock }, folder)
		-- okraj ostrova
		for side = -1, 1, 2 do
			part({ Name = "Edge", Size = Vector3.new(L, 1.2, 3), Position = Vector3.new(cx, 0.4, side * (W / 2 - 1.5)), Color = shade(zone.Ground, 0.8), Material = zone.Material }, folder)
			part({ Name = "Barrier", Size = Vector3.new(L, 60, 2), Position = Vector3.new(cx, 30, side * (W / 2 + 1)), Transparency = 1 }, folder)
		end
		decorate(i, Random.new(1000 + i), folder)
		buildEgg(i, zone, folder)
		if i > 1 then buildGate(i, zone, folder) end
	end
	part({ Name = "EndBarrier", Size = Vector3.new(2, 60, W), Position = Vector3.new(-L / 2 - 1, 30, 0), Transparency = 1 })
	part({ Name = "EndBarrier", Size = Vector3.new(2, 60, W), Position = Vector3.new(totalLen - L / 2 + 1, 30, 0), Transparency = 1 })

	-- Spawn
	local spawnPos = Vector3.new(-L / 2 + 24, 0, 0)
	local spawn = make("SpawnLocation", { Name = "Spawn", Anchored = true, Size = Vector3.new(14, 1, 14), Position = spawnPos + Vector3.new(0, 0.2, 0),
		Transparency = 1, CanCollide = false, Neutral = true, Duration = 0 }, mapFolder)
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.CFrame = CFrame.new(spawn.Position) * CFrame.Angles(0, -math.pi / 2, 0) -- hráč kouká směrem k zónám
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 16, 16), CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.Marble })
	part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 17, 17), CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color = Color3.fromRGB(255, 200, 40), Material = Enum.Material.Neon, CanCollide = false })

	-- Velký nápis hry
	local signCF = CFrame.lookAt(Vector3.new(-L / 2 + 62, 14, 52), Vector3.new(spawnPos.X, 14, spawnPos.Z))
	local sign = part({ Name = "Sign", Size = Vector3.new(44, 14, 1), CFrame = signCF, Color = Color3.fromRGB(40, 40, 70), Material = Enum.Material.SmoothPlastic })
	for side = -1, 1, 2 do
		part({ Size = Vector3.new(2, 22, 2), CFrame = signCF * CFrame.new(side * 21, -3, 0.8), Color = Color3.fromRGB(235, 235, 245), Material = Enum.Material.Marble })
	end
	local sg = make("SurfaceGui", { Face = Enum.NormalId.Front, CanvasSize = Vector2.new(880, 280), LightInfluence = 0 }, sign)
	local bg = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, sg)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 150, 40), Color3.fromRGB(230, 60, 120)) }, bg)
	make("UIStroke", { Thickness = 14, Color = Color3.fromRGB(255, 230, 120), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bg)
	local title = strokeText({ Text = Config.GameName, Size = UDim2.fromScale(0.92, 0.6), Position = UDim2.fromScale(0.04, 0.08) }, bg)
	title:FindFirstChildOfClass("UIStroke").Thickness = 8
	strokeText({ Text = "Collect coins • Hatch pets • Rebirth!", Size = UDim2.fromScale(0.8, 0.22), Position = UDim2.fromScale(0.1, 0.7), TextColor3 = Color3.fromRGB(255, 245, 200) }, bg)

	-- Malé ostrůvky ve vodě
	local rng = Random.new(77)
	for _ = 1, 10 do
		local ix = rng:NextNumber(-L / 2 - 200, totalLen + 100)
		local iz = (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(W / 2 + 50, W / 2 + 240)
		local s = rng:NextNumber(18, 40)
		part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, s, s), CFrame = CFrame.new(ix, -5, iz) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(240, 220, 160), Material = Enum.Material.Sand })
		palm(Vector3.new(ix, -1, iz), rng, mapFolder)
	end

	-- Startovní mince
	local coinRng = Random.new()
	for i = 1, zoneCount do
		World.CoinCount[i] = 0
		for _ = 1, Config.CoinsPerZone do
			World.SpawnCoin(i, coinRng)
		end
	end

	return spawn
end

return World
