-- ==========================================
-- MD_GAMER SCRIPT
-- Features: Floating 🗝️ Icon, Unique UI,
--           View Chest ESP (Diamond/Gold/Silver),
--           God Mode (No-Gravity + Joystick Normal Speed + Instant Stop + Noclip)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- States
local chestEspEnabled = false
local godModeEnabled = false
local espObjects = {}
local bodyVelocity = nil
local bodyGyro = nil

-- Helper: Safe Parent for GUI
local function getGuiParent()
	local success, result = pcall(function()
		return CoreGui:FindFirstChild("RobloxGui") or CoreGui
	end)
	if success and result then
		return result
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

-- ==========================================
-- CHEST ESP SYSTEM
-- ==========================================
local function classifyChest(instance)
	local fullText = string.lower(instance.Name)
	if instance.Parent and instance.Parent:IsA("Model") then
		fullText = fullText .. " " .. string.lower(instance.Parent.Name)
	end

	if string.find(fullText, "diamond") then
		return "Diamond Chest", Color3.fromRGB(0, 235, 255)
	elseif string.find(fullText, "gold") then
		return "Gold Chest", Color3.fromRGB(255, 204, 0)
	elseif string.find(fullText, "silver") then
		return "Silver Chest", Color3.fromRGB(205, 215, 230)
	elseif string.find(fullText, "chest") then
		return "Chest", Color3.fromRGB(165, 120, 255)
	end
	return nil, nil
end

local function getChestAdornee(instance)
	if instance:IsA("BasePart") then
		return instance
	elseif instance:IsA("Model") then
		if instance.PrimaryPart then
			return instance.PrimaryPart
		end
		for _, child in ipairs(instance:GetDescendants()) do
			if child:IsA("BasePart") then
				return child
			end
		end
	end
	return nil
end

local function clearAllChestESP()
	for _, item in ipairs(espObjects) do
		if item and item.Parent then
			item:Destroy()
		end
	end
	table.clear(espObjects)
end

local function createChestESP(adornee, labelText, color)
	if not adornee or not adornee.Parent then return end

	-- Avoid duplicate ESP on same chest
	if adornee:FindFirstChild("MD_ChestESP") then return end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "MD_ChestESP"
	billboard.Adornee = adornee
	billboard.Size = UDim2.new(0, 130, 0, 28)
	billboard.StudsOffset = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = adornee

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.new(1, 0, 1, 0)
	tag.BackgroundColor3 = Color3.fromRGB(16, 14, 26)
	tag.BackgroundTransparency = 0.25
	tag.BorderSizePixel = 0
	tag.Text = labelText
	tag.TextColor3 = color
	tag.TextStrokeTransparency = 0.2
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 12
	tag.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = tag

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 1
	stroke.Transparency = 0.35
	stroke.Parent = tag

	table.insert(espObjects, billboard)
end

local function refreshChestESP()
	clearAllChestESP()
	if not chestEspEnabled then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		local chestName, chestColor = classifyChest(obj)
		if chestName then
			local adornee = getChestAdornee(obj)
			if adornee then
				createChestESP(adornee, chestName, chestColor)
			end
		end
	end
end

task.spawn(function()
	while true do
		if chestEspEnabled then
			refreshChestESP()
		end
		task.wait(2.5)
	end
end)

-- ==========================================
-- GOD MODE SYSTEM (No-Gravity + Joystick Normal Speed + Instant Stop + Noclip)
-- ==========================================
local function cleanupGodForces()
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
end

local function setupGodForces(hrp)
	cleanupGodForces()
	if not hrp then return end

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "MD_GodVelocity"
	bodyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = hrp

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Name = "MD_GodGyro"
	bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bodyGyro.P = 5000
	bodyGyro.CFrame = hrp.CFrame
	bodyGyro.Parent = hrp
end

local function applyNoclipToCharacter(character, state)
	if not character then return end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not state
		end
	end
end

local function setGodMode(enabled)
	godModeEnabled = enabled
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")

	if enabled then
		if humanoid then
			humanoid.PlatformStand = false
		end
		if hrp then
			setupGodForces(hrp)
		end
		applyNoclipToCharacter(character, true)
	else
		cleanupGodForces()
		applyNoclipToCharacter(character, false)
		if humanoid then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end
end

-- Continuous loop for Noclip + Joystick Movement + Instant Stop when released
RunService.Heartbeat:Connect(function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")

	if not godModeEnabled then
		if bodyVelocity or bodyGyro then
			cleanupGodForces()
		end
		return
	end

	if not character or not humanoid or not hrp then return end

	-- Keep walls/ground pass-through active
	applyNoclipToCharacter(character, true)

	if not bodyVelocity or not bodyVelocity.Parent or not bodyGyro or not bodyGyro.Parent then
		setupGodForces(hrp)
	end

	local moveDir = humanoid.MoveDirection
	local moveSpeed = humanoid.WalkSpeed > 0 and humanoid.WalkSpeed or 16

	if moveDir.Magnitude > 0.05 then
		-- Move along joystick/input direction at normal walk speed
		local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
		if flatDir.Magnitude > 0 then
			flatDir = flatDir.Unit
			bodyVelocity.Velocity = flatDir * moveSpeed
			bodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + flatDir)
		else
			bodyVelocity.Velocity = Vector3.zero
		end
	else
		-- Instant stop right where released
		bodyVelocity.Velocity = Vector3.zero
		bodyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + hrp.CFrame.LookVector)
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	task.wait(0.4)
	if godModeEnabled then
		setGodMode(true)
	end
	if chestEspEnabled then
		refreshChestESP()
	end
end)

