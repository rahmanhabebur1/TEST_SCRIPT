-- ==========================================
-- MD_GAMER | Delta Executor Custom Lua UI
-- ==========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- পুরোনো UI থাকলে রিমুভ করা
local parentGui = (gethui and gethui()) or CoreGui
if parentGui:FindFirstChild("MD_GAMER_UI") then
	parentGui.MD_GAMER_UI:Destroy()
end

-- কালার প্যালেট (ছবির Dark + Blue Glow থিম অনুযায়ী)
local Theme = {
	Backdrop = Color3.fromRGB(10, 14, 22),
	PanelBg = Color3.fromRGB(16, 18, 22),
	CardBg = Color3.fromRGB(20, 23, 29),
	BlueGlow = Color3.fromRGB(16, 118, 255),
	BlueBright = Color3.fromRGB(56, 162, 255),
	TextMain = Color3.fromRGB(245, 248, 255),
	TextSub = Color3.fromRGB(145, 160, 185),
	Stroke = Color3.fromRGB(42, 62, 95),
	ToggleOff = Color3.fromRGB(45, 52, 66),
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MD_GAMER_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Drag ফাংশন (মোবাইল ও পিসি উভয়ের জন্য স্মুথ)
local function makeDraggable(frame, dragHandle)
	local dragging = false
	local dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- Floating Open/Hide Button (Joystick Friendly)
-- ==========================================
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "MD_GAMER_Float"
FloatBtn.Size = UDim2.new(0, 46, 0, 46)
FloatBtn.Position = UDim2.new(0.04, 0, 0.22, 0)
FloatBtn.BackgroundColor3 = Theme.PanelBg
FloatBtn.Text = "MD"
FloatBtn.TextColor3 = Theme.BlueBright
FloatBtn.Font = Enum.Font.GothamBlack
FloatBtn.TextSize = 14
FloatBtn.AutoButtonColor = false
FloatBtn.Parent = ScreenGui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(1, 0)
floatCorner.Parent = FloatBtn

local floatStroke = Instance.new("UIStroke")
floatStroke.Color = Theme.BlueGlow
floatStroke.Thickness = 1.8
floatStroke.Parent = FloatBtn

-- ==========================================
-- Main Window (ছবির মতো Rounded Dark Card)
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 440, 0, 275)
MainFrame.Position = UDim2.new(0.5, -220, 0.5, -137)
MainFrame.BackgroundColor3 = Theme.PanelBg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 18)
mainCorner.Parent = MainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.Stroke
mainStroke.Thickness = 1.2
mainStroke.Parent = MainFrame

-- উপরের নীল Glow + Geometric Accent (ছবির টপ লোগো অনুপ্রাণিত)
local TopGlow = Instance.new("Frame")
TopGlow.Size = UDim2.new(1, 0, 0, 75)
TopGlow.Position = UDim2.new(0, 0, 0, 0)
TopGlow.BackgroundColor3 = Theme.BlueGlow
TopGlow.BackgroundTransparency = 0.72
TopGlow.BorderSizePixel = 0
TopGlow.Parent = MainFrame

local topGrad = Instance.new("UIGradient")
topGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.15),
	NumberSequenceKeypoint.new(1, 1),
})
topGrad.Rotation = 90
topGrad.Parent = TopGlow

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

local BrandTitle = Instance.new("TextLabel")
BrandTitle.Size = UDim2.new(0.65, -16, 1, 0)
BrandTitle.Position = UDim2.new(0, 16, 0, 0)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Text = "MD_GAMER"
BrandTitle.TextColor3 = Theme.TextMain
BrandTitle.Font = Enum.Font.GothamBlack
BrandTitle.TextSize = 15
BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
BrandTitle.Parent = TopBar

local SubBadge = Instance.new("TextLabel")
SubBadge.Size = UDim2.new(0, 110, 0, 20)
SubBadge.Position = UDim2.new(0, 115, 0.5, -10)
SubBadge.BackgroundColor3 = Theme.BlueGlow
SubBadge.BackgroundTransparency = 0.78
SubBadge.Text = "DELTA HUB"
SubBadge.TextColor3 = Theme.BlueBright
SubBadge.Font = Enum.Font.GothamBold
SubBadge.TextSize = 10
SubBadge.Parent = TopBar

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(1, 0)
badgeCorner.Parent = SubBadge

