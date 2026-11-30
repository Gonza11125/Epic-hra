-- ============================================================
--  Windows – Shop, Pets, Index, Rebirth, Upgrades, Daily, Settings
-- ============================================================

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.UI)

local player = Players.LocalPlayer
local Windows = {}
local App

local function sectionTitle(parent, text, order)
	local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = order, Parent = parent })
	UI.Text({ Text = text, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(4, 3), Stroke = 3, Parent = holder, MaxText = 30 })
	return holder
end

local function grid(parent, cell, order, padding)
	local g = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order, Parent = parent })
	UI.new("UIGridLayout", { CellSize = cell, CellPadding = padding or UDim2.fromOffset(12, 14), SortOrder = Enum.SortOrder.LayoutOrder, Parent = g })
	return g
end

local function list(parent, padding)
	return UI.new("UIListLayout", { Padding = UDim.new(0, padding or 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = parent })
end

local function iconTile(parent, emoji, color, size, pos)
	local tile = UI.Panel({ Color = color, Size = size, Position = pos or UDim2.new(), Parent = parent, Corner = UDim.new(0, 12) })
	UI.new("TextLabel", { BackgroundTransparency = 1, Text = emoji, TextScaled = true, Size = UDim2.fromScale(0.78, 0.78), Position = UDim2.fromScale(0.11, 0.11), Parent = tile })
	return tile
end

-- ============================================================
--  SHOP
-- ============================================================
local function buildShop()
	local w = UI.Window({ Title = "Shop", Emoji = "🛒", Color = Color3.fromRGB(255, 70, 90), Size = Vector2.new(680, 470), Parent = App.Root })
	local scroll = UI.Scroll({ Parent = w.Content })
	list(scroll, 8)

	sectionTitle(scroll, "⭐ GAMEPASSES – forever!", 1)
	local passGrid = grid(scroll, UDim2.fromOffset(300, 126), 2)
	local passButtons = {}
	for i, pass in ipairs(Config.GamePasses) do
		local card = UI.Panel({ Color = pass.Color, LayoutOrder = i, Parent = passGrid })
		UI.pattern(card, 0.88)
		iconTile(card, pass.Emoji, UI.darken(pass.Color, 0.7), UDim2.fromOffset(84, 84), UDim2.fromOffset(12, 20))
		UI.Text({ Text = pass.Name, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -116, 0, 30), Position = UDim2.fromOffset(106, 10), Parent = card, MaxText = 28 })
		UI.Text({ Text = pass.Desc, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Size = UDim2.new(1, -116, 0, 36), Position = UDim2.fromOffset(106, 42), Stroke = 1.5, Parent = card, MaxText = 16 })
		passButtons[pass.Key] = UI.Button({
			Text = "R$ " .. pass.Price, Color = UI.Colors.Green, Size = UDim2.fromOffset(150, 38), Position = UDim2.new(1, -162, 1, -50), Parent = card, MaxText = 24,
			OnClick = function()
				if App.State and App.State.Passes[pass.Key] then return end
				if pass.Id == 0 then
					App.Notify("Add the GamePass ID in Config.lua first!", "error")
					return
				end
				MarketplaceService:PromptGamePassPurchase(player, pass.Id)
			end,
		})
	end

	sectionTitle(scroll, "💰 COINS & BOOSTS", 3)
	local productGrid = grid(scroll, UDim2.fromOffset(196, 176), 4)
	local amountLabels = {}
	for i, product in ipairs(Config.Products) do
		local card = UI.Panel({ Color = product.Color, LayoutOrder = i, Parent = productGrid })
		UI.pattern(card, 0.88)
		UI.new("TextLabel", { BackgroundTransparency = 1, Text = product.Emoji, TextScaled = true, Size = UDim2.fromOffset(64, 64), Position = UDim2.new(0.5, 0, 0, 8), AnchorPoint = Vector2.new(0.5, 0), Parent = card })
		UI.Text({ Text = product.Name, Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 72), Parent = card, MaxText = 22 })
		amountLabels[product.Key] = UI.Text({ Text = "", TextColor3 = Color3.fromRGB(255, 250, 200), Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 98), Parent = card, MaxText = 20 })
		UI.Button({
			Text = "R$ " .. product.Price, Color = UI.Colors.Green, Size = UDim2.new(1, -24, 0, 38), Position = UDim2.new(0, 12, 1, -48), Parent = card, MaxText = 24,
			OnClick = function()
				if product.Id == 0 then
					App.Notify("Add the Product ID in Config.lua first!", "error")
					return
				end
				MarketplaceService:PromptProductPurchase(player, product.Id)
			end,
		})
	end

	App.OnState(function(state)
		for key, btn in pairs(passButtons) do
			if state.Passes[key] then
				btn:SetText("OWNED ✔")
				btn:SetColor(UI.Colors.Gray)
			end
		end
		for _, product in ipairs(Config.Products) do
			if product.Minutes then
				amountLabels[product.Key].Text = "+💰 " .. Format.Short(Config.EstimateEarnings(state.MaxZone, state.Stats.Total, product.Minutes))
			else
				amountLabels[product.Key].Text = "Instant rebirth!"
			end
		end
	end)
	return w
