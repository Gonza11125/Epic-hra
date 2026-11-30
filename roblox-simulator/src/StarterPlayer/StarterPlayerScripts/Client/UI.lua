-- ============================================================
--  UI knihovna – „simulator“ styl jako v top Roblox hrách
--  tlusté obrysy, gradienty, lesk, stíny, odskakující animace
-- ============================================================

local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local UI = {}

UI.Font = Enum.Font.FredokaOne
UI.Colors = {
	Ink = Color3.fromRGB(24, 20, 40),
	Panel = Color3.fromRGB(44, 48, 82),
	PanelLight = Color3.fromRGB(64, 70, 120),
	White = Color3.fromRGB(255, 255, 255),
	Gold = Color3.fromRGB(255, 205, 50),
	Green = Color3.fromRGB(70, 215, 80),
	Red = Color3.fromRGB(255, 70, 80),
	Blue = Color3.fromRGB(60, 160, 255),
	Purple = Color3.fromRGB(165, 90, 255),
	Orange = Color3.fromRGB(255, 145, 40),
	Pink = Color3.fromRGB(255, 90, 170),
	Gray = Color3.fromRGB(140, 145, 160),
}

UI.PlaySound = function() end -- nastaví Main.client

-- ------------------------------------------------------------
--  Základ
-- ------------------------------------------------------------
function UI.new(className, props, children)
	local inst = Instance.new(className)
	local parent = nil
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if parent then inst.Parent = parent end
	return inst
end

function UI.tween(inst, time, props, style, dir)
	local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

function UI.darken(c, f)
	f = f or 0.6
	return Color3.new(c.R * f, c.G * f, c.B * f)
end

function UI.lighten(c, f)
	f = f or 0.35
	return c:Lerp(Color3.new(1, 1, 1), f)
end

function UI.corner(parent, radius)
	return UI.new("UICorner", { CornerRadius = radius or UDim.new(0, 14), Parent = parent })
end

function UI.stroke(parent, thickness, color, border)
	return UI.new("UIStroke", {
		Thickness = thickness or 3,
		Color = color or UI.Colors.Ink,
		ApplyStrokeMode = border and Enum.ApplyStrokeMode.Border or Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

-- Světlo nahoře, stín dole – dodá „3D“ vzhled
function UI.shine(parent, bottom)
	return UI.new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), bottom or Color3.fromRGB(185, 185, 195)),
		Parent = parent,
	})
end

-- Textový štítek s černým obrysem (cartoon text)
function UI.Text(props)
	local t = UI.new("TextLabel", {
		BackgroundTransparency = 1,
		Font = UI.Font,
		TextColor3 = UI.Colors.White,
		TextScaled = true,
		Text = "",
	})
	local strokeSize = props.Stroke or 2.5
	for k, v in pairs(props) do
		if k ~= "Parent" and k ~= "Stroke" and k ~= "MaxText" then t[k] = v end
	end
	if strokeSize > 0 then
		UI.stroke(t, strokeSize, UI.Colors.Ink)
	end
	UI.new("UITextSizeConstraint", { MaxTextSize = props.MaxText or 60, Parent = t })
	t.Parent = props.Parent
	return t
end

-- Jemné diagonální proužky jako vzor na pozadí okna
function UI.pattern(parent, transparency)
	local f = UI.new("Frame", { Name = "Pattern", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = parent.ZIndex, Parent = parent })
	UI.corner(f, UDim.new(0, 16))
	local kps = {}
	local stripes = 9
	for i = 0, stripes do
		local t = i / stripes
		table.insert(kps, NumberSequenceKeypoint.new(t, (i % 2 == 0) and (transparency or 0.93) or 1))
	end
	UI.new("UIGradient", { Rotation = 35, Transparency = NumberSequence.new(kps), Parent = f })
	return f
end

