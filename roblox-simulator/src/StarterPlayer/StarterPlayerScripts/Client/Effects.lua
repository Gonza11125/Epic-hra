-- ============================================================
--  Effects – „juice“: létající mince, otevírání vajíček,
--  konfety, bannery a oznámení. Tohle dělá hru zábavnou.
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.UI)

local Effects = {}

local App
local toastHolder
local overlay
local hatchQueue = {}
local hatching = false

function Effects.Init(app)
	App = app

	toastHolder = UI.new("Frame", {
		Name = "Toasts", BackgroundTransparency = 1, Size = UDim2.new(0, 520, 0, 300), Position = UDim2.new(0.5, 0, 0, 74),
		AnchorPoint = Vector2.new(0.5, 0), ZIndex = 50, Parent = App.Root,
	})
	UI.new("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = toastHolder })

	overlay = UI.new("Frame", { Name = "Overlay", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 80, Parent = App.Root })
end

-- ------------------------------------------------------------
--  Oznámení
-- ------------------------------------------------------------
local toastOrder = 0
function Effects.Notify(text, kind)
	local color = UI.Colors.Blue
	if kind == "error" then color = UI.Colors.Red
	elseif kind == "success" then color = UI.Colors.Green
	elseif kind == "gold" then color = UI.Colors.Gold end

	toastOrder = toastOrder + 1
	local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 480, 0, 50), LayoutOrder = toastOrder, Parent = toastHolder })
	local panel = UI.Panel({ Color = color, Size = UDim2.fromScale(1, 1), Parent = holder, Corner = UDim.new(0, 16), StrokeSize = 4, Gloss = true })
	local scale = UI.new("UIScale", { Scale = 0.3, Parent = panel })
	UI.Text({ Text = text, Size = UDim2.new(1, -24, 0.68, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = panel, MaxText = 28 })
	UI.tween(scale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	if kind == "error" then
		App.Play("Error")
		task.spawn(function()
			for i = 1, 4 do
				panel.Position = UDim2.fromOffset((i % 2 == 0) and 6 or -6, 0)
				task.wait(0.04)
			end
			panel.Position = UDim2.new()
		end)
	end
	task.delay(2.6, function()
		local t = UI.tween(scale, 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		t.Completed:Wait()
		holder:Destroy()
	end)
	local children = 0
	for _, c in ipairs(toastHolder:GetChildren()) do
		if c:IsA("Frame") then children = children + 1 end
	end
	if children > 4 then
		for _, c in ipairs(toastHolder:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() break end
		end
	end
end

-- ------------------------------------------------------------
--  Konfety
-- ------------------------------------------------------------
function Effects.Confetti(count)
	local colors = { UI.Colors.Gold, UI.Colors.Pink, UI.Colors.Blue, UI.Colors.Green, UI.Colors.Purple, UI.Colors.Orange }
	local scale = App.GetScale and App.GetScale() or 1
	local size = App.Root.AbsoluteSize / scale
	for _ = 1, count or 60 do
		local w = math.random(8, 16)
		local piece = UI.new("Frame", {
			BackgroundColor3 = colors[math.random(1, #colors)], BorderSizePixel = 0, Size = UDim2.fromOffset(w, w * 0.6),
			Position = UDim2.fromOffset(math.random(0, size.X), -20), Rotation = math.random(0, 360), ZIndex = 95, Parent = overlay,
		})
		UI.corner(piece, UDim.new(0, 3))
		local time = math.random(18, 32) / 10
		UI.tween(piece, time, {
			Position = UDim2.fromOffset(piece.Position.X.Offset + math.random(-160, 160), size.Y + 40),
			Rotation = piece.Rotation + math.random(-720, 720),
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(time, function() piece:Destroy() end)
	end
end

-- ------------------------------------------------------------
--  Velký banner uprostřed (Level up, Rebirth, nová zóna…)
-- ------------------------------------------------------------
function Effects.Banner(title, subtitle, color, emoji)
	color = color or UI.Colors.Gold
	local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(620, 170), Position = UDim2.fromScale(0.5, 0.3), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 90, Parent = overlay })
	local scale = UI.new("UIScale", { Scale = 0, Parent = holder })
	local rays = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(500, 500), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 90, Parent = holder })
	for i = 1, 10 do
		local r = UI.new("Frame", { BackgroundColor3 = color, BackgroundTransparency = 0.25, BorderSizePixel = 0, Size = UDim2.new(0, 34, 1, 0), Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 18, ZIndex = 90, Parent = rays })
		UI.new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }), Parent = r })
	end
	local t = UI.Text({ Text = (emoji and (emoji .. " ") or "") .. title, TextColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0.55, 0), ZIndex = 92, Stroke = 5, Parent = holder, MaxText = 72 })
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), color), Parent = t })
	if subtitle then
		UI.Text({ Text = subtitle, Size = UDim2.new(0.9, 0, 0.3, 0), Position = UDim2.fromScale(0.05, 0.6), ZIndex = 92, Stroke = 3.5, Parent = holder, MaxText = 40 })
	end
	UI.tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	local spin = RunService.RenderStepped:Connect(function(dt)
		rays.Rotation = rays.Rotation + dt * 30
	end)
	task.delay(2.4, function()
		local tw = UI.tween(scale, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tw.Completed:Wait()
		spin:Disconnect()
		holder:Destroy()
	end)
end

-- ------------------------------------------------------------
--  Sebrané mince: „+123“ ve světě a mince létající do počítadla
-- ------------------------------------------------------------
local lastCoinSound = 0
function Effects.CoinsCollected(list)
	local camera = workspace.CurrentCamera
	local target = App.CoinTarget and App.CoinTarget.AbsolutePosition + App.CoinTarget.AbsoluteSize / 2
	for i, entry in ipairs(list) do
		local pos, amount, isChest = entry[1], entry[2], entry[3]
		if i <= 6 then
			-- plovoucí číslo ve světě
			local anchor = Instance.new("Part")
			anchor.Anchored = true
			anchor.CanCollide = false
			anchor.CanQuery = false
			anchor.CanTouch = false
			anchor.Transparency = 1
			anchor.Size = Vector3.new(0.2, 0.2, 0.2)
			anchor.Position = pos
			anchor.Parent = workspace.CurrentCamera
			local bb = UI.new("BillboardGui", { Size = UDim2.fromOffset(isChest and 220 or 140, isChest and 70 or 46), StudsOffset = Vector3.new(0, 1, 0), AlwaysOnTop = true, Adornee = anchor, Parent = anchor })
			local label = UI.Text({ Text = "+" .. Format.Short(amount), TextColor3 = isChest and UI.Colors.Gold or Color3.fromRGB(255, 240, 130), Size = UDim2.fromScale(1, 1), Stroke = 3, Parent = bb })
			UI.tween(bb, 0.9, { StudsOffset = Vector3.new(0, 5, 0) }, Enum.EasingStyle.Quad)
			task.delay(0.45, function()
				UI.tween(label, 0.45, { TextTransparency = 1 })
				local s = label:FindFirstChildOfClass("UIStroke")
				if s then UI.tween(s, 0.45, { Transparency = 1 }) end
			end)
			task.delay(1, function() anchor:Destroy() end)

			-- mince letící do HUD
			if target and App.FxGui then
				local screen, onScreen = camera:WorldToViewportPoint(pos)
				if onScreen then
					local flyer = UI.new("TextLabel", {
						BackgroundTransparency = 1, Text = isChest and "💎" or "💰", TextScaled = true, Size = UDim2.fromOffset(34, 34),
						Position = UDim2.fromOffset(screen.X, screen.Y), AnchorPoint = Vector2.new(0.5, 0.5), Parent = App.FxGui,
					})
					local mid = UDim2.fromOffset(screen.X + math.random(-60, 60), screen.Y - math.random(40, 110))
					local up = UI.tween(flyer, 0.22, { Position = mid, Size = UDim2.fromOffset(44, 44) }, Enum.EasingStyle.Quad)
					up.Completed:Connect(function()
						local fly = UI.tween(flyer, 0.45, { Position = UDim2.fromOffset(target.X, target.Y), Size = UDim2.fromOffset(24, 24) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
						fly.Completed:Connect(function()
							flyer:Destroy()
							if App.BumpCoins then App.BumpCoins() end
						end)
					end)
				end
			end
		end
	end
	if os.clock() - lastCoinSound > 0.06 then
		lastCoinSound = os.clock()
		App.Play("Coin", 0.9 + math.random() * 0.3)
	end
end

-- ------------------------------------------------------------
--  Líhnutí vajíčka
-- ------------------------------------------------------------
local function playHatch(info)
	hatching = true
	local pet = Config.Pets[info.Pet]
	local rarity = Config.Rarities[pet.Rarity]
	local zone = Config.Zones[info.Zone] or Config.Zones[1]
	local eggColor = zone.Egg.Color

	local layer = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 85, Parent = overlay, Active = true })
	UI.tween(layer, 0.25, { BackgroundTransparency = 0.45 })

	-- vajíčko nakreslené z rámečků
	local egg = UI.new("Frame", { BackgroundColor3 = eggColor, Size = UDim2.fromOffset(190, 240), Position = UDim2.fromScale(0.5, 1.4), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 86, Parent = layer })
	UI.corner(egg, UDim.new(0.5, 0))
	UI.stroke(egg, 6, UI.Colors.Ink, true)
	UI.fill(egg, eggColor, 60)
	local spots = { { 0.25, 0.3, 40 }, { 0.65, 0.22, 28 }, { 0.6, 0.6, 46 }, { 0.22, 0.68, 30 } }
	for _, s in ipairs(spots) do
		local spot = UI.new("Frame", { BackgroundColor3 = UI.darken(eggColor, 0.72), Size = UDim2.fromOffset(s[3], s[3]), Position = UDim2.fromScale(s[1], s[2]), ZIndex = 87, Parent = egg })
		UI.corner(spot, UDim.new(1, 0))
	end
	local shine = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, Size = UDim2.fromOffset(28, 56), Position = UDim2.fromScale(0.2, 0.12), Rotation = 20, ZIndex = 88, Parent = egg })
	UI.corner(shine, UDim.new(1, 0))

	App.Play("Hatch")
	local rise = UI.tween(egg, 0.45, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
	rise.Completed:Wait()

	-- třesení, čím dál rychlejší
	local shakes = { 0.16, 0.14, 0.12, 0.1, 0.08, 0.07, 0.06, 0.05, 0.05, 0.04 }
	for i, d in ipairs(shakes) do
		local angle = (i % 2 == 0) and 16 or -16
		UI.tween(egg, d, { Rotation = angle, Size = UDim2.fromOffset(190 + i * 4, 240 + i * 5) }, Enum.EasingStyle.Sine)
		task.wait(d)
	end

	local flash = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ZIndex = 99, Parent = layer })
	egg:Destroy()
	UI.tween(flash, 0.5, { BackgroundTransparency = 1 })
	App.Play("Success")

	-- odhalení mazlíčka
	local stage = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(600, 600), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 86, Parent = layer })
	local rays = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 86, Parent = stage })
	local rayColor = pet.Rarity == "Secret" and Color3.fromRGB(255, 255, 255) or rarity.Color
	for i = 1, 12 do
		local r = UI.new("Frame", { BackgroundColor3 = rayColor, BackgroundTransparency = 0.15, BorderSizePixel = 0, Size = UDim2.new(0, 46, 1, 0), Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 15, ZIndex = 86, Parent = rays })
		UI.new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = r })
	end
	local glow = UI.new("Frame", { BackgroundColor3 = rayColor, BackgroundTransparency = 0, Size = UDim2.fromOffset(230, 230), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 87, Parent = stage })
	UI.corner(glow, UDim.new(1, 0))
	UI.fill(glow, rayColor)
	UI.stroke(glow, 6, UI.Colors.Ink, true)
	local ring = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), ZIndex = 87, Parent = glow })
	UI.corner(ring, UDim.new(1, 0))
	UI.stroke(ring, 4, UI.lighten(rayColor, 0.35), true)

	local petLabel = UI.new("TextLabel", { BackgroundTransparency = 1, Text = pet.Emoji, TextScaled = true, Size = UDim2.fromOffset(200, 200), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 88, Parent = stage })
	local petScale = UI.new("UIScale", { Scale = 0, Parent = petLabel })
	UI.tween(petScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)

	local rarityText = UI.Text({ Text = string.upper(pet.Rarity), TextColor3 = rarity.Color, Size = UDim2.fromOffset(500, 50), Position = UDim2.new(0.5, 0, 0.5, -170), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 90, Stroke = 4, Parent = stage, MaxText = 52 })
	if pet.Rarity == "Secret" then
		rarityText.TextColor3 = Color3.new(1, 1, 1)
		UI.new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 230, 60)), ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 90, 255)) }), Parent = rarityText })
	end
	UI.Text({ Text = info.Pet, Size = UDim2.fromOffset(500, 56), Position = UDim2.new(0.5, 0, 0.5, 140), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 90, Stroke = 4, Parent = stage, MaxText = 56 })
	UI.Text({ Text = "+" .. Format.Mult(pet.Bonus):sub(2) .. "x Coins", TextColor3 = UI.Colors.Gold, Size = UDim2.fromOffset(400, 38), Position = UDim2.new(0.5, 0, 0.5, 190), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 90, Stroke = 3, Parent = stage })
	if info.New then
		local newTag = UI.Panel({ Color = UI.Colors.Red, Size = UDim2.fromOffset(110, 44), Position = UDim2.new(0.5, 90, 0.5, -90), AnchorPoint = Vector2.new(0.5, 0.5), Parent = stage })
		newTag.ZIndex = 91
		newTag.Rotation = 14
		UI.Text({ Text = "NEW!", Size = UDim2.fromScale(0.85, 0.75), Position = UDim2.fromScale(0.075, 0.125), ZIndex = 92, Parent = newTag })
	end

	local rarityIndex = table.find(Config.RarityOrder, pet.Rarity) or 1
	if rarityIndex >= 4 then
		Effects.Confetti(40 + rarityIndex * 15)
	end

	local spin = RunService.RenderStepped:Connect(function(dt)
		rays.Rotation = rays.Rotation + dt * 40
		petLabel.Rotation = math.sin(os.clock() * 3) * 6
	end)

	local closed = false
	local function close()
		if closed then return end
		closed = true
		local t = UI.tween(layer, 0.25, { BackgroundTransparency = 1 })
		UI.tween(petScale, 0.2, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		stage.Visible = false
		t.Completed:Wait()
		spin:Disconnect()
		layer:Destroy()
		hatching = false
		if #hatchQueue > 0 then
			task.spawn(playHatch, table.remove(hatchQueue, 1))
		end
	end
	task.wait(0.6)
	local btn = UI.new("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 100, Parent = layer })
	btn.Activated:Connect(close)
	task.delay(2.2, close)
end

function Effects.Hatch(info)
	if hatching then
		if #hatchQueue < 3 then table.insert(hatchQueue, info) end
		return
	end
	task.spawn(playHatch, info)
end

return Effects