end

-- ============================================================
--  PETS
-- ============================================================
local function buildPets()
	local w = UI.Window({ Title = "Pets", Emoji = "🐾", Color = Color3.fromRGB(255, 150, 40), Size = Vector2.new(700, 470), Parent = App.Root })
	local selectedId = nil

	local top = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), Parent = w.Content })
	local equippedPill = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.fromOffset(170, 40), Position = UDim2.fromOffset(0, 4), Parent = top })
	local equippedText = UI.Text({ Text = "", Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = equippedPill })
	local storagePill = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.fromOffset(170, 40), Position = UDim2.fromOffset(180, 4), Parent = top })
	local storageText = UI.Text({ Text = "", Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = storagePill })
	local multPill = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.fromOffset(120, 40), Position = UDim2.fromOffset(360, 4), Parent = top })
	local multText = UI.Text({ Text = "", TextColor3 = UI.Colors.Gold, Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = multPill })
	UI.Button({ Text = "⭐ Equip Best", Color = UI.Colors.Green, Size = UDim2.fromOffset(160, 42), Position = UDim2.new(1, -164, 0, 2), Parent = top, MaxText = 24,
		OnClick = function() App.Request("EquipBest") end })

	local scroll = UI.Scroll({ Size = UDim2.new(1, -220, 1, -58), Position = UDim2.fromOffset(0, 56), Parent = w.Content })
	local petGrid = UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(94, 104), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = scroll })

	local empty = UI.Text({ Text = "No pets yet!\nHatch an egg 🥚", Visible = false, Size = UDim2.new(1, -220, 0, 80), Position = UDim2.fromOffset(0, 160), Parent = w.Content, MaxText = 30 })

	-- info panel vpravo
	local info = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.new(0, 206, 1, -58), Position = UDim2.new(1, -206, 0, 56), Parent = w.Content })
	local infoEmoji = UI.new("TextLabel", { BackgroundTransparency = 1, Text = "❔", TextScaled = true, Size = UDim2.fromOffset(110, 110), Position = UDim2.new(0.5, 0, 0, 10), AnchorPoint = Vector2.new(0.5, 0), Parent = info })
	local infoName = UI.Text({ Text = "Select a pet", Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 124), Parent = info, MaxText = 26 })
	local infoRarity = UI.Text({ Text = "", Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 154), Parent = info, MaxText = 22 })
	local infoBonus = UI.Text({ Text = "", TextColor3 = UI.Colors.Gold, Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 180), Parent = info, MaxText = 22 })
	local equipBtn = UI.Button({ Text = "Equip", Color = UI.Colors.Green, Size = UDim2.new(1, -24, 0, 42), Position = UDim2.new(0, 12, 1, -104), Parent = info,
		OnClick = function(btn)
			if not selectedId or not App.State then return end
			for _, pet in ipairs(App.State.Pets) do
				if pet.Id == selectedId then
					App.Request(pet.Equipped and "Unequip" or "Equip", selectedId)
				end
			end
		end })
	local confirmDelete = false
	local deleteBtn
	deleteBtn = UI.Button({ Text = "🗑 Delete", Color = UI.Colors.Red, Size = UDim2.new(1, -24, 0, 42), Position = UDim2.new(0, 12, 1, -54), Parent = info,
		OnClick = function()
			if not selectedId then return end
			if not confirmDelete then
				confirmDelete = true
				deleteBtn:SetText("Sure? Click!")
				task.delay(2, function()
					confirmDelete = false
					deleteBtn:SetText("🗑 Delete")
				end)
				return
			end
			confirmDelete = false
			deleteBtn:SetText("🗑 Delete")
			App.Request("Delete", selectedId)
			selectedId = nil
		end })

	local cards = {}

	local function refreshInfo(state)
		local found = nil
		for _, pet in ipairs(state.Pets) do
			if pet.Id == selectedId then found = pet end
		end
		equipBtn.Holder.Visible = found ~= nil
		deleteBtn.Holder.Visible = found ~= nil
		if not found then
			infoEmoji.Text = "❔"
			infoName.Text = "Select a pet"
			infoRarity.Text = ""
			infoBonus.Text = ""
			return
		end
		local def = Config.Pets[found.Name]
		local rar = Config.Rarities[def.Rarity]
		infoEmoji.Text = def.Emoji
		infoName.Text = found.Name
		infoRarity.Text = def.Rarity
		infoRarity.TextColor3 = def.Rarity == "Secret" and Color3.new(1, 1, 1) or rar.Color
		infoBonus.Text = "+" .. Format.Mult(def.Bonus):sub(2) .. "x Coins"
		equipBtn:SetText(found.Equipped and "Unequip" or "Equip")
		equipBtn:SetColor(found.Equipped and UI.Colors.Orange or UI.Colors.Green)
	end

	local function rebuild(state)
		for _, c in ipairs(cards) do c:Destroy() end
		cards = {}
		local pets = {}
		for _, pet in ipairs(state.Pets) do table.insert(pets, pet) end
		table.sort(pets, function(a, b)
			if a.Equipped ~= b.Equipped then return a.Equipped end
			return Config.Pets[a.Name].Bonus > Config.Pets[b.Name].Bonus
		end)
		for i, pet in ipairs(pets) do
			local def = Config.Pets[pet.Name]
			local rar = Config.Rarities[def.Rarity]
			local card = UI.new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = rar.Color, LayoutOrder = i, Parent = scroll })
			UI.corner(card, UDim.new(0, 14))
			local st = UI.stroke(card, pet.Id == selectedId and 5 or 3, pet.Id == selectedId and Color3.new(1, 1, 1) or UI.Colors.Ink, true)
			UI.shine(card, Color3.fromRGB(150, 150, 160))
			UI.new("TextLabel", { BackgroundTransparency = 1, Text = def.Emoji, TextScaled = true, Size = UDim2.fromScale(0.7, 0.62), Position = UDim2.fromScale(0.15, 0.06), Parent = card })
			UI.Text({ Text = "+" .. Format.Short(def.Bonus) .. "x", Size = UDim2.new(1, -8, 0, 24), Position = UDim2.new(0, 4, 1, -30), Parent = card, MaxText = 20 })
			if pet.Equipped then
				local check = UI.Panel({ Color = UI.Colors.Green, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -22, 0, -6), Parent = card, Corner = UDim.new(1, 0) })
				check.ZIndex = 5
				UI.Text({ Text = "✔", Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.1, 0.1), ZIndex = 6, Parent = check, Stroke = 1.5 })
			end
			card.MouseEnter:Connect(function() UI.tween(st, 0.1, { Thickness = 5 }) end)
			card.MouseLeave:Connect(function() if pet.Id ~= selectedId then UI.tween(st, 0.1, { Thickness = 3 }) end end)
			card.Activated:Connect(function()
				App.Play("Click")
				selectedId = pet.Id
				rebuild(App.State)
			end)
			table.insert(cards, card)
		end
		empty.Visible = #pets == 0
		equippedText.Text = "🐾 " .. state.Stats.Equipped .. "/" .. state.Stats.EquipSlots .. " equipped"
		storageText.Text = "🎒 " .. #state.Pets .. "/" .. Config.MaxPets
		multText.Text = Format.Mult(state.Stats.PetMult)
		refreshInfo(state)
	end

	-- překreslit jen když se mazlíčci opravdu změnili (ne při každé minci)
	local lastKey = nil
	local function petsKey(state)
		local parts = { tostring(selectedId), tostring(state.Stats.EquipSlots) }
		for _, pet in ipairs(state.Pets) do
			table.insert(parts, pet.Id .. (pet.Equipped and "+" or "-"))
		end
		return table.concat(parts, ",")
	end
	App.OnState(function(state)
		if not w.IsOpen then return end
		local key = petsKey(state)
		if key ~= lastKey then
			lastKey = key
			rebuild(state)
		end
	end)
	w.OnOpen = function()
		if App.State then
			lastKey = petsKey(App.State)
			rebuild(App.State)
		end
	end
	return w
