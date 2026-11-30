-- ============================================================
--  World – postaví celou mapu z kódu (nepotřebuješ nic modelovat)
--  Terén se skutečnými texturami, syté barvy, plné (neprůhledné)
--  materiály a světlo bez přesvícení.
-- ============================================================

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)

local World = {}

local L, W = Config.ZoneLength, Config.ZoneWidth
local FONT = Enum.Font.FredokaOne
local M = Enum.Material

local mapFolder, coinFolder, terrain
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
	p.Material = M.SmoothPlastic
	if props.Shape then p.Shape = props.Shape end
	for k, v in pairs(props) do
		if k ~= "Shape" then p[k] = v end
	end
	p.Parent = parent or mapFolder
	return p
end

-- malé díly: bez stínů a kolizí (výkon)
local function detail(props, parent)
	props.CastShadow = false
	if props.CanCollide == nil then props.CanCollide = false end
	props.CanQuery = false
	props.CanTouch = false
	return part(props, parent)
end

local function shade(c, f)
	return Color3.new(math.clamp(c.R * f, 0, 1), math.clamp(c.G * f, 0, 1), math.clamp(c.B * f, 0, 1))
end

local function vary(rng, c, amount)
	return shade(c, 1 + rng:NextNumber(-amount, amount))
end

local function pick(rng, list)
	return list[rng:NextInteger(1, #list)]
end

local function cyl(h, d)
	-- válec postavený na výšku (osa X -> svisle)
	return Vector3.new(h, d, d), CFrame.Angles(0, 0, math.pi / 2)
end

function World.ZoneCenterX(i)
	return (i - 1) * L
end

function World.ZoneOfX(x)
	return math.clamp(math.floor((x + L / 2) / L) + 1, 1, #Config.Zones)
end

local function eggPosition(i)
	return Vector3.new(World.ZoneCenterX(i) - L / 2 + 38, 0, -46)
end

local function strokeText(props, parent)
	local t = make("TextLabel", {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
	}, parent)
	for k, v in pairs(props) do t[k] = v end
	make("UIStroke", { Thickness = 3, Color = Color3.fromRGB(28, 18, 48) }, t)
	return t
end

-- gradient ve stejném odstínu (žádné vybělení)
local function hueGradient(parent, color, rotation)
	return make("UIGradient", {
		Rotation = rotation or 90,
		Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.18), shade(color, 0.72)),
	}, parent)
end

-- ------------------------------------------------------------
--  Osvětlení – syté, teplé, bez přepalů
-- ------------------------------------------------------------
function World.SetupLighting()
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	Lighting.ClockTime = 15.4
	Lighting.GeographicLatitude = 32
	Lighting.Brightness = 2.1
	Lighting.ExposureCompensation = -0.2
	Lighting.Ambient = Color3.fromRGB(62, 58, 78)
	Lighting.OutdoorAmbient = Color3.fromRGB(122, 116, 138)
	Lighting.ColorShift_Top = Color3.fromRGB(255, 236, 205)
	Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.7
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.2
	Lighting.FogEnd = 100000

	for _, c in ipairs(Lighting:GetChildren()) do
		if c:IsA("PostEffect") or c:IsA("Atmosphere") or c:IsA("Sky") or c:IsA("Clouds") then c:Destroy() end
	end
	make("Atmosphere", {
		Density = 0.24, Offset = 0.08, Color = Color3.fromRGB(176, 208, 255),
		Decay = Color3.fromRGB(96, 118, 170), Glare = 0, Haze = 0.3,
	}, Lighting)
	make("Sky", { SunAngularSize = 11, MoonAngularSize = 9, StarCount = 3000 }, Lighting)
	make("BloomEffect", { Name = "Bloom", Intensity = 0.3, Size = 18, Threshold = 2.2 }, Lighting)
	make("ColorCorrectionEffect", { Name = "Grade", Saturation = 0.3, Contrast = 0.15, Brightness = 0, TintColor = Color3.fromRGB(255, 249, 242) }, Lighting)
	make("SunRaysEffect", { Name = "SunRays", Intensity = 0.03, Spread = 0.6 }, Lighting)
	make("BlurEffect", { Name = "UIBlur", Size = 0 }, Lighting)

	local ws = workspace
	pcall(function()
		local clouds = Instance.new("Clouds")
		clouds.Cover = 0.42
		clouds.Density = 0.6
		clouds.Color = Color3.fromRGB(255, 255, 255)
		clouds.Parent = ws:FindFirstChildOfClass("Terrain")
	end)
end

-- ------------------------------------------------------------
--  Terén
-- ------------------------------------------------------------
local function setupTerrainColors()
	if not terrain then return end
	pcall(function() terrain.Decoration = true end)
	for _, zone in ipairs(Config.Zones) do
		terrain:SetMaterialColor(zone.Terrain, zone.Ground)
		if zone.Patch ~= zone.Terrain then terrain:SetMaterialColor(zone.Patch, zone.PatchColor) end
		terrain:SetMaterialColor(zone.Path, zone.PathColor)
		terrain:SetMaterialColor(zone.Cliff, zone.CliffColor)
	end
	terrain:SetMaterialColor(M.Sand, Color3.fromRGB(240, 190, 92))
	terrain:SetMaterialColor(M.Mud, Color3.fromRGB(96, 64, 40))
	terrain.WaterColor = Color3.fromRGB(14, 150, 205)
	terrain.WaterTransparency = 0.45
	terrain.WaterWaveSize = 0.1
	terrain.WaterWaveSpeed = 8
	terrain.WaterReflectance = 0.35
end

local function buildZoneGround(i, zone, folder)
	local cx = World.ZoneCenterX(i)
	if terrain then
		-- skalní základ, pláž/okraj, pak travnatý (texturovaný) povrch
		terrain:FillBlock(CFrame.new(cx, -22, 0), Vector3.new(L, 28, W + 16), zone.Cliff)
		terrain:FillBlock(CFrame.new(cx, -5, 0), Vector3.new(L, 6, W + 18), zone.Shore)
		terrain:FillBlock(CFrame.new(cx, -4, 0), Vector3.new(L, 8, W), zone.Terrain)
		-- cesta středem zóny
		terrain:FillBlock(CFrame.new(cx, -2, 0), Vector3.new(L, 4, 12), zone.Path)
		-- odbočka k vajíčku
		local egg = eggPosition(i)
		terrain:FillBlock(CFrame.new(egg.X, -2, egg.Z / 2), Vector3.new(10, 4, math.abs(egg.Z)), zone.Path)
	else
		part({ Name = "Ground", Size = Vector3.new(L, 8, W), Position = Vector3.new(cx, -4, 0), Color = zone.Ground, Material = zone.Material }, folder)
		part({ Name = "Path", Size = Vector3.new(L, 0.2, 12), Position = Vector3.new(cx, 0.1, 0), Color = zone.PathColor, Material = M.Cobblestone }, folder)
		part({ Name = "Cliff", Size = Vector3.new(L, 30, W + 4), Position = Vector3.new(cx, -23, 0), Color = zone.CliffColor, Material = M.Rock }, folder)
	end
	-- neviditelné zábrany na okrajích ostrova
	for side = -1, 1, 2 do
		part({ Name = "Barrier", Size = Vector3.new(L, 60, 2), Position = Vector3.new(cx, 30, side * (W / 2 + 1)), Transparency = 1, CanQuery = false, CanTouch = false }, folder)
	end
end

-- ------------------------------------------------------------
--  Dekorace – louka
-- ------------------------------------------------------------
local LEAF = { Color3.fromRGB(46, 140, 38), Color3.fromRGB(64, 166, 46), Color3.fromRGB(86, 186, 56), Color3.fromRGB(38, 118, 40), Color3.fromRGB(110, 196, 60) }
local BARK = Color3.fromRGB(104, 66, 38)
local FLOWERS = { Color3.fromRGB(232, 36, 62), Color3.fromRGB(255, 196, 0), Color3.fromRGB(150, 56, 230), Color3.fromRGB(255, 84, 160), Color3.fromRGB(255, 120, 20), Color3.fromRGB(40, 130, 255) }

local function roundTree(pos, rng, parent)
	local h = rng:NextNumber(8, 12)
	local size, rot = cyl(h, rng:NextNumber(1.6, 2.2))
	part({ Shape = Enum.PartType.Cylinder, Name = "Trunk", Size = size, CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * rot, Color = vary(rng, BARK, 0.1), Material = M.Wood }, parent)
	-- kořeny
	for r = 0, 2 do
		local a = r / 3 * math.pi * 2 + rng:NextNumber(0, 1)
		detail({ Size = Vector3.new(0.9, 0.9, 3), CFrame = CFrame.new(pos + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 1.4) * CFrame.Angles(-0.35, 0, 0),
			Color = shade(BARK, 0.85), Material = M.Wood }, parent)
	end
	local base = rng:NextInteger(1, #LEAF)
	local clusters = { { 0, 0, 0, 8.5 }, { 2.6, 1.2, 1, 6 }, { -2.4, 0.8, -1.4, 6.2 }, { 0.6, 3.4, -0.4, 5.8 }, { -0.8, 2.2, 2.2, 5 } }
	for n, c in ipairs(clusters) do
		local s = c[4] * rng:NextNumber(0.9, 1.15)
		local col = LEAF[((base + n - 2) % #LEAF) + 1]
		part({ Name = "Leaves", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = pos + Vector3.new(c[1], h + c[2], c[3]),
			Color = vary(rng, col, 0.06), Material = M.Grass, CastShadow = n <= 2 }, parent)
	end
end

local function pineTree(pos, rng, parent)
	local h = rng:NextNumber(10, 15)
	local size, rot = cyl(h * 0.5, 1.4)
	part({ Shape = Enum.PartType.Cylinder, Name = "Trunk", Size = size, CFrame = CFrame.new(pos + Vector3.new(0, h * 0.25, 0)) * rot, Color = shade(BARK, 0.9), Material = M.Wood }, parent)
	local tiers = 4
	local green = Color3.fromRGB(34, 112, 52)
	for t = 1, tiers do
		local w = 9 - t * 1.7
		local y = h * 0.28 + (t - 1) * (h * 0.17)
		part({ Name = "Needles", Size = Vector3.new(w, h * 0.16, w), CFrame = CFrame.new(pos + Vector3.new(0, y, 0)) * CFrame.Angles(0, math.rad(45) * t, 0),
			Color = vary(rng, shade(green, 1 + t * 0.08), 0.05), Material = M.Grass, CastShadow = t <= 2 }, parent)
	end
	detail({ Size = Vector3.new(1.2, 1.6, 1.2), Position = pos + Vector3.new(0, h * 0.28 + tiers * h * 0.17, 0), Color = shade(green, 1.4), Material = M.Grass }, parent)
end

local function bush(pos, rng, parent)
	local col = pick(rng, LEAF)
	for n = 1, 3 do
		local s = rng:NextNumber(2.4, 3.8)
		detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = pos + Vector3.new(rng:NextNumber(-1.4, 1.4), s * 0.35, rng:NextNumber(-1.4, 1.4)),
			Color = vary(rng, col, 0.08), Material = M.Grass, CanCollide = true }, parent)
	end
	if rng:NextNumber() < 0.5 then
		local berry = pick(rng, FLOWERS)
		for _ = 1, 4 do
			detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.5, 0.5, 0.5), Position = pos + Vector3.new(rng:NextNumber(-1.6, 1.6), rng:NextNumber(1.6, 2.6), rng:NextNumber(-1.6, 1.6)),
				Color = berry, Material = M.SmoothPlastic }, parent)
		end
	end
