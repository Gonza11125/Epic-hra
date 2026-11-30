-- ============================================================
--  UI knihovna – „simulator“ styl jako v top Roblox hrách
--  plné syté barvy, tlusté tmavé obrysy, gradient v rámci
--  jednoho odstínu (žádné vybělení), úzký lesk, odskakující animace
-- ============================================================

local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local UI = {}

UI.Font = Enum.Font.FredokaOne

-- Sytá paleta – všechno plné, nic průhledné
UI.Colors = {
	Ink = Color3.fromRGB(26, 14, 54),        -- obrysy a stíny
	Panel = Color3.fromRGB(64, 44, 156),     -- tmavě indigová
	PanelLight = Color3.fromRGB(96, 72, 214),
	White = Color3.fromRGB(255, 255, 255),
	Gold = Color3.fromRGB(255, 192, 0),
	Yellow = Color3.fromRGB(255, 214, 0),
	Green = Color3.fromRGB(38, 204, 56),
	Red = Color3.fromRGB(238, 38, 58),
	Blue = Color3.fromRGB(24, 132, 255),
	Cyan = Color3.fromRGB(0, 196, 232),
	Purple = Color3.fromRGB(146, 56, 255),
	Orange = Color3.fromRGB(255, 124, 0),
	Pink = Color3.fromRGB(255, 50, 150),
	Gray = Color3.fromRGB(112, 116, 142),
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

-- Ztmavení se zachováním odstínu (a mírně vyšší sytostí)
function UI.darken(c, f)
	f = f or 0.6
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, s * 1.06), v * f)
end

-- Zesvětlení se zachováním odstínu (nezbělá do šeda)
function UI.lighten(c, f)
	f = f or 0.35
	local h, s, v = c:ToHSV()
	local nv = math.min(1, v + (1 - v) * f + v * f * 0.5)
	return Color3.fromHSV(h, s * (1 - f * 0.35), nv)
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

-- Výplň plnou barvou: nahoře světlejší odstín, uprostřed barva, dole tmavší.
-- Podklad je bílý a barvu nese gradient, takže výsledek je přesně ta barva.
function UI.fill(frame, color, rotation)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = 0
	local g = frame:FindFirstChild("Fill")
	if not g then
		g = UI.new("UIGradient", { Name = "Fill", Rotation = rotation or 90, Parent = frame })
	end
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, UI.lighten(color, 0.22)),
		ColorSequenceKeypoint.new(0.5, color),
		ColorSequenceKeypoint.new(1, UI.darken(color, 0.72)),
	})
	frame:SetAttribute("FillColor", color)
	return g
end

-- Změna barvy panelu / tlačítka vytvořeného přes UI.fill
function UI.setColor(frame, color)
	return UI.fill(frame, color)
end

-- Kompatibilita: obarví podle aktuální barvy pozadí
function UI.shine(parent, color)
	return UI.fill(parent, color or parent:GetAttribute("FillColor") or parent.BackgroundColor3)
end

-- Úzký lesklý proužek nahoře (max ~22 % bílé)
function UI.gloss(parent, zindex)
	local g = UI.new("Frame", {
		Name = "Gloss", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.78, BorderSizePixel = 0,
		Size = UDim2.new(1, -14, 0.24, 0), Position = UDim2.new(0, 7, 0, 4), ZIndex = zindex or parent.ZIndex, Parent = parent,
	})
	UI.corner(g, UDim.new(1, 0))
	return g
end

-- Textový štítek s tmavým obrysem (cartoon text)
function UI.Text(props)
	local t = UI.new("TextLabel", {
		BackgroundTransparency = 1,
		Font = UI.Font,
		TextColor3 = UI.Colors.White,
		TextScaled = true,
		Text = "",
	})
	local strokeSize = props.Stroke or 3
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

-- Jemné diagonální proužky v TMAVŠÍM odstínu téže barvy (žádná bílá)
function UI.pattern(parent, color)
	local base = color or parent:GetAttribute("FillColor") or parent.BackgroundColor3
	local f = UI.new("Frame", {
		Name = "Pattern", BackgroundColor3 = UI.darken(base, 0.7), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
		ZIndex = parent.ZIndex, Parent = parent,
	})
	UI.corner(f, UDim.new(0, 16))
	local kps = {}
	local stripes = 11
	for i = 0, stripes do
		table.insert(kps, NumberSequenceKeypoint.new(i / stripes, (i % 2 == 0) and 0.72 or 1))
	end
	UI.new("UIGradient", { Rotation = 35, Transparency = NumberSequence.new(kps), Parent = f })
	return f
end