-- ------------------------------------------------------------
--  Tlačítko
-- ------------------------------------------------------------
-- opts: Text, Color, Size, Position, AnchorPoint, Parent, OnClick, Emoji, TextColor
function UI.Button(opts)
	local color = opts.Color or UI.Colors.Green
	local holder = UI.new("Frame", {
		Name = opts.Name or "Button",
		BackgroundTransparency = 1,
		Size = opts.Size or UDim2.fromOffset(160, 54),
		Position = opts.Position or UDim2.new(),
		AnchorPoint = opts.AnchorPoint or Vector2.new(),
		LayoutOrder = opts.LayoutOrder or 0,
		Parent = opts.Parent,
	})
	local scale = UI.new("UIScale", { Parent = holder })

	local shadow = UI.new("Frame", {
		Name = "Shadow", BackgroundColor3 = UI.darken(color, 0.45), Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(0, 5), Parent = holder,
	})
	UI.corner(shadow, opts.Corner)
	UI.stroke(shadow, 3, UI.Colors.Ink)

	local face = UI.new("TextButton", {
		Name = "Face", AutoButtonColor = false, Text = "", BackgroundColor3 = color, Size = UDim2.fromScale(1, 1), Parent = holder,
	})
	UI.corner(face, opts.Corner)
	UI.stroke(face, 3, UI.Colors.Ink, true)
	UI.shine(face)

	local gloss = UI.new("Frame", {
		Name = "Gloss", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, Size = UDim2.new(1, -10, 0.42, 0),
		Position = UDim2.fromOffset(5, 4), Parent = face,
	})
	UI.corner(gloss, UDim.new(0, 10))

	local label = UI.Text({
		Name = "Label", Text = opts.Text or "", TextColor3 = opts.TextColor or UI.Colors.White,
		Size = UDim2.new(1, -16, 0.72, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Parent = face,
		MaxText = opts.MaxText or 34,
	})

	local obj = { Holder = holder, Face = face, Label = label, Color = color, Enabled = true }

	function obj:SetColor(c)
		self.Color = c
		face.BackgroundColor3 = c
		shadow.BackgroundColor3 = UI.darken(c, 0.45)
	end
	function obj:SetText(t)
		label.Text = t
	end
	function obj:SetEnabled(on)
		self.Enabled = on
		face.BackgroundColor3 = on and self.Color or UI.Colors.Gray
		shadow.BackgroundColor3 = UI.darken(on and self.Color or UI.Colors.Gray, 0.45)
	end

	face.MouseEnter:Connect(function() UI.tween(scale, 0.12, { Scale = 1.06 }) end)
	face.MouseLeave:Connect(function() UI.tween(scale, 0.12, { Scale = 1 }) end)
	face.MouseButton1Down:Connect(function()
		UI.tween(scale, 0.08, { Scale = 0.92 })
		UI.tween(face, 0.08, { Position = UDim2.fromOffset(0, 3) })
	end)
	face.MouseButton1Up:Connect(function()
		UI.tween(scale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
		UI.tween(face, 0.12, { Position = UDim2.fromOffset(0, 0) })
	end)
	face.Activated:Connect(function()
		UI.PlaySound("Click")
		if opts.OnClick then opts.OnClick(obj) end
	end)

	return obj
end

-- Čtvercové tlačítko v HUD (velký emoji + popisek přes spodní hranu)
function UI.SquareButton(opts)
	local color = opts.Color
	local holder = UI.new("Frame", { Name = opts.Name, BackgroundTransparency = 1, LayoutOrder = opts.LayoutOrder or 0, Parent = opts.Parent })
	local scale = UI.new("UIScale", { Parent = holder })
	local shadow = UI.new("Frame", { BackgroundColor3 = UI.darken(color, 0.45), Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 5), Parent = holder })
	UI.corner(shadow, UDim.new(0, 16))
	UI.stroke(shadow, 3.5, UI.Colors.Ink)
	local face = UI.new("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = color, Size = UDim2.fromScale(1, 1), Parent = holder })
	UI.corner(face, UDim.new(0, 16))
	UI.stroke(face, 3.5, UI.Colors.Ink, true)
	UI.shine(face, Color3.fromRGB(170, 170, 180))
	local gloss = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, Size = UDim2.new(1, -12, 0.4, 0), Position = UDim2.fromOffset(6, 5), Parent = face })
	UI.corner(gloss, UDim.new(0, 12))
	local icon = UI.new("TextLabel", {
		BackgroundTransparency = 1, Text = opts.Emoji, TextScaled = true, Font = UI.Font,
		Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.fromScale(0.5, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = opts.Tilt or -6, Parent = face,
	})
	UI.Text({ Text = opts.Text, Size = UDim2.new(1.1, 0, 0.32, 0), Position = UDim2.new(0.5, 0, 1, -4), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = 3, Parent = face, ZIndex = 3 })

	local badge = UI.new("Frame", { Name = "Badge", Visible = false, BackgroundColor3 = UI.Colors.Red, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -14, 0, -10), ZIndex = 4, Parent = face })
	UI.corner(badge, UDim.new(1, 0))
	UI.stroke(badge, 2.5, UI.Colors.Ink, true)
	UI.Text({ Text = "!", Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.1, 0.1), ZIndex = 5, Parent = badge, Stroke = 1.5 })

	face.MouseEnter:Connect(function()
		UI.tween(scale, 0.15, { Scale = 1.08 }, Enum.EasingStyle.Back)
		UI.tween(icon, 0.15, { Rotation = 6 })
	end)
	face.MouseLeave:Connect(function()
		UI.tween(scale, 0.15, { Scale = 1 })
		UI.tween(icon, 0.15, { Rotation = opts.Tilt or -6 })
	end)
	face.MouseButton1Down:Connect(function() UI.tween(scale, 0.08, { Scale = 0.9 }) end)
	face.MouseButton1Up:Connect(function() UI.tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back) end)
	face.Activated:Connect(function()
		UI.PlaySound("Click")
		if opts.OnClick then opts.OnClick() end
	end)

	-- jemné „dýchání“ ikony
	task.spawn(function()
		task.wait(math.random() * 1.2)
		while holder.Parent do
			UI.tween(icon, 1.2, { Size = UDim2.fromScale(0.7, 0.7) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			task.wait(1.2)
			UI.tween(icon, 1.2, { Size = UDim2.fromScale(0.64, 0.64) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			task.wait(1.2)
		end
	end)

	return { Holder = holder, Face = face, Badge = badge, Icon = icon }
end

-- ------------------------------------------------------------
--  Panel (karta / box)
-- ------------------------------------------------------------
function UI.Panel(props)
	local color = props.Color or UI.Colors.PanelLight
	local f = UI.new("Frame", {
		Name = props.Name or "Panel", BackgroundColor3 = color, Size = props.Size or UDim2.fromScale(1, 1), Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.new(), LayoutOrder = props.LayoutOrder or 0, BackgroundTransparency = props.Transparency or 0, Parent = props.Parent,
	})
	UI.corner(f, props.Corner or UDim.new(0, 14))
	UI.stroke(f, props.StrokeSize or 3, props.StrokeColor or UI.Colors.Ink, true)
	if props.Shine ~= false then UI.shine(f, props.ShineBottom) end
	return f
end

-- ------------------------------------------------------------
--  Progress bar
-- ------------------------------------------------------------
function UI.ProgressBar(props)
	local bg = UI.new("Frame", {
		Name = "Bar", BackgroundColor3 = UI.Colors.Ink, Size = props.Size, Position = props.Position or UDim2.new(), AnchorPoint = props.AnchorPoint or Vector2.new(),
		LayoutOrder = props.LayoutOrder or 0, Parent = props.Parent,
	})
	UI.corner(bg, UDim.new(1, 0))
	UI.stroke(bg, 3, UI.Colors.Ink, true)
	local fill = UI.new("Frame", { BackgroundColor3 = props.Color or UI.Colors.Green, Size = UDim2.fromScale(0, 1), Parent = bg })
	UI.corner(fill, UDim.new(1, 0))
	UI.shine(fill, Color3.fromRGB(160, 160, 170))
	local gloss = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.7, Size = UDim2.new(1, -8, 0.35, 0), Position = UDim2.new(0, 4, 0.1, 0), Parent = fill })
	UI.corner(gloss, UDim.new(1, 0))
	local text = UI.Text({ Text = "", Size = UDim2.new(1, -12, 0.85, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = bg, Stroke = 2 })

	local obj = { Frame = bg, Fill = fill, Text = text }
	function obj:Set(alpha, label)
		alpha = math.clamp(alpha or 0, 0, 1)
		UI.tween(fill, 0.3, { Size = UDim2.fromScale(math.max(alpha, 0.04), 1) })
		fill.Visible = alpha > 0
		if label then text.Text = label end
	end
	return obj
end

-- ------------------------------------------------------------
--  Přepínač ON/OFF (Settings)
-- ------------------------------------------------------------
function UI.Toggle(props)
	local row = UI.Panel({ Name = props.Name, Size = UDim2.new(1, -8, 0, 54), LayoutOrder = props.LayoutOrder, Color = UI.Colors.PanelLight, Parent = props.Parent })
	local iconBg = UI.Panel({ Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(6, 6), Color = props.Color or UI.Colors.Blue, Parent = row, Corner = UDim.new(0, 10) })
	UI.new("TextLabel", { BackgroundTransparency = 1, Text = props.Emoji, TextScaled = true, Size = UDim2.fromScale(0.75, 0.75), Position = UDim2.fromScale(0.125, 0.125), Parent = iconBg })
	UI.Text({ Text = props.Text, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -180, 0, 30), Position = UDim2.new(0, 60, 0.5, -15), Parent = row })

	local btn
	btn = UI.Button({
		Size = UDim2.fromOffset(96, 40), Position = UDim2.new(1, -106, 0.5, -22), Parent = row, Text = "ON", Color = UI.Colors.Green, MaxText = 26,
		OnClick = function()
			props.OnChange(not btn.Value)
		end,
	})
	function btn:SetValue(v)
		self.Value = v
		self:SetText(v and "ON" or "OFF")
		self:SetColor(v and UI.Colors.Green or UI.Colors.Red)
	end
	btn:SetValue(props.Value ~= false)
	return btn
end

-- ------------------------------------------------------------
--  Okno (Shop, Pets, Index…)
-- ------------------------------------------------------------
local openWindow = nil
local blur = nil

local function setBlur(size)
	blur = blur or Lighting:FindFirstChild("UIBlur")
	if blur then UI.tween(blur, 0.25, { Size = size }) end
end

-- opts: Title, Emoji, Color, Size (Vector2), Parent
function UI.Window(opts)
	local color = opts.Color
	local w = { IsOpen = false, OnOpen = nil }

	local root = UI.new("Frame", {
		Name = opts.Title .. "Window", BackgroundTransparency = 1, Size = UDim2.fromOffset(opts.Size.X, opts.Size.Y),
		Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 10, Parent = opts.Parent,
	})
	local scale = UI.new("UIScale", { Parent = root })

	local shadow = UI.new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 9), Parent = root })
	UI.corner(shadow, UDim.new(0, 22))

	local body = UI.new("Frame", { Name = "Body", BackgroundColor3 = UI.darken(color, 0.75), Size = UDim2.fromScale(1, 1), Parent = root })
	UI.corner(body, UDim.new(0, 22))
	UI.stroke(body, 5, UI.Colors.Ink, true)
	UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(UI.lighten(color, 0.15), UI.darken(color, 0.55)), Parent = body })
	local inner = UI.new("Frame", { Name = "Inner", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), Parent = body })
	UI.corner(inner, UDim.new(0, 16))
	UI.stroke(inner, 2, Color3.new(1, 1, 1), true).Transparency = 0.6
	UI.pattern(inner, 0.9)

	-- Stuha s nadpisem
	local ribbon = UI.new("Frame", {
		Name = "Ribbon", BackgroundColor3 = color, Size = UDim2.new(0, math.max(220, #opts.Title * 26 + 90), 0, 58),
		Position = UDim2.new(0.5, 0, 0, -26), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 12, Parent = root,
	})
	UI.corner(ribbon, UDim.new(0, 16))
	UI.stroke(ribbon, 4, UI.Colors.Ink, true)
	UI.shine(ribbon)
	local rg = UI.new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, Size = UDim2.new(1, -12, 0.4, 0), Position = UDim2.fromOffset(6, 5), ZIndex = 12, Parent = ribbon })
	UI.corner(rg, UDim.new(0, 12))
	UI.Text({ Text = string.upper(opts.Title), Size = UDim2.new(1, -70, 0.72, 0), Position = UDim2.new(0.5, 18, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 13, Stroke = 3.5, Parent = ribbon })

	-- Velká ikona přesahující roh
	local badge = UI.new("TextLabel", {
		BackgroundTransparency = 1, Text = opts.Emoji, TextScaled = true, Font = UI.Font, Size = UDim2.fromOffset(84, 84),
		Position = UDim2.new(0, -30, 0, -46), Rotation = -14, ZIndex = 14, Parent = root,
	})

	-- Zavírací X
	UI.Button({
		Name = "Close", Text = "X", Color = UI.Colors.Red, Size = UDim2.fromOffset(52, 52), Position = UDim2.new(1, -30, 0, -22), Parent = root,
		Corner = UDim.new(0, 14), MaxText = 34,
		OnClick = function() w:Close() end,
	}).Holder.ZIndex = 14

	local content = UI.new("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, -64), Position = UDim2.fromOffset(20, 44), ZIndex = 11, Parent = root })

	w.Root = root
	w.Content = content
	w.Body = body

	function w:Open()
		if openWindow and openWindow ~= w then
			openWindow:Close(true)
		end
		openWindow = w
		w.IsOpen = true
		root.Visible = true
		scale.Scale = 0.55
		root.Rotation = -3
		UI.tween(scale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back)
		UI.tween(root, 0.38, { Rotation = 0 }, Enum.EasingStyle.Back)
		badge.Rotation = -40
		UI.tween(badge, 0.6, { Rotation = -14 }, Enum.EasingStyle.Elastic)
		setBlur(14)
		UI.PlaySound("Click")
		if w.OnOpen then w.OnOpen() end
	end

	function w:Close(instant)
		if not w.IsOpen then return end
		w.IsOpen = false
		if openWindow == w then openWindow = nil end
		if not instant then setBlur(0) end
		if instant then
			root.Visible = false
			return
		end
		local t = UI.tween(scale, 0.14, { Scale = 0.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		t.Completed:Connect(function()
			if not w.IsOpen then root.Visible = false end
		end)
	end

	function w:Toggle()
		if w.IsOpen then w:Close() else w:Open() end
	end

	return w
end

function UI.CloseAll()
	if openWindow then openWindow:Close() end
end

-- Posuvný seznam s automatickou výškou
function UI.Scroll(props)
	local s = UI.new("ScrollingFrame", {
		Name = props.Name or "Scroll", BackgroundTransparency = 1, BorderSizePixel = 0, Size = props.Size or UDim2.fromScale(1, 1), Position = props.Position or UDim2.new(),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = UI.Colors.Ink,
		ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 11, Parent = props.Parent,
	})
	UI.new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 14), Parent = s })
	return s
end

return UI