end

local function flowerPatch(pos, rng, parent)
	local col = pick(rng, FLOWERS)
	for _ = 1, rng:NextInteger(4, 7) do
		local p = pos + Vector3.new(rng:NextNumber(-2.2, 2.2), 0, rng:NextNumber(-2.2, 2.2))
		local h = rng:NextNumber(0.9, 1.6)
		detail({ Size = Vector3.new(0.22, h, 0.22), Position = p + Vector3.new(0, h / 2, 0), Color = Color3.fromRGB(52, 132, 40), Material = M.Grass }, parent)
		detail({ Size = Vector3.new(0.9, 0.35, 0.9), CFrame = CFrame.new(p + Vector3.new(0, h, 0)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Color = vary(rng, col, 0.08), Material = M.SmoothPlastic }, parent)
	end
end

local function rockCluster(pos, rng, color, material, parent, scale)
	scale = scale or 1
	for n = 1, rng:NextInteger(2, 4) do
		local s = rng:NextNumber(1.6, 4.2) * scale * (n == 1 and 1.3 or 0.8)
		part({ Name = "Rock", Size = Vector3.new(s * rng:NextNumber(1, 1.5), s * rng:NextNumber(0.6, 1), s),
			CFrame = CFrame.new(pos + Vector3.new(rng:NextNumber(-2, 2) * scale, s * 0.25, rng:NextNumber(-2, 2) * scale)) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), rng:NextNumber(-0.5, 0.5)),
			Color = vary(rng, color, 0.12), Material = material or M.Rock, CastShadow = n == 1 }, parent)
	end