-- ডান কোণায় Pill Toggle (ছবির উপরের ডানদিকের Pill Switch-এর মতো)
local PillSwitch = Instance.new("TextButton")
PillSwitch.Size = UDim2.new(0, 46, 0, 22)
PillSwitch.Position = UDim2.new(1, -62, 0.5, -11)
PillSwitch.BackgroundColor3 = Theme.BlueGlow
PillSwitch.Text = ""
PillSwitch.AutoButtonColor = false
PillSwitch.Parent = TopBar

local pillCorner = Instance.new("UICorner")
pillCorner.CornerRadius = UDim.new(1, 0)
pillCorner.Parent = PillSwitch

local PillKnob = Instance.new("Frame")
PillKnob.Size = UDim2.new(0, 16, 0, 16)
PillKnob.Position = UDim2.new(1, -19, 0.5, -8)
PillKnob.BackgroundColor3 = Theme.TextMain
PillKnob.BorderSizePixel = 0
PillKnob.Parent = PillSwitch

local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = PillKnob

local compactMode = false
PillSwitch.MouseButton1Click:Connect(function()
	compactMode = not compactMode
	TweenService:Create(PillKnob, TweenInfo.new(0.18), {
		Position = compactMode and UDim2.new(0, 3, 0.5, -8) or UDim2.new(1, -19, 0.5, -8)
	}):Play()
	TweenService:Create(PillSwitch, TweenInfo.new(0.18), {
		BackgroundColor3 = compactMode and Theme.ToggleOff or Theme.BlueGlow
	}):Play()
	TweenService:Create(MainFrame, TweenInfo.new(0.22), {
		Size = compactMode and UDim2.new(0, 360, 0, 215) or UDim2.new(0, 440, 0, 275)
	}):Play()
end)

-- Features Container (Scrollable Grid)
local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -24, 1, -56)
Container.Position = UDim2.new(0, 12, 0, 48)
Container.BackgroundTransparency = 1
Container.ScrollBarThickness = 3
Container.ScrollBarImageColor3 = Theme.BlueGlow
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.Parent = MainFrame

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.new(0.485, 0, 0, 68)
Grid.CellPadding = UDim2.new(0.03, 0, 0, 10)
Grid.SortOrder = Enum.SortOrder.LayoutOrder
Grid.Parent = Container

-- ==========================================
-- Feature Builder Functions (ভবিষ্যতের ফিচার যোগ করার জন্য)
-- ==========================================

-- ১. Spotlight Card Toggle তৈরি করার ফাংশন
local function addFeatureToggle(opts)
	local card = Instance.new("Frame")
	card.BackgroundColor3 = Theme.CardBg
	card.BorderSizePixel = 0
	card.LayoutOrder = opts.Order or 10
	card.Parent = Container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Stroke
	stroke.Transparency = 0.45
	stroke.Thickness = 1
	stroke.Parent = card

	-- ছবির মতো কার্ডের ভেতরে নীল Spotlight Gradient
	local spot = Instance.new("Frame")
	spot.Size = UDim2.new(1, 0, 0.65, 0)
	spot.BackgroundColor3 = Theme.BlueGlow
	spot.BackgroundTransparency = 0.86
	spot.BorderSizePixel = 0
	spot.Parent = card

	local spotCorner = Instance.new("UICorner")
	spotCorner.CornerRadius = UDim.new(0, 12)
	spotCorner.Parent = spot

	local spotGrad = Instance.new("UIGradient")
	spotGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	spotGrad.Rotation = 90
	spotGrad.Parent = spot

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -64, 0, 22)
	titleLbl.Position = UDim2.new(0, 12, 0, 10)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = opts.Name or "Feature"
	titleLbl.TextColor3 = Theme.TextMain
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -64, 0, 18)
	descLbl.Position = UDim2.new(0, 12, 0, 34)
	descLbl.BackgroundTransparency = 1
	descLbl.Text = opts.Desc or "Ready for custom logic"
	descLbl.TextColor3 = Theme.TextSub
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextSize = 10
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextTruncate = Enum.TextTruncate.AtEnd
	descLbl.Parent = card

	local state = opts.Default or false

	local swBtn = Instance.new("TextButton")
	swBtn.Size = UDim2.new(0, 40, 0, 20)
	swBtn.Position = UDim2.new(1, -50, 0.5, -10)
	swBtn.BackgroundColor3 = state and Theme.BlueGlow or Theme.ToggleOff
	swBtn.Text = ""
	swBtn.AutoButtonColor = false
	swBtn.Parent = card

	local swCorner = Instance.new("UICorner")
	swCorner.CornerRadius = UDim.new(1, 0)
	swCorner.Parent = swBtn

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
	knob.BackgroundColor3 = Theme.TextMain
	knob.BorderSizePixel = 0
	knob.Parent = swBtn

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function setState(newVal)
		state = newVal
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		}):Play()
		TweenService:Create(swBtn, TweenInfo.new(0.15), {
			BackgroundColor3 = state and Theme.BlueGlow or Theme.ToggleOff
		}):Play()
		TweenService:Create(stroke, TweenInfo.new(0.15), {
			Color = state and Theme.BlueBright or Theme.Stroke
		}):Play()

		if opts.Callback then
			task.spawn(function()
				opts.Callback(state)
			end)
		end
	end

	swBtn.MouseButton1Click:Connect(function()
		setState(not state)
	end)

	return {
		Set = setState,
		Get = function() return state end
	}