end

-- ============================================================
--  INDEX
-- ============================================================
local function buildIndex()
	local w = UI.Window({ Title = "Index", Emoji = "📖", Color = Color3.fromRGB(60, 130, 255), Size = Vector2.new(680, 470), Parent = App.Root })
	local total = 0
	for _ in pairs(Config.Pets) do total = total + 1 end

	local bar = UI.ProgressBar({ Size = UDim2.new(1, -10, 0, 34), Position = UDim2.fromOffset(5, 4), Color = UI.Colors.Blue, Parent = w.Content })
	local scroll = UI.Scroll({ Size = UDim2.new(1, 0, 1, -50), Position = UDim2.fromOffset(0, 48), Parent = w.Content })
	list(scroll, 6)

	local cells = {}
	for z, zone in ipairs(Config.Zones) do
		sectionTitle(scroll, zone.Emoji .. " " .. zone.Egg.Name, z * 2 - 1)
		local g = grid(scroll, UDim2.fromOffset(110, 128), z * 2, UDim2.fromOffset(10, 10))
		for i, entry in ipairs(zone.Egg.Pets) do
			local name = entry[1]
			local def = Config.Pets[name]
			local rar = Config.Rarities[def.Rarity]
			local card = UI.Panel({ Color = rar.Color, LayoutOrder = i, Parent = g, ShineBottom = Color3.fromRGB(150, 150, 160) })
			local stroke = card:FindFirstChildOfClass("UIStroke")
			local emoji = UI.new("TextLabel", { BackgroundTransparency = 1, Text = def.Emoji, TextScaled = true, Size = UDim2.fromScale(0.66, 0.5), Position = UDim2.fromScale(0.17, 0.06), Parent = card })
			local nameLabel = UI.Text({ Text = name, Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0.58, 0), Parent = card, MaxText = 18 })
			UI.Text({ Text = def.Rarity, TextColor3 = def.Rarity == "Secret" and Color3.new(1, 1, 1) or UI.lighten(rar.Color, 0.5), Size = UDim2.new(1, -10, 0, 18), Position = UDim2.new(0, 5, 0.78, 0), Parent = card, MaxText = 15, Stroke = 2 })
			cells[name] = { Card = card, Emoji = emoji, Name = nameLabel, Def = def, Rar = rar, Stroke = stroke }
		end
	end

	App.OnState(function(state)
		local found = 0
		for name, cell in pairs(cells) do
			local known = state.Discovered[name] == true
			if known then found = found + 1 end
			cell.Emoji.Text = known and cell.Def.Emoji or "❓"
			cell.Emoji.TextTransparency = known and 0 or 0.2
			cell.Name.Text = known and name or "???"
			cell.Card.BackgroundColor3 = known and cell.Rar.Color or Color3.fromRGB(45, 45, 60)
			if cell.Stroke then cell.Stroke.Color = known and UI.Colors.Ink or cell.Rar.Color end
		end
		bar:Set(found / total, "📖 Discovered " .. found .. " / " .. total)
	end)
	return w