end

local function fenceLine(fromPos, toPos, parent)
	local dir = toPos - fromPos
	local len = dir.Magnitude
	local count = math.floor(len / 7)
	local wood = Color3.fromRGB(150, 98, 56)
	for n = 0, count do
		local p = fromPos + dir.Unit * (n * 7)
		detail({ Name = "Post", Size = Vector3.new(0.8, 3.6, 0.8), Position = p + Vector3.new(0, 1.8, 0), Color = shade(wood, 0.85), Material = M.WoodPlanks, CanCollide = true }, parent)
		if n < count then
			local mid = p + dir.Unit * 3.5
			for _, y in ipairs({ 1.4, 2.8 }) do
				detail({ Name = "Rail", Size = Vector3.new(0.35, 0.5, 7), CFrame = CFrame.lookAt(mid + Vector3.new(0, y, 0), mid + Vector3.new(0, y, 0) + dir), Color = wood, Material = M.WoodPlanks }, parent)
			end
		end
	end
end

-- ------------------------------------------------------------
--  Dekorace – poušť
-- ------------------------------------------------------------
local function cactus(pos, rng, parent)
	local h = rng:NextNumber(5, 9)
	local green = vary(rng, Color3.fromRGB(56, 150, 56), 0.1)
	local size, rot = cyl(h, 1.9)
	part({ Shape = Enum.PartType.Cylinder, Size = size, CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * rot, Color = green, Material = M.Grass }, parent)
	detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.9, 1.9, 1.9), Position = pos + Vector3.new(0, h, 0), Color = green, Material = M.Grass }, parent)
	detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.8, 0.8, 0.8), Position = pos + Vector3.new(0, h + 0.9, 0), Color = Color3.fromRGB(255, 70, 120), Material = M.SmoothPlastic }, parent)
	for side = -1, 1, 2 do
		if rng:NextNumber() < 0.8 then
			local ah = rng:NextNumber(2, 3.5)
			local y = rng:NextNumber(h * 0.35, h * 0.6)
			detail({ Size = Vector3.new(2.2, 1.2, 1.2), Position = pos + Vector3.new(side * 1.5, y, 0), Color = green, Material = M.Grass }, parent)
			local s2, r2 = cyl(ah, 1.2)
			detail({ Shape = Enum.PartType.Cylinder, Size = s2, CFrame = CFrame.new(pos + Vector3.new(side * 2.4, y + ah / 2, 0)) * r2, Color = green, Material = M.Grass }, parent)
		end
	end
end

local function palm(pos, rng, parent)
	local h = rng:NextNumber(10, 14)
	local lean = rng:NextNumber(-0.3, 0.3)
	local segments = 4
	local prev = pos
	for sgm = 1, segments do
		local t = sgm / segments
		local p = pos + Vector3.new(lean * h * t * t, h * t, 0)
		local len = (p - prev).Magnitude
		detail({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(len + 0.4, 1.5 - sgm * 0.12, 1.5 - sgm * 0.12), CFrame = CFrame.lookAt((prev + p) / 2, p) * CFrame.Angles(0, math.pi / 2, 0),
			Color = (sgm % 2 == 0) and Color3.fromRGB(150, 104, 62) or Color3.fromRGB(128, 86, 52), Material = M.Wood, CanCollide = true }, parent)
		prev = p
	end
	for n = 0, 6 do
		local a = n / 7 * math.pi * 2
		detail({ Size = Vector3.new(1.8, 0.3, 7), CFrame = CFrame.new(prev) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.4, 0, 0) * CFrame.new(0, 0, -3.3),
			Color = vary(rng, Color3.fromRGB(56, 160, 50), 0.1), Material = M.Grass }, parent)
	end
	for n = 1, 3 do
		detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.9, 0.9, 0.9), Position = prev + Vector3.new(math.cos(n * 2) * 0.7, -0.6, math.sin(n * 2) * 0.7), Color = Color3.fromRGB(110, 70, 36), Material = M.Wood }, parent)
	end
end

local function pyramid(pos, size, parent)
	local tiers = 6
	local stone = Color3.fromRGB(222, 170, 96)
	for t = 0, tiers - 1 do
		local w = size * (1 - t / tiers)
		local h = size / tiers * 0.7
		part({ Name = "Pyramid", Size = Vector3.new(w, h, w), Position = pos + Vector3.new(0, h * (t + 0.5), 0), Color = shade(stone, 1 - t * 0.03), Material = M.Sandstone, CastShadow = t < 3 }, parent)
	end
	part({ Size = Vector3.new(size * 0.12, size * 0.12, size * 0.12), Position = pos + Vector3.new(0, size / tiers * 0.7 * tiers + size * 0.05, 0), Color = Color3.fromRGB(255, 196, 30), Material = M.Foil }, parent)
end