-- ==========================================
-- UNIQUE UI (Floating 🗝️ Icon + MD_GAMER SCRIPT Panel)
-- ==========================================
local oldGui = getGuiParent():FindFirstChild("MD_GAMER_GUI")
if oldGui then
	oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MD_GAMER_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = getGuiParent()

-- Helper for smooth dragging without blocking gameplay
local function makeDraggable(guiObject)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = guiObject.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			guiObject.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Floating 🗝️ Toggle Icon (Visible immediately on script start)
local KeyButton = Instance.new("TextButton")
KeyButton.Name = "FloatingKeyIcon"
KeyButton.Size = UDim2.new(0, 48, 0, 48)
KeyButton.Position = UDim2.new(0, 18, 0.36, 0)
KeyButton.BackgroundColor3 = Color3.fromRGB(20, 17, 36)
KeyButton.BorderSizePixel = 0
KeyButton.Text = "🗝️"
KeyButton.TextSize = 24
KeyButton.Font = Enum.Font.GothamBold
KeyButton.Parent = ScreenGui

local KeyCorner = Instance.new("UICorner")
KeyCorner.CornerRadius = UDim.new(1, 0)
KeyCorner.Parent = KeyButton

local KeyStroke = Instance.new("UIStroke")
KeyStroke.Color = Color3.fromRGB(0, 235, 255)
KeyStroke.Thickness = 2
KeyStroke.Parent = KeyButton

local KeyGradient = Instance.new("UIGradient")
KeyGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 24, 58)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 24, 38))
}
KeyGradient.Rotation = 45
KeyGradient.Parent = KeyButton

makeDraggable(KeyButton)

-- Main Menu Frame (Hidden until 🗝️ is clicked)
local MainPanel = Instance.new("Frame")
MainPanel.Name = "MainMenu"
MainPanel.Size = UDim2.new(0, 250, 0, 178)
MainPanel.Position = UDim2.new(0.5, -125, 0.35, -89)
MainPanel.BackgroundColor3 = Color3.fromRGB(16, 14, 26)
MainPanel.BorderSizePixel = 0
MainPanel.Visible = false
MainPanel.Parent = ScreenGui

local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 14)
PanelCorner.Parent = MainPanel

local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(130, 85, 255)
PanelStroke.Thickness = 1.6
PanelStroke.Parent = MainPanel

local PanelGradient = Instance.new("UIGradient")
PanelGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 18, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 15, 26))
}
PanelGradient.Rotation = 135
PanelGradient.Parent = MainPanel

makeDraggable(MainPanel)

-- Top Header with MD_GAMER SCRIPT
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Color3.fromRGB(28, 22, 50)
Header.BorderSizePixel = 0
Header.Parent = MainPanel

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 14)
HeaderCorner.Parent = Header

local AccentLine = Instance.new("Frame")
AccentLine.Size = UDim2.new(1, -24, 0, 2)
AccentLine.Position = UDim2.new(0, 12, 1, -2)
AccentLine.BackgroundColor3 = Color3.fromRGB(0, 235, 255)
AccentLine.BorderSizePixel = 0
AccentLine.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -16, 1, 0)
TitleLabel.Position = UDim2.new(0, 8, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "MD_GAMER SCRIPT"
TitleLabel.TextColor3 = Color3.fromRGB(240, 248, 255)
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Center
TitleLabel.Parent = Header

-- Helper for Styled Option Buttons
local function createOptionButton(name, yPos)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -28, 0, 44)
	btn.Position = UDim2.new(0, 14, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(26, 24, 42)
	btn.BorderSizePixel = 0
	btn.Text = name .. " : OFF"
	btn.TextColor3 = Color3.fromRGB(205, 210, 230)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = MainPanel

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(75, 65, 120)
	stroke.Thickness = 1.2
	stroke.Parent = btn

	return btn, stroke
end

local ViewChestBtn, ChestStroke = createOptionButton("View Chest", 56)
local GodModeBtn, GodStroke = createOptionButton("God Mode", 112)

-- Toggle Main Menu via 🗝️ Icon
KeyButton.MouseButton1Click:Connect(function()
	MainPanel.Visible = not MainPanel.Visible
end)

-- View Chest Button Logic
ViewChestBtn.MouseButton1Click:Connect(function()
	chestEspEnabled = not chestEspEnabled
	if chestEspEnabled then
		ViewChestBtn.Text = "View Chest : ON"
		ViewChestBtn.BackgroundColor3 = Color3.fromRGB(16, 65, 82)
		ViewChestBtn.TextColor3 = Color3.fromRGB(0, 245, 255)
		ChestStroke.Color = Color3.fromRGB(0, 245, 255)
		refreshChestESP()
	else
		ViewChestBtn.Text = "View Chest : OFF"
		ViewChestBtn.BackgroundColor3 = Color3.fromRGB(26, 24, 42)
		ViewChestBtn.TextColor3 = Color3.fromRGB(205, 210, 230)
		ChestStroke.Color = Color3.fromRGB(75, 65, 120)
		clearAllChestESP()
	end
end)

-- God Mode Button Logic
GodModeBtn.MouseButton1Click:Connect(function()
	local nextState = not godModeEnabled
	setGodMode(nextState)

	if nextState then
		GodModeBtn.Text = "God Mode : ON"
		GodModeBtn.BackgroundColor3 = Color3.fromRGB(68, 28, 98)
		GodModeBtn.TextColor3 = Color3.fromRGB(220, 175, 255)
		GodStroke.Color = Color3.fromRGB(190, 120, 255)
	else
		GodModeBtn.Text = "God Mode : OFF"
		GodModeBtn.BackgroundColor3 = Color3.fromRGB(26, 24, 42)
		GodModeBtn.TextColor3 = Color3.fromRGB(205, 210, 230)
		GodStroke.Color = Color3.fromRGB(75, 65, 120)
	end
end)