end

-- ============================================================
--  REBIRTH
-- ============================================================
local function buildRebirth()
	local w = UI.Window({ Title = "Rebirth", Emoji = "🔁", Color = Color3.fromRGB(60, 200, 70), Size = Vector2.new(600, 420), Parent = App.Root })
	local c = w.Content

	local function box(x, title, color)
		local b = UI.Panel({ Color = color, Size = UDim2.new(0.4, 0, 0, 130), Position = UDim2.new(x, 0, 0, 6), Parent = c })
		UI.pattern(b, 0.88)
		UI.Text({ Text = title, Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 10), Parent = b, MaxText = 22 })
		local value = UI.Text({ Text = "x1", TextColor3 = UI.Colors.Gold, Size = UDim2.new(1, -16, 0, 50), Position = UDim2.fromOffset(8, 40), Stroke = 4, Parent = b, MaxText = 50 })
		UI.Text({ Text = "COINS", Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 92), Parent = b, MaxText = 22 })
		return value
	end
	local current = box(0.02, "Current", UI.Colors.Panel)
	local nextBox = box(0.58, "After Rebirth", Color3.fromRGB(50, 170, 60))
	UI.Text({ Text = "▶", TextColor3 = UI.Colors.Gold, Size = UDim2.fromOffset(70, 70), Position = UDim2.new(0.5, 0, 0, 72), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = 4, Parent = c })

	local req = UI.Text({ Text = "", Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 148), Parent = c, MaxText = 26 })
	local bar = UI.ProgressBar({ Size = UDim2.new(1, -40, 0, 34), Position = UDim2.fromOffset(20, 184), Color = UI.Colors.Gold, Parent = c })
	UI.Text({ Text = "Resets coins & zones. You keep your pets!", TextColor3 = Color3.fromRGB(220, 255, 220), Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 226), Stroke = 2, Parent = c, MaxText = 18 })

	local rebirthBtn = UI.Button({ Text = "🔁 REBIRTH", Color = UI.Colors.Green, Size = UDim2.fromOffset(210, 60), Position = UDim2.new(0.5, -40, 1, -70), AnchorPoint = Vector2.new(1, 0), Parent = c,
		OnClick = function(btn)
			if btn.Enabled then App.Request("Rebirth") else App.Notify("Collect more coins first!", "error") end
		end })
	UI.Text({ Text = "OR", Size = UDim2.fromOffset(60, 30), Position = UDim2.new(0.5, 0, 1, -40), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = 3, Parent = c })
	local skip
	for _, p in ipairs(Config.Products) do
		if p.Key == "SkipRebirth" then skip = p end
	end
	UI.Button({ Text = "⏩ SKIP  R$ " .. (skip and skip.Price or 0), Color = UI.Colors.Purple, Size = UDim2.fromOffset(210, 60), Position = UDim2.new(0.5, 40, 1, -70), Parent = c,
		OnClick = function()
			if not skip or skip.Id == 0 then
				App.Notify("Add the Skip Rebirth Product ID in Config.lua first!", "error")
				return
			end
			MarketplaceService:PromptProductPurchase(player, skip.Id)
		end })

	App.OnState(function(state)
		current.Text = Format.Mult(state.Stats.RebirthMult)
		nextBox.Text = Format.Mult(state.Stats.NextRebirthMult)
		req.Text = "Rebirth #" .. (state.Rebirths + 1) .. " • Need 💰 " .. Format.Short(state.Stats.RebirthCost)
		bar:Set(state.Coins / state.Stats.RebirthCost, Format.Short(state.Coins) .. " / " .. Format.Short(state.Stats.RebirthCost))
		rebirthBtn:SetEnabled(state.Coins >= state.Stats.RebirthCost)
	end)
	return w