local function ruin(pos, rng, parent)
	local stone = Color3.fromRGB(214, 168, 112)
	for n = 1, rng:NextInteger(2, 4) do
		local h = rng:NextNumber(4, 10)
		local p = pos + Vector3.new((n - 2) * 5, 0, rng:NextNumber(-1, 1))
		local size, rot = cyl(h, 2.4)
		part({ Shape = Enum.PartType.Cylinder, Name = "Column", Size = size, CFrame = CFrame.new(p + Vector3.new(0, h / 2, 0)) * rot, Color = vary(rng, stone, 0.06), Material = M.Sandstone }, parent)
		detail({ Size = Vector3.new(3.2, 0.8, 3.2), Position = p + Vector3.new(0, 0.4, 0), Color = shade(stone, 0.9), Material = M.Sandstone }, parent)
		if h > 7 then
			detail({ Size = Vector3.new(3.2, 0.8, 3.2), Position = p + Vector3.new(0, h + 0.4, 0), Color = shade(stone, 0.9), Material = M.Sandstone }, parent)
		end
	end
	local fallenSize, _ = cyl(7, 2.2)
	part({ Shape = Enum.PartType.Cylinder, Name = "Fallen", Size = fallenSize, CFrame = CFrame.new(pos + Vector3.new(rng:NextNumber(-4, 4), 1.1, 5)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Color = shade(stone, 0.95), Material = M.Sandstone }, parent)
end

-- ------------------------------------------------------------
--  Dekorace – krystaly, vesmír
-- ------------------------------------------------------------
local function crystalCluster(pos, rng, color, parent, light)
	for n = 1, rng:NextInteger(3, 5) do
		local h = rng:NextNumber(3, 10) * (n == 1 and 1.3 or 1)
		local w = rng:NextNumber(1.2, 2.4)
		local tilt = n == 1 and 0 or 0.5
		local cf = CFrame.new(pos) * CFrame.Angles(rng:NextNumber(-tilt, tilt), rng:NextNumber(0, 6), rng:NextNumber(-tilt, tilt))
		local col = vary(rng, color, 0.12)
		part({ Name = "Crystal", Size = Vector3.new(w, h, w), CFrame = cf * CFrame.new(0, h * 0.4, 0) * CFrame.Angles(0, math.rad(45), 0),
			Color = col, Material = M.Glass, Transparency = 0, Reflectance = 0.2, CastShadow = n == 1 }, parent)
		-- špička
		detail({ Size = Vector3.new(w * 0.7, w * 0.7, w * 0.7), CFrame = cf * CFrame.new(0, h * 0.9, 0) * CFrame.Angles(math.rad(45), math.rad(45), 0),
			Color = col:Lerp(Color3.new(1, 1, 1), 0.25), Material = M.Glass, Reflectance = 0.25 }, parent)
	end
	-- skalní podstavec
	detail({ Size = Vector3.new(5, 1.4, 5), CFrame = CFrame.new(pos + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Color = Color3.fromRGB(46, 48, 78), Material = M.Slate, CanCollide = true }, parent)
	if light then
		make("PointLight", { Color = color, Range = 14, Brightness = 0.8, Shadows = false },
			detail({ Size = Vector3.new(0.4, 0.4, 0.4), Position = pos + Vector3.new(0, 4, 0), Transparency = 1 }, parent))
	end
end

local function stalagmite(pos, rng, color, parent)
	local h = rng:NextNumber(6, 14)
	local tiers = 3
	for t = 0, tiers - 1 do
		local w = 3.4 * (1 - t / tiers) + 0.6
		local th = h / tiers
		part({ Name = "Stalagmite", Size = Vector3.new(w, th + 0.4, w), CFrame = CFrame.new(pos + Vector3.new(0, th * (t + 0.5), 0)) * CFrame.Angles(0, t * 0.7, 0),
			Color = vary(rng, color, 0.08), Material = M.Slate, CastShadow = t == 0 }, parent)
	end
end

local PLANETS = { Color3.fromRGB(255, 84, 150), Color3.fromRGB(40, 170, 255), Color3.fromRGB(255, 170, 30), Color3.fromRGB(150, 70, 255), Color3.fromRGB(60, 220, 150) }

local function planet(pos, rng, parent)
	local s = rng:NextNumber(7, 16)
	local c = pick(rng, PLANETS)
	local p = part({ Name = "Planet", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), Position = pos, Color = c, Material = M.SmoothPlastic, CanCollide = false, CastShadow = false }, parent)
	CollectionService:AddTag(p, "Float")
	-- pruh
	local band = detail({ Size = Vector3.new(s * 1.01, s * 0.22, s * 1.01), Position = pos, Color = shade(c, 0.7), Material = M.SmoothPlastic }, parent)
	make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, band)
	CollectionService:AddTag(band, "Float")
	if rng:NextNumber() < 0.6 then
		local ring = detail({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, s * 1.9, s * 1.9), CFrame = CFrame.new(pos) * CFrame.Angles(0.3, 0, 0.4),
			Color = c:Lerp(Color3.new(1, 1, 1), 0.35), Material = M.Metal }, parent)
		CollectionService:AddTag(ring, "Float")
	end
end

local function floatingRock(pos, rng, parent)
	local s = rng:NextNumber(5, 10)
	local base = Color3.fromRGB(82, 46, 132)
	local top = part({ Name = "FloatRock", Size = Vector3.new(s, s * 0.45, s), CFrame = CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Color = vary(rng, base, 0.1), Material = M.Basalt, CastShadow = false }, parent)
	CollectionService:AddTag(top, "Float")
	local bottom = detail({ Size = Vector3.new(s * 0.6, s * 0.6, s * 0.6), CFrame = top.CFrame * CFrame.new(0, -s * 0.35, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), Color = shade(base, 0.8), Material = M.Basalt }, parent)
	CollectionService:AddTag(bottom, "Float")
	local c = detail({ Size = Vector3.new(1, 2.6, 1), CFrame = top.CFrame * CFrame.new(rng:NextNumber(-1, 1), s * 0.22 + 1.2, 0) * CFrame.Angles(0, math.rad(45), 0.2),
		Color = pick(rng, PLANETS), Material = M.Glass, Reflectance = 0.2 }, parent)
	CollectionService:AddTag(c, "Float")
end

local function lamp(pos, color, parent)
	detail({ Size = Vector3.new(0.7, 8, 0.7), Position = pos + Vector3.new(0, 4, 0), Color = Color3.fromRGB(46, 44, 60), Material = M.Metal, CanCollide = true }, parent)
	detail({ Size = Vector3.new(1.6, 0.4, 1.6), Position = pos + Vector3.new(0, 8.1, 0), Color = Color3.fromRGB(46, 44, 60), Material = M.Metal }, parent)
	local bulb = detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.5, 1.5, 1.5), Position = pos + Vector3.new(0, 8.9, 0), Color = color, Material = M.Neon }, parent)
	make("PointLight", { Color = color, Range = 16, Brightness = 0.7, Shadows = false }, bulb)
end