end

-- ২. Action Button Card তৈরি করার ফাংশন
local function addFeatureButton(opts)
	local card = Instance.new("TextButton")
	card.BackgroundColor3 = Theme.CardBg
	card.Text = ""
	card.AutoButtonColor = false
	card.LayoutOrder = opts.Order or 20
	card.Parent = Container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Stroke
	stroke.Transparency = 0.45
	stroke.Thickness = 1
	stroke.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -24, 0, 22)
	titleLbl.Position = UDim2.new(0, 12, 0, 10)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = opts.Name or "Action"
	titleLbl.TextColor3 = Theme.TextMain
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -24, 0, 18)
	descLbl.Position = UDim2.new(0, 12, 0, 34)
	descLbl.BackgroundTransparency = 1
	descLbl.Text = opts.Desc or "Tap to trigger"
	descLbl.TextColor3 = Theme.TextSub
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextSize = 10
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextTruncate = Enum.TextTruncate.AtEnd
	descLbl.Parent = card

	card.MouseButton1Click:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(28, 38, 56) }):Play()
		task.delay(0.12, function()
			TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = Theme.CardBg }):Play()
		end)
		if opts.Callback then
			task.spawn(opts.Callback)
		end
	end)
end

-- ==========================================
-- Placeholder Slots (পরে যে ফিচার বলবেন এখানে বসবে)
-- ==========================================
addFeatureToggle({
	Name = "Feature Slot 01",
	Desc = "Add custom toggle logic later",
	Order = 1,
	Default = false,
	Callback = function(enabled)
		print("[MD_GAMER] Slot 01:", enabled)
	end
})

addFeatureToggle({
	Name = "Feature Slot 02",
	Desc = "Add custom toggle logic later",
	Order = 2,
	Default = false,
	Callback = function(enabled)
		print("[MD_GAMER] Slot 02:", enabled)
	end
})

addFeatureButton({
	Name = "Feature Slot 03",
	Desc = "Add custom button action later",
	Order = 3,
	Callback = function()
		print("[MD_GAMER] Slot 03 triggered")
	end
})

addFeatureButton({
	Name = "Feature Slot 04",
	Desc = "Add custom button action later",
	Order = 4,
	Callback = function()
		print("[MD_GAMER] Slot 04 triggered")
	end
})

-- Floating বাটন দিয়ে UI Show / Hide করা
local visible = true
FloatBtn.MouseButton1Click:Connect(function()
	visible = not visible
	MainFrame.Visible = visible
end)

makeDraggable(MainFrame, TopBar)
makeDraggable(FloatBtn, FloatBtn)

print("MD_GAMER UI Loaded Successfully!")