end

-- ============================================================
--  UPGRADES
-- ============================================================
local function buildUpgrades()
	local w = UI.Window({ Title = "Upgrades", Emoji = "⚡", Color = Color3.fromRGB(255, 190, 30), Size = Vector2.new(620, 400), Parent = App.Root })
	local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 6), Parent = w.Content })
	list(holder, 12)
	local rows = {}
	for i, up in ipairs(Config.Upgrades) do
		local row = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.new(1, -8, 0, 92), LayoutOrder = i, Parent = holder })
		iconTile(row, up.Emoji, up.Color, UDim2.fromOffset(72, 72), UDim2.fromOffset(10, 10))
		local name = UI.Text({ Text = up.Name, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -300, 0, 30), Position = UDim2.fromOffset(94, 12), Parent = row, MaxText = 28 })
		local effect = UI.Text({ Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(200, 230, 255), Size = UDim2.new(1, -300, 0, 22), Position = UDim2.fromOffset(94, 46), Parent = row, MaxText = 20, Stroke = 2 })
		local pips = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -300, 0, 10), Position = UDim2.fromOffset(94, 72), Parent = row })
		UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3), Parent = pips })
		local pipFrames = {}
		for p = 1, up.Max do
			local pip = UI.new("Frame", { BackgroundColor3 = UI.Colors.Ink, Size = UDim2.new(1 / up.Max, -3, 1, 0), Parent = pips })
			UI.corner(pip, UDim.new(1, 0))
			pipFrames[p] = pip
		end
		local btn = UI.Button({ Text = "", Color = UI.Colors.Green, Size = UDim2.fromOffset(170, 52), Position = UDim2.new(1, -184, 0.5, -28), Parent = row, MaxText = 26,
			OnClick = function() App.Request("Upgrade", up.Key) end })
		rows[up.Key] = { Name = name, Effect = effect, Btn = btn, Pips = pipFrames, Def = up }
	end

	App.OnState(function(state)
		for key, r in pairs(rows) do
			local lvl = state.Upgrades[key] or 0
			r.Name.Text = r.Def.Name .. "  Lv " .. lvl
			for p, pip in ipairs(r.Pips) do
				pip.BackgroundColor3 = p <= lvl and r.Def.Color or UI.Colors.Ink
			end
			local nextLvl = math.min(lvl + 1, r.Def.Max)
			if key == "Magnet" then
				local pass = state.Passes.Magnet == true
				r.Effect.Text = string.format("Range %s → %s studs", Format.Short(Config.MagnetRange(lvl, pass)), Format.Short(Config.MagnetRange(nextLvl, pass)))
			elseif key == "Speed" then
				r.Effect.Text = "Speed " .. Config.WalkSpeed(lvl) .. " → " .. Config.WalkSpeed(nextLvl)
			else
				r.Effect.Text = "Coins " .. Format.Mult(Config.ValueMultiplier(lvl)) .. " → " .. Format.Mult(Config.ValueMultiplier(nextLvl))
			end
			if lvl >= r.Def.Max then
				r.Btn:SetText("MAX ⭐")
				r.Btn:SetColor(UI.Colors.Purple)
			else
				local cost = Config.UpgradeCost(key, lvl)
				r.Btn:SetText("💰 " .. Format.Short(cost))
				r.Btn:SetColor(state.Coins >= cost and UI.Colors.Green or UI.Colors.Gray)
			end
		end
	end)
	return w