-- ------------------------------------------------------------
--  Rozmístění dekorací v zóně
-- ------------------------------------------------------------
local function decorate(i, zone, rng, folder)
	local cx = World.ZoneCenterX(i)
	local egg = eggPosition(i)
	local function edgePos(minZ)
		minZ = minZ or 22
		for _ = 1, 40 do
			local x = cx + rng:NextNumber(-L / 2 + 8, L / 2 - 8)
			local z = rng:NextNumber(-W / 2 + 6, W / 2 - 6)
			local p = Vector3.new(x, 0, z)
			if math.abs(z) > minZ and (p - egg).Magnitude > 22 and math.abs(x - (cx - L / 2)) > 12 and (i ~= 1 or (p - Vector3.new(-L / 2 + 24, 0, 0)).Magnitude > 26) then
				return p
			end
		end
		return Vector3.new(cx, 0, W / 2 - 6)
	end
	local function hill(material, count, rMin, rMax)
		if not terrain then return end
		for _ = 1, count do
			local p = edgePos(W / 2 - 22)
			local r = rng:NextNumber(rMin, rMax)
			terrain:FillBall(Vector3.new(p.X, -r * 0.55, p.Z), r, material)
		end
	end
	local function patches(material, count)
		if not terrain then return end
		for _ = 1, count do
			local p = edgePos(16)
			terrain:FillCylinder(CFrame.new(p.X, -1, p.Z), 2, rng:NextNumber(5, 10), material)
		end
	end

	if i == 1 then
		hill(zone.Patch, 8, 7, 12)
		patches(zone.Patch, 10)
		for n = 1, 22 do roundTree(edgePos(), rng, folder) if n % 3 == 0 then pineTree(edgePos(), rng, folder) end end
		for _ = 1, 16 do bush(edgePos(12), rng, folder) end
		for _ = 1, 22 do flowerPatch(edgePos(10), rng, folder) end
		for _ = 1, 8 do rockCluster(edgePos(), rng, Color3.fromRGB(132, 128, 124), M.Rock, folder) end
		-- ploty podél cesty
		fenceLine(Vector3.new(cx - L / 2 + 50, 0, 9), Vector3.new(cx + L / 2 - 10, 0, 9), folder)
		fenceLine(Vector3.new(cx - L / 2 + 50, 0, -9), Vector3.new(cx - 10, 0, -9), folder)
		fenceLine(Vector3.new(cx + 10, 0, -9), Vector3.new(cx + L / 2 - 10, 0, -9), folder)
	elseif i == 2 then
		hill(M.Sand, 12, 8, 14)
		pyramid(Vector3.new(cx + 40, 0, 50), 36, folder)
		pyramid(Vector3.new(cx - 20, 0, 58), 22, folder)
		for _ = 1, 3 do ruin(edgePos(), rng, folder) end
		for _ = 1, 16 do cactus(edgePos(), rng, folder) end
		for _ = 1, 8 do palm(edgePos(), rng, folder) end
		for _ = 1, 12 do rockCluster(edgePos(), rng, Color3.fromRGB(196, 118, 62), M.Sandstone, folder, 1.4) end
	elseif i == 3 then
		patches(zone.Patch, 14)
		hill(M.Rock, 8, 7, 12)
		local cols = { Color3.fromRGB(20, 196, 255), Color3.fromRGB(150, 50, 255), Color3.fromRGB(0, 214, 170), Color3.fromRGB(255, 60, 200) }
		for n = 1, 24 do crystalCluster(edgePos(), rng, pick(rng, cols), folder, n % 6 == 0) end
		for _ = 1, 14 do stalagmite(edgePos(), rng, Color3.fromRGB(58, 60, 96), folder) end
		for _ = 1, 10 do rockCluster(edgePos(), rng, Color3.fromRGB(64, 66, 102), M.Slate, folder, 1.6) end
	else
		patches(zone.Patch, 10)
		hill(M.Basalt, 8, 7, 12)
		local cols = { Color3.fromRGB(210, 60, 255), Color3.fromRGB(70, 110, 255), Color3.fromRGB(255, 70, 170) }
		for n = 1, 16 do crystalCluster(edgePos(), rng, pick(rng, cols), folder, n % 5 == 0) end
		for _ = 1, 8 do
			planet(Vector3.new(cx + rng:NextNumber(-L / 2, L / 2), rng:NextNumber(45, 85), rng:NextNumber(-W / 2, W / 2)), rng, folder)
		end
		for _ = 1, 10 do
			floatingRock(Vector3.new(cx + rng:NextNumber(-L / 2, L / 2), rng:NextNumber(16, 34), rng:NextNumber(-W / 2 + 10, W / 2 - 10)), rng, folder)
		end
		for _ = 1, 30 do
			local p = detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(0.6, 0.6, 0.6),
				Position = Vector3.new(cx + rng:NextNumber(-L / 2, L / 2), rng:NextNumber(10, 44), rng:NextNumber(-W / 2, W / 2)),
				Color = Color3.fromRGB(255, 236, 140), Material = M.Neon }, folder)
			CollectionService:AddTag(p, "Float")
		end
	end
	-- lampy podél cesty
	local lampColor = (i == 1 or i == 2) and Color3.fromRGB(255, 196, 90) or zone.Accent
	for n = 1, 3 do
		lamp(Vector3.new(cx - L / 2 + n * (L / 4) + 6, 0, (n % 2 == 0) and 11 or -11), lampColor, folder)
	end
end