-- ------------------------------------------------------------
--  Tlačítko
-- ------------------------------------------------------------
-- opts: Text, Color, Size, Position, AnchorPoint, Parent, OnClick, TextColor, Corner, MaxText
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
		Name = "Shadow", BackgroundColor3 = UI.darken(color, 0.42), Size = UDim2.new(1, 0, 1, 0), Position = UDim2.fromOffset(0, 6), Parent = holder,
	})
	UI.corner(shadow, opts.Corner)
	UI.stroke(shadow, 4, UI.Colors.Ink, true)

	local face = UI.new("TextButton", {
		Name = "Face", AutoButtonColor = false, Text = "", Size = UDim2.fromScale(1, 1), Parent = holder,
	})
	UI.corner(face, opts.Corner)
	UI.stroke(face, 4, UI.Colors.Ink, true)
	UI.fill(face, color)
	UI.gloss(face)

	local label = UI.Text({
		Name = "Label", Text = opts.Text or "", TextColor3 = opts.TextColor or UI.Colors.White,
		Size = UDim2.new(1, -16, 0.7, 0), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), Parent = face,
		MaxText = opts.MaxText or 34, Stroke = 3,
	})

	local obj = { Holder = holder, Face = face, Label = label, Color = color, Enabled = true }

	local function paint(c)
		UI.fill(face, c)
		shadow.BackgroundColor3 = UI.darken(c, 0.42)
	end
	function obj:SetColor(c)
		self.Color = c
		paint(c)
	end
	function obj:SetText(t)
		label.Text = t
	end
	function obj:SetEnabled(on)
		self.Enabled = on
		paint(on and self.Color or UI.Colors.Gray)
	end

	face.MouseEnter:Connect(function() UI.tween(scale, 0.12, { Scale = 1.06 }) end)
	face.MouseLeave:Connect(function() UI.tween(scale, 0.12, { Scale = 1 }) end)
	face.MouseButton1Down:Connect(function()
		UI.tween(scale, 0.08, { Scale = 0.94 })
		UI.tween(face, 0.08, { Position = UDim2.fromOffset(0, 4) })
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
	local shadow = UI.new("Frame", { BackgroundColor3 = UI.darken(color, 0.42), Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 6), Parent = holder })
	UI.corner(shadow, UDim.new(0, 18))
	UI.stroke(shadow, 4.5, UI.Colors.Ink)
	local face = UI.new("TextButton", { AutoButtonColor = false, Text = "", Size = UDim2.fromScale(1, 1), Parent = holder })
	UI.corner(face, UDim.new(0, 18))
	UI.stroke(face, 4.5, UI.Colors.Ink, true)
	UI.fill(face, color)
	-- vnitřní tmavší rámeček = hloubka
	local inset = UI.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), Parent = face })
	UI.corner(inset, UDim.new(0, 14))
	UI.stroke(inset, 2.5, UI.darken(color, 0.62), true)
	UI.gloss(face)
	local icon = UI.new("TextLabel", {
		BackgroundTransparency = 1, Text = opts.Emoji, TextScaled = true, Font = UI.Font,
		Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.fromScale(0.5, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = opts.Tilt or -6, Parent = face,
	})
	UI.Text({ Text = opts.Text, Size = UDim2.new(1.12, 0, 0.32, 0), Position = UDim2.new(0.5, 0, 1, -4), AnchorPoint = Vector2.new(0.5, 0.5), Stroke = 3.5, Parent = face, ZIndex = 3 })

	local badge = UI.new("Frame", { Name = "Badge", Visible = false, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -16, 0, -12), ZIndex = 4, Parent = face })
	UI.corner(badge, UDim.new(1, 0))
	UI.stroke(badge, 3, UI.Colors.Ink, true)
	UI.fill(badge, UI.Colors.Red)
	UI.Text({ Text = "!", Size = UDim2.fromScale(0.8, 0.8), Position = UDim2.fromScale(0.1, 0.1), ZIndex = 5, Parent = badge, Stroke = 2 })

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
--  Panel (karta / box) – vždy plná barva
-- ------------------------------------------------------------
function UI.Panel(props)
	local color = props.Color or UI.Colors.PanelLight
	local f = UI.new("Frame", {
		Name = props.Name or "Panel", BackgroundColor3 = color, Size = props.Size or UDim2.fromScale(1, 1), Position = props.Position or UDim2.new(),
		AnchorPoint = props.AnchorPoint or Vector2.new(), LayoutOrder = props.LayoutOrder or 0, BackgroundTransparency = 0, Parent = props.Parent,
	})
	UI.corner(f, props.Corner or UDim.new(0, 14))
	UI.stroke(f, props.StrokeSize or 3.5, props.StrokeColor or UI.Colors.Ink, true)
	if props.Shine ~= false then
		UI.fill(f, color)
	else
		f:SetAttribute("FillColor", color)
	end
	if props.Gloss then UI.gloss(f) end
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
	UI.stroke(bg, 3.5, UI.Colors.Ink, true)
	local track = UI.new("Frame", { BackgroundColor3 = Color3.fromRGB(48, 34, 92), Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), Parent = bg })
	UI.corner(track, UDim.new(1, 0))
	local fill = UI.new("Frame", { Size = UDim2.fromScale(0, 1), Parent = track })
	UI.corner(fill, UDim.new(1, 0))
	UI.fill(fill, props.Color or UI.Colors.Green)
	UI.gloss(fill)
	local text = UI.Text({ Text = "", Size = UDim2.new(1, -12, 0.82, 0), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3, Parent = bg, Stroke = 2.5 })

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
	local rowColor = props.RowColor or UI.Colors.PanelLight
	local row = UI.Panel({ Name = props.Name, Size = UDim2.new(1, -8, 0, 56), LayoutOrder = props.LayoutOrder, Color = rowColor, Parent = props.Parent })
	local iconBg = UI.Panel({ Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(6, 6), Color = props.Color or UI.Colors.Blue, Parent = row, Corner = UDim.new(0, 12), Gloss = true })
	UI.new("TextLabel", { BackgroundTransparency = 1, Text = props.Emoji, TextScaled = true, Size = UDim2.fromScale(0.72, 0.72), Position = UDim2.fromScale(0.14, 0.14), Parent = iconBg })
	UI.Text({ Text = props.Text, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -180, 0, 30), Position = UDim2.new(0, 62, 0.5, -15), Parent = row })

	local btn
	btn = UI.Button({
		Size = UDim2.fromOffset(100, 42), Position = UDim2.new(1, -110, 0.5, -24), Parent = row, Text = "ON", Color = UI.Colors.Green, MaxText = 26,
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
-- Vrací w s barvami: w.Color, w.Dark (podklad obsahu), w.Card (karty), w.CardLight
function UI.Window(opts)
	local color = opts.Color
	local w = { IsOpen = false, OnOpen = nil }
	w.Color = color
	w.Dark = UI.darken(color, 0.5)
	w.Card = UI.darken(color, 0.78)
	w.CardLight = color

	local root = UI.new("Frame", {
		Name = opts.Title .. "Window", BackgroundTransparency = 1, Size = UDim2.fromOffset(opts.Size.X, opts.Size.Y),
		Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 10, Parent = opts.Parent,
	})
	local scale = UI.new("UIScale", { Parent = root })

	-- plný stín pod oknem
	local shadow = UI.new("Frame", { BackgroundColor3 = UI.Colors.Ink, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 10), Parent = root })
	UI.corner(shadow, UDim.new(0, 24))

	-- rám okna v barvě okna
	local body = UI.new("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), Parent = root })
	UI.corner(body, UDim.new(0, 24))
	UI.stroke(body, 6, UI.Colors.Ink, true)
	UI.fill(body, color)
	UI.gloss(body)

	-- podklad obsahu: plný tmavší odstín + jemné tmavé proužky
	local well = UI.new("Frame", { Name = "Well", BackgroundColor3 = w.Dark, Size = UDim2.new(1, -20, 1, -50), Position = UDim2.fromOffset(10, 40), Parent = body })
	UI.corner(well, UDim.new(0, 18))
	UI.stroke(well, 3.5, UI.Colors.Ink, true)
	well:SetAttribute("FillColor", w.Dark)
	UI.pattern(well, w.Dark)
	local wellShade = UI.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(UI.darken(Color3.new(1, 1, 1), 0.82), Color3.new(1, 1, 1)), Parent = well })
	wellShade.Name = "Shade"

	-- Stuha s nadpisem (s ocásky)
	local ribbonWidth = math.max(230, #opts.Title * 26 + 96)
	for side = -1, 1, 2 do
		local tail = UI.new("Frame", {
			BackgroundColor3 = UI.darken(color, 0.6), Size = UDim2.fromOffset(46, 44), Position = UDim2.new(0.5, side * (ribbonWidth / 2 + 4), 0, -14),
			AnchorPoint = Vector2.new(0.5, 0), Rotation = side * 8, ZIndex = 11, Parent = root,
		})
		UI.corner(tail, UDim.new(0, 10))
		UI.stroke(tail, 4, UI.Colors.Ink, true)
	end
	local ribbon = UI.new("Frame", {
		Name = "Ribbon", Size = UDim2.new(0, ribbonWidth, 0, 60),
		Position = UDim2.new(0.5, 0, 0, -28), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 12, Parent = root,
	})
	UI.corner(ribbon, UDim.new(0, 18))
	UI.stroke(ribbon, 5, UI.Colors.Ink, true)
	UI.fill(ribbon, UI.lighten(color, 0.12))
	UI.gloss(ribbon, 12)
	UI.Text({ Text = string.upper(opts.Title), Size = UDim2.new(1, -74, 0.7, 0), Position = UDim2.new(0.5, 18, 0.52, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 13, Stroke = 4, Parent = ribbon })

	-- Velká ikona přesahující roh
	local badge = UI.new("TextLabel", {
		BackgroundTransparency = 1, Text = opts.Emoji, TextScaled = true, Font = UI.Font, Size = UDim2.fromOffset(86, 86),
		Position = UDim2.new(0, -30, 0, -48), Rotation = -14, ZIndex = 14, Parent = root,
	})

	-- Zavírací X
	UI.Button({
		Name = "Close", Text = "X", Color = UI.Colors.Red, Size = UDim2.fromOffset(54, 54), Position = UDim2.new(1, -30, 0, -24), Parent = root,
		Corner = UDim.new(0, 16), MaxText = 34,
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
		setBlur(10)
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
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 9, ScrollBarImageColor3 = UI.Colors.Gold,
		ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 11, Parent = props.Parent,
	})
	UI.new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 14), Parent = s })
	return s
end

return UI