end

-- ============================================================
--  DAILY REWARDS
-- ============================================================
local function buildDaily()
	local w = UI.Window({ Title = "Daily Rewards", Emoji = "🎁", Color = Color3.fromRGB(255, 80, 170), Size = Vector2.new(700, 360), Parent = App.Root })
	local row = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 170), Position = UDim2.fromOffset(0, 10), Parent = w.Content })
	UI.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), Parent = row })
	local tiles = {}
	for d = 1, #Config.DailyRewards do
		local tile = UI.Panel({ Color = UI.Colors.Panel, Size = UDim2.new(1 / #Config.DailyRewards, -8, 1, 0), LayoutOrder = d, Parent = row })
		UI.Text({ Text = "Day " .. d, Size = UDim2.new(1, -8, 0, 24), Position = UDim2.fromOffset(4, 8), Parent = tile, MaxText = 22 })
		local icon = UI.new("TextLabel", { BackgroundTransparency = 1, Text = d == #Config.DailyRewards and "💎" or "🎁", TextScaled = true, Size = UDim2.fromScale(0.7, 0.4), Position = UDim2.fromScale(0.15, 0.24), Parent = tile })
		local amount = UI.Text({ Text = "", TextColor3 = UI.Colors.Gold, Size = UDim2.new(1, -8, 0, 22), Position = UDim2.new(0, 4, 1, -54), Parent = tile, MaxText = 18 })
		local check = UI.Text({ Text = "✔", TextColor3 = UI.Colors.Green, Visible = false, Size = UDim2.fromOffset(50, 50), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = 4, Parent = tile })
		tiles[d] = { Tile = tile, Icon = icon, Amount = amount, Check = check }
	end
	local claim = UI.Button({ Text = "CLAIM!", Color = UI.Colors.Green, Size = UDim2.fromOffset(280, 62), Position = UDim2.new(0.5, 0, 1, -76), AnchorPoint = Vector2.new(0.5, 0), Parent = w.Content,
		OnClick = function(btn)
			if btn.Enabled then App.Request("ClaimDaily") end
		end })

	local function refresh()
		local state = App.State
		if not state then return end
		local now = os.time() + (App.ServerOffset or 0)
		local since = now - state.Daily.Last
		local ready = since >= 20 * 3600
		local streak = state.Daily.Streak
		if since > 48 * 3600 then streak = 0 end
		local nextDay = ready and ((streak % #Config.DailyRewards) + 1) or streak
		for d, t in ipairs(tiles) do
			local claimed = (not ready and d <= streak) or (ready and d < nextDay)
			local isNext = ready and d == nextDay
			t.Check.Visible = claimed
			t.Icon.TextTransparency = claimed and 0.6 or 0
			t.Tile.BackgroundColor3 = isNext and UI.Colors.Pink or (claimed and Color3.fromRGB(40, 90, 60) or UI.Colors.Panel)
			t.Amount.Text = "💰" .. Format.Short(Config.EstimateEarnings(state.MaxZone, state.Stats.Total, Config.DailyRewards[d]))
		end
		if ready then
			claim:SetText("🎁 CLAIM!")
			claim:SetEnabled(true)
		else
			claim:SetText("⏰ " .. Format.Time(20 * 3600 - since))
			claim:SetEnabled(false)
		end
		App.SetDailyBadge(ready)
	end
	App.OnState(refresh)
	task.spawn(function()
		while true do
			task.wait(1)
			refresh()
		end
	end)
	return w
end

-- ============================================================
--  SETTINGS
-- ============================================================
local function buildSettings()
	local w = UI.Window({ Title = "Settings", Emoji = "⚙️", Color = Color3.fromRGB(110, 120, 150), Size = Vector2.new(480, 420), Parent = App.Root })
	local holder = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 6), Parent = w.Content })
	list(holder, 9)
	local defs = {
		{ "Music", "🎵", "Music", UI.Colors.Blue },
		{ "Sounds", "🔊", "Sounds", UI.Colors.Orange },
		{ "LowGraphics", "⚡", "Low Graphics", UI.Colors.Gold },
		{ "HidePlayers", "👥", "Hide Players", UI.Colors.Purple },
		{ "HidePets", "🐾", "Hide Other Pets", UI.Colors.Pink },
	}
	local toggles = {}
	for i, d in ipairs(defs) do
		local key = d[1]
		toggles[key] = UI.Toggle({
			Name = key, Emoji = d[2], Text = d[3], Color = d[4], LayoutOrder = i, Parent = holder, Value = false,
			OnChange = function(value)
				toggles[key]:SetValue(value)
				App.ApplySetting(key, value)
				App.Request("Setting", key, value)
			end,
		})
	end
	App.OnState(function(state)
		for key, t in pairs(toggles) do
			if state.Settings[key] ~= nil and t.Value ~= state.Settings[key] then
				t:SetValue(state.Settings[key])
			end
		end
	end)
	return w
end

function Windows.Build(app)
	App = app
	return {
		Shop = buildShop(),
		Pets = buildPets(),
		Index = buildIndex(),
		Rebirth = buildRebirth(),
		Upgrades = buildUpgrades(),
		Daily = buildDaily(),
		Settings = buildSettings(),
	}
end

return Windows