-- ------------------------------------------------------------
--  Vajíčko na podstavci s tabulkou šancí
-- ------------------------------------------------------------
local function buildEgg(i, zone, folder)
	local pos = eggPosition(i)
	local egg = zone.Egg
	local model = make("Model", { Name = "EggStand" .. i }, folder)
	local accent = zone.Accent
	local stone = Color3.fromRGB(236, 232, 226)

	local s1, r = cyl(1.6, 20)
	part({ Shape = Enum.PartType.Cylinder, Size = s1, CFrame = CFrame.new(pos + Vector3.new(0, 0.6, 0)) * r, Color = shade(stone, 0.85), Material = M.Cobblestone }, model)
	local s2 = cyl(1.4, 16)
	part({ Shape = Enum.PartType.Cylinder, Size = s2, CFrame = CFrame.new(pos + Vector3.new(0, 1.9, 0)) * r, Color = stone, Material = M.Marble }, model)
	local s3 = cyl(0.5, 16.6)
	detail({ Shape = Enum.PartType.Cylinder, Size = s3, CFrame = CFrame.new(pos + Vector3.new(0, 2.4, 0)) * r, Color = accent, Material = M.SmoothPlastic }, model)
	local s4 = cyl(2.2, 9)
	part({ Shape = Enum.PartType.Cylinder, Size = s4, CFrame = CFrame.new(pos + Vector3.new(0, 3.6, 0)) * r, Color = shade(accent, 0.75), Material = M.Granite }, model)
	local s5 = cyl(0.4, 10)
	detail({ Shape = Enum.PartType.Cylinder, Size = s5, CFrame = CFrame.new(pos + Vector3.new(0, 4.8, 0)) * r, Color = Color3.fromRGB(255, 196, 30), Material = M.Foil }, model)
	-- sloupky se zlatými koulemi
	for n = 0, 3 do
		local a = n / 4 * math.pi * 2 + math.pi / 4
		local p = pos + Vector3.new(math.cos(a) * 8.6, 0, math.sin(a) * 8.6)
		local ps = cyl(5, 1.2)
		part({ Shape = Enum.PartType.Cylinder, Size = ps, CFrame = CFrame.new(p + Vector3.new(0, 4.6, 0)) * r, Color = stone, Material = M.Marble }, model)
		detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(1.8, 1.8, 1.8), Position = p + Vector3.new(0, 7.6, 0), Color = Color3.fromRGB(255, 196, 30), Material = M.Foil }, model)
	end

	local eggPart = part({ Name = "Egg", Size = Vector3.new(7, 9, 7), Position = pos + Vector3.new(0, 9.4, 0), Color = egg.Color, Material = M.SmoothPlastic, CanCollide = false, Reflectance = 0.05 }, model)
	make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, eggPart)
	make("PointLight", { Color = egg.Color, Range = 12, Brightness = 0.6, Shadows = false }, eggPart)
	make("ParticleEmitter", { Rate = 3, Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) }), Color = ColorSequence.new(accent), LightEmission = 0.2 }, eggPart)
	eggPart:SetAttribute("Zone", i)
	eggPart:SetAttribute("Home", eggPart.CFrame)
	CollectionService:AddTag(eggPart, "EggBob")

	local prompt = make("ProximityPrompt", {
		Name = "HatchPrompt", ActionText = "Hatch", ObjectText = egg.Name .. "  💰" .. Format.Short(egg.Price),
		KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0, MaxActivationDistance = 16, RequiresLineOfSight = false,
	}, eggPart)
	prompt:SetAttribute("Zone", i)

	-- Tabulka s mazlíčky a šancemi (plné barvy)
	local bb = make("BillboardGui", { Size = UDim2.new(16, 0, 9, 0), StudsOffset = Vector3.new(0, 10.5, 0), AlwaysOnTop = false, MaxDistance = 140, LightInfluence = 0 }, eggPart)
	local panel = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = shade(accent, 0.45), BackgroundTransparency = 0 }, bb)
	make("UICorner", { CornerRadius = UDim.new(0.08, 0) }, panel)
	make("UIStroke", { Thickness = 4, Color = Color3.fromRGB(28, 18, 48), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
	hueGradient(panel, shade(accent, 0.55))
	strokeText({ Text = egg.Name, Size = UDim2.fromScale(0.9, 0.2), Position = UDim2.fromScale(0.05, 0.03) }, panel)
	strokeText({ Text = "💰 " .. Format.Short(egg.Price), TextColor3 = Color3.fromRGB(255, 214, 40), Size = UDim2.fromScale(0.6, 0.14), Position = UDim2.fromScale(0.2, 0.22) }, panel)
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.94, 0.56), Position = UDim2.fromScale(0.03, 0.4) }, panel)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0.015, 0) }, row)
	local n = #egg.Pets
	for idx, entry in ipairs(egg.Pets) do
		local pet = Config.Pets[entry[1]]
		local rar = Config.Rarities[pet.Rarity]
		local card = make("Frame", { LayoutOrder = idx, Size = UDim2.fromScale(1 / n - 0.015, 1), BackgroundColor3 = rar.Color }, row)
		make("UICorner", { CornerRadius = UDim.new(0.15, 0) }, card)
		make("UIStroke", { Thickness = 2.5, Color = Color3.fromRGB(28, 18, 48), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
		hueGradient(card, rar.Color)
		make("TextLabel", { BackgroundTransparency = 1, Text = pet.Emoji, TextScaled = true, Size = UDim2.fromScale(0.9, 0.62), Position = UDim2.fromScale(0.05, 0.03), Font = FONT }, card)
		strokeText({ Text = Format.Chance(entry[2]), Size = UDim2.fromScale(0.94, 0.3), Position = UDim2.fromScale(0.03, 0.66) }, card)
	end

	World.Eggs[i] = eggPart
end

-- ------------------------------------------------------------
--  Brána do další zóny – kamenná hradba s obloukem
-- ------------------------------------------------------------
local function buildGate(i, zone, folder)
	local gx = World.ZoneCenterX(i) - L / 2
	local model = make("Model", { Name = "Gate" .. i }, folder)
	model:SetAttribute("Zone", i)
	local stone = Color3.fromRGB(150, 144, 140)
	if i == 3 then stone = Color3.fromRGB(86, 90, 130) elseif i == 4 then stone = Color3.fromRGB(96, 70, 140) end
	local opening = 26
	local wallH = 14

	-- hradba po obou stranách oblouku
	local sideLen = (W - opening) / 2 - 6
	for side = -1, 1, 2 do
		local zc = side * (opening / 2 + 6 + sideLen / 2)
		part({ Name = "Rampart", Size = Vector3.new(5, wallH, sideLen), Position = Vector3.new(gx, wallH / 2, zc), Color = stone, Material = M.Cobblestone }, model)
		part({ Name = "Walkway", Size = Vector3.new(6, 1, sideLen), Position = Vector3.new(gx, wallH + 0.5, zc), Color = shade(stone, 0.85), Material = M.Slate }, model)
		local count = math.floor(sideLen / 6)
		for n = 0, count - 1 do
			detail({ Name = "Merlon", Size = Vector3.new(6, 2.4, 3), Position = Vector3.new(gx, wallH + 2.2, zc - sideLen / 2 + 3 + n * 6), Color = shade(stone, 0.95), Material = M.Cobblestone }, model)
		end
		-- vlajka
		local flagPos = Vector3.new(gx, wallH + 1, zc)
		detail({ Size = Vector3.new(0.4, 9, 0.4), Position = flagPos + Vector3.new(0, 4.5, 0), Color = Color3.fromRGB(60, 50, 40), Material = M.Wood }, model)
		detail({ Size = Vector3.new(0.2, 3, 5), Position = flagPos + Vector3.new(0, 7.4, 2.6), Color = zone.Accent, Material = M.Fabric }, model)
	end
	-- věže u oblouku
	for side = -1, 1, 2 do
		local z = side * (opening / 2 + 3)
		part({ Name = "Tower", Size = Vector3.new(9, 26, 6), Position = Vector3.new(gx, 13, z), Color = shade(stone, 1.05), Material = M.Cobblestone }, model)
		part({ Name = "TowerCap", Size = Vector3.new(10, 2, 7), Position = Vector3.new(gx, 27, z), Color = shade(stone, 0.8), Material = M.Slate }, model)
		detail({ Name = "Gem", Size = Vector3.new(2.6, 2.6, 2.6), CFrame = CFrame.new(gx, 30, z) * CFrame.Angles(math.rad(45), 0, math.rad(45)), Color = zone.Accent, Material = M.Glass, Reflectance = 0.2 }, model)
	end
	-- oblouk nad průchodem
	part({ Name = "Arch", Size = Vector3.new(7, 4, opening + 12), Position = Vector3.new(gx, 24, 0), Color = shade(stone, 0.95), Material = M.Cobblestone }, model)
	detail({ Name = "ArchTrim", Size = Vector3.new(7.4, 1, opening + 12.4), Position = Vector3.new(gx, 22, 0), Color = zone.Accent, Material = M.SmoothPlastic }, model)

	-- zavřená vrata (klient je skryje, když máš zónu odemčenou)
	part({ Name = "Wall", Size = Vector3.new(1.6, 22, opening), Position = Vector3.new(gx, 11, 0), Color = shade(zone.Accent, 0.8), Material = M.Glass, Transparency = 0, Reflectance = 0.1, CanCollide = true }, model)

	local anchor = part({ Name = "PromptAnchor", Size = Vector3.new(1, 1, 1), Position = Vector3.new(gx - 3, 4, 0), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }, model)
	local prompt = make("ProximityPrompt", {
		Name = "UnlockPrompt", ActionText = "Unlock", ObjectText = zone.Name .. "  💰" .. Format.Short(zone.Price),
		KeyboardKeyCode = Enum.KeyCode.E, HoldDuration = 0.3, MaxActivationDistance = 22, RequiresLineOfSight = false,
	}, anchor)
	prompt:SetAttribute("Zone", i)

	local bb = make("BillboardGui", { Name = "Label", Size = UDim2.new(24, 0, 9, 0), StudsOffset = Vector3.new(-2, 12, 0), MaxDistance = 220, LightInfluence = 0 }, anchor)
	local plate = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = shade(zone.Accent, 0.55), BackgroundTransparency = 0 }, bb)
	make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, plate)
	make("UIStroke", { Thickness = 4, Color = Color3.fromRGB(28, 18, 48), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, plate)
	hueGradient(plate, shade(zone.Accent, 0.65))
	strokeText({ Text = "🔒 " .. zone.Emoji .. " " .. zone.Name, Size = UDim2.fromScale(0.92, 0.48), Position = UDim2.fromScale(0.04, 0.06) }, plate)
	strokeText({ Text = "💰 " .. Format.Short(zone.Price), TextColor3 = Color3.fromRGB(255, 214, 40), Size = UDim2.fromScale(0.7, 0.36), Position = UDim2.fromScale(0.15, 0.56) }, plate)

	World.Gates[i] = model
end

-- ------------------------------------------------------------
--  Mince
-- ------------------------------------------------------------
function World.SpawnCoin(i, rng)
	local zone = Config.Zones[i]
	local cx = World.ZoneCenterX(i)
	local egg = eggPosition(i)
	local x, z
	for _ = 1, 20 do
		x = cx + rng:NextNumber(-L / 2 + 10, L / 2 - 8)
		z = rng:NextNumber(-W / 2 + 24, W / 2 - 24)
		if (Vector3.new(x, 0, z) - egg).Magnitude > 14 then break end
	end

	local isChest = rng:NextNumber() < Config.ChestChance
	local p
	local flags = { CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false }
	local function with(props)
		for k, v in pairs(flags) do props[k] = v end
		return props
	end
	if isChest then
		p = part(with({ Name = "Chest", Size = Vector3.new(4, 2.6, 2.8), CFrame = CFrame.new(x, 1.3, z) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			Color = Color3.fromRGB(150, 86, 40), Material = M.WoodPlanks }), coinFolder)
		p.CastShadow = true
		local lid = part(with({ Name = "Lid", Size = Vector3.new(4.1, 0.9, 2.9), CFrame = p.CFrame * CFrame.new(0, 1.7, 0), Color = Color3.fromRGB(128, 72, 34), Material = M.WoodPlanks }), p)
		lid.Name = "Lid"
		local band = part(with({ Name = "Trim", Size = Vector3.new(4.25, 0.45, 3.05), CFrame = p.CFrame * CFrame.new(0, 1.15, 0), Color = Color3.fromRGB(255, 192, 24), Material = M.Foil }), p)
		band.Name = "Trim"
		part(with({ Name = "Lock", Size = Vector3.new(0.8, 1, 0.3), CFrame = p.CFrame * CFrame.new(0, 1, -1.5), Color = Color3.fromRGB(255, 192, 24), Material = M.Foil }), p)
		make("Sparkles", { SparkleColor = Color3.fromRGB(255, 210, 70) }, p)
		p:SetAttribute("Value", zone.CoinValue * Config.ChestMultiplier)
		CollectionService:AddTag(p, "ChestBob")
	elseif zone.Pickup == "Gem" then
		p = part(with({ Name = "Gem", Size = Vector3.new(1.9, 1.9, 1.9), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(0, 190, 255),
			Material = M.Glass, Transparency = 0, Reflectance = 0.25 }), coinFolder)
		p:SetAttribute("Value", zone.CoinValue)
		CollectionService:AddTag(p, "Spin")
	elseif zone.Pickup == "Star" then
		p = part(with({ Name = "Star", Shape = Enum.PartType.Ball, Size = Vector3.new(2.3, 2.3, 2.3), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(255, 70, 200),
			Material = M.SmoothPlastic, Reflectance = 0.15 }), coinFolder)
		p:SetAttribute("Value", zone.CoinValue)
		CollectionService:AddTag(p, "Spin")
	else
		p = part(with({ Name = "Coin", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.55, 2.8, 2.8), CFrame = CFrame.new(x, 2, z), Color = Color3.fromRGB(255, 186, 18),
			Material = M.Foil }), coinFolder)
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
--  Spawn náměstí a nápis
-- ------------------------------------------------------------
local function buildSpawn()
	local spawnPos = Vector3.new(-L / 2 + 24, 0, 0)
	local plaza = make("Folder", { Name = "Spawn" }, mapFolder)
	local r = select(2, cyl(1, 1))
	local s1 = cyl(0.8, 32)
	part({ Shape = Enum.PartType.Cylinder, Size = s1, CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.2, 0)) * r, Color = Color3.fromRGB(160, 150, 140), Material = M.Cobblestone }, plaza)
	local s2 = cyl(0.9, 22)
	part({ Shape = Enum.PartType.Cylinder, Size = s2, CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.3, 0)) * r, Color = Color3.fromRGB(240, 236, 228), Material = M.Marble }, plaza)
	local s3 = cyl(0.95, 14)
	part({ Shape = Enum.PartType.Cylinder, Size = s3, CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.35, 0)) * r, Color = Color3.fromRGB(255, 186, 18), Material = M.Foil }, plaza)
	local s4 = cyl(1, 11)
	part({ Shape = Enum.PartType.Cylinder, Size = s4, CFrame = CFrame.new(spawnPos + Vector3.new(0, 0.4, 0)) * r, Color = Color3.fromRGB(230, 56, 80), Material = M.SmoothPlastic }, plaza)
	for n = 0, 3 do
		local a = n / 4 * math.pi * 2 + math.pi / 4
		lamp(spawnPos + Vector3.new(math.cos(a) * 14, 0, math.sin(a) * 14), Color3.fromRGB(255, 196, 90), plaza)
		bush(spawnPos + Vector3.new(math.cos(a + 0.4) * 17, 0, math.sin(a + 0.4) * 17), Random.new(n), plaza)
	end

	local spawn = make("SpawnLocation", { Name = "Spawn", Anchored = true, Size = Vector3.new(12, 1, 12), Position = spawnPos + Vector3.new(0, 0.3, 0),
		Transparency = 1, CanCollide = false, Neutral = true, Duration = 0 }, mapFolder)
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.CFrame = CFrame.new(spawn.Position) * CFrame.Angles(0, -math.pi / 2, 0) -- hráč kouká směrem k zónám
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end

	-- Velký nápis hry na dřevěné ceduli
	local signCF = CFrame.lookAt(Vector3.new(-L / 2 + 62, 15, 52), Vector3.new(spawnPos.X, 15, spawnPos.Z))
	local frame = part({ Name = "SignFrame", Size = Vector3.new(47, 17, 1.4), CFrame = signCF * CFrame.new(0, 0, 0.6), Color = Color3.fromRGB(120, 72, 36), Material = M.WoodPlanks }, plaza)
	local sign = part({ Name = "Sign", Size = Vector3.new(44, 14, 1), CFrame = signCF, Color = Color3.fromRGB(255, 140, 30), Material = M.SmoothPlastic }, plaza)
	for side = -1, 1, 2 do
		part({ Size = Vector3.new(2.2, 24, 2.2), CFrame = signCF * CFrame.new(side * 22, -4, 1.2), Color = Color3.fromRGB(104, 62, 30), Material = M.Wood }, plaza)
		detail({ Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = signCF * CFrame.new(side * 22, 9, 1.2), Color = Color3.fromRGB(255, 186, 18), Material = M.Foil }, plaza)
	end
	frame.CastShadow = true
	local sg = make("SurfaceGui", { Face = Enum.NormalId.Front, CanvasSize = Vector2.new(880, 280), LightInfluence = 0.15 }, sign)
	local bg = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 120, 30) }, sg)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 160, 30), Color3.fromRGB(226, 40, 96)) }, bg)
	make("UIStroke", { Thickness = 14, Color = Color3.fromRGB(255, 200, 40), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bg)
	local title = strokeText({ Text = Config.GameName, Size = UDim2.fromScale(0.92, 0.6), Position = UDim2.fromScale(0.04, 0.08) }, bg)
	title:FindFirstChildOfClass("UIStroke").Thickness = 8
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 220, 90)) }, title)
	strokeText({ Text = "Collect coins • Hatch pets • Rebirth!", Size = UDim2.fromScale(0.8, 0.22), Position = UDim2.fromScale(0.1, 0.7), TextColor3 = Color3.fromRGB(255, 246, 214) }, bg)

	return spawn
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
	terrain = workspace:FindFirstChildOfClass("Terrain")

	local zoneCount = #Config.Zones
	local totalLen = zoneCount * L
	setupTerrainColors()

	-- Moře okolo ostrovů
	local seaCenter = CFrame.new(totalLen / 2 - L / 2, -10, 0)
	if terrain then
		terrain:FillBlock(seaCenter * CFrame.new(0, -12, 0), Vector3.new(totalLen + 700, 10, W + 700), M.Sand)
		terrain:FillBlock(seaCenter, Vector3.new(totalLen + 700, 14, W + 700), Enum.Material.Water)
	else
		part({ Name = "Sea", Size = Vector3.new(totalLen + 700, 1, W + 700), CFrame = seaCenter * CFrame.new(0, 6, 0), Color = Color3.fromRGB(14, 150, 205), Material = M.SmoothPlastic, CanCollide = false })
	end

	for i, zone in ipairs(Config.Zones) do
		local folder = make("Folder", { Name = "Zone" .. i }, mapFolder)
		buildZoneGround(i, zone, folder)
		decorate(i, zone, Random.new(1000 + i), folder)
		buildEgg(i, zone, folder)
		if i > 1 then buildGate(i, zone, folder) end
	end
	part({ Name = "EndBarrier", Size = Vector3.new(2, 60, W), Position = Vector3.new(-L / 2 - 1, 30, 0), Transparency = 1, CanQuery = false, CanTouch = false })
	part({ Name = "EndBarrier", Size = Vector3.new(2, 60, W), Position = Vector3.new(totalLen - L / 2 + 1, 30, 0), Transparency = 1, CanQuery = false, CanTouch = false })

	local spawn = buildSpawn()

	-- Malé ostrůvky s palmami
	local rng = Random.new(77)
	local islands = make("Folder", { Name = "Islands" }, mapFolder)
	for _ = 1, 10 do
		local ix = rng:NextNumber(-L / 2 - 200, totalLen + 100)
		local iz = (rng:NextNumber() < 0.5 and -1 or 1) * rng:NextNumber(W / 2 + 50, W / 2 + 240)
		local s = rng:NextNumber(10, 20)
		if terrain then
			terrain:FillBall(Vector3.new(ix, -9, iz), s, M.Sand)
			terrain:FillBall(Vector3.new(ix, -10, iz), s * 0.7, M.Grass)
			palm(Vector3.new(ix, s - 9 - 1.5, iz), rng, islands)
		else
			part({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(8, s * 2, s * 2), CFrame = CFrame.new(ix, -5, iz) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(240, 190, 92), Material = M.Sand }, islands)
			palm(Vector3.new(ix, -1, iz), rng, islands)
		end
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
