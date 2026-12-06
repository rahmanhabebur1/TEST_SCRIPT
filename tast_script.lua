local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local ESP_ENABLED = false
local connections = {}
local playerVisuals = {}

local COLOR_RED = Color3.fromRGB(255, 50, 50)
local COLOR_YELLOW = Color3.fromRGB(255, 220, 40)
local COLOR_GREEN = Color3.fromRGB(50, 235, 95)
local COLOR_BLUE = Color3.fromRGB(55, 140, 255)

local function getUIParent()
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function()
	local parent = getUIParent()
	local oldGui = parent:FindFirstChild("FFZ_ESP_UI")
	if oldGui then
		oldGui:Destroy()
	end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FFZ_ESP_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = getUIParent()

local FloatingIcon = Instance.new("TextButton")
FloatingIcon.Name = "FF_Icon"
FloatingIcon.Size = UDim2.new(0, 46, 0, 46)
FloatingIcon.Position = UDim2.new(0.07, 0, 0.25, 0)
FloatingIcon.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
FloatingIcon.BackgroundTransparency = 0.1
FloatingIcon.Text = "FF"
FloatingIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingIcon.Font = Enum.Font.GothamBlack
FloatingIcon.TextSize = 18
FloatingIcon.BorderSizePixel = 0
FloatingIcon.Active = true
FloatingIcon.Parent = ScreenGui

Instance.new("UICorner", FloatingIcon).CornerRadius = UDim.new(1, 0)

local IconStroke = Instance.new("UIStroke")
IconStroke.Color = Color3.fromRGB(255, 70, 70)
IconStroke.Thickness = 1.5
IconStroke.Parent = FloatingIcon

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 190, 0, 96)
MainFrame.Position = UDim2.new(0.15, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -16, 0, 24)
TitleLabel.Position = UDim2.new(0, 8, 0, 6)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "FFZ MAX"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 12
TitleLabel.Parent = MainFrame

local EspToggle = Instance.new("TextButton")
EspToggle.Size = UDim2.new(1, -24, 0, 38)
EspToggle.Position = UDim2.new(0, 12, 0, 38)
EspToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
EspToggle.Text = "ESP: OFF"
EspToggle.TextColor3 = Color3.fromRGB(240, 240, 245)
EspToggle.Font = Enum.Font.GothamBold
EspToggle.TextSize = 13
EspToggle.BorderSizePixel = 0
EspToggle.Parent = MainFrame

Instance.new("UICorner", EspToggle).CornerRadius = UDim.new(0, 8)

local dragging = false
local dragStart, startPos
local moved = false

table.insert(connections, FloatingIcon.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		moved = false
		dragStart = input.Position
		startPos = FloatingIcon.Position
	end
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		if delta.Magnitude > 6 then
			moved = true
		end
		FloatingIcon.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		if dragging and not moved then
			MainFrame.Visible = not MainFrame.Visible
		end
		dragging = false
	end
end))
local function isTeammate(player)
	if not LocalPlayer.Team or not player.Team then
		return false
	end
	return LocalPlayer.Team == player.Team
end

local function isBehindWall(character, targetPart)
	local camera = workspace.CurrentCamera
	if not camera or not targetPart then
		return true
	end

	local origin = camera.CFrame.Position
	local direction = targetPart.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude

	local ignoreList = {}
	if LocalPlayer.Character then
		table.insert(ignoreList, LocalPlayer.Character)
	end
	table.insert(ignoreList, character)
	params.FilterDescendantsInstances = ignoreList

	local result = workspace:Raycast(origin, direction, params)
	return result ~= nil
end

local function getEquippedWeapon(character)
	if not character then
		return nil
	end
	for _, item in ipairs(character:GetChildren()) do
		if item:IsA("Tool") then
			return item
		end
	end
	return nil
end

local function clearPlayerVisual(player)
	local data = playerVisuals[player]
	if data then
		pcall(function()
			if data.bodyHighlight then
				data.bodyHighlight:Destroy()
			end
			if data.weaponHighlight then
				data.weaponHighlight:Destroy()
			end
			if data.billboard then
				data.billboard:Destroy()
			end
		end)
		playerVisuals[player] = nil
	end
end

local function clearAllESP()
	for player in pairs(playerVisuals) do
		clearPlayerVisual(player)
	end
end

local function ensurePlayerVisual(player)
	if player == LocalPlayer or not ESP_ENABLED then
		clearPlayerVisual(player)
		return
	end

	local char = player.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local head = char and char:FindFirstChild("Head")

	if not char or not humanoid or humanoid.Health <= 0 or not head then
		clearPlayerVisual(player)
		return
	end

	local data = playerVisuals[player]
	if not data or data.character ~= char then
		clearPlayerVisual(player)

		local bodyHL = Instance.new("Highlight")
		bodyHL.Name = "FF_BodyHL"
		bodyHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		bodyHL.FillTransparency = 0.45
		bodyHL.OutlineTransparency = 0
		bodyHL.Adornee = char
		bodyHL.Parent = char

		local weaponHL = Instance.new("Highlight")
		weaponHL.Name = "FF_WeaponHL"
		weaponHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		weaponHL.FillTransparency = 0.35
		weaponHL.OutlineTransparency = 0
		weaponHL.Parent = char

		local bb = Instance.new("BillboardGui")
		bb.Name = "FF_NameTag"
		bb.Adornee = head
		bb.Size = UDim2.new(0, 140, 0, 24)
		bb.StudsOffset = Vector3.new(0, 2.2, 0)
		bb.AlwaysOnTop = true
		bb.Parent = head

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 1, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.BorderSizePixel = 0
		nameLabel.Text = player.Name
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.TextSize = 13
		nameLabel.TextStrokeTransparency = 0.2
		nameLabel.Parent = bb

		data = {
			character = char,
			head = head,
			bodyHighlight = bodyHL,
			weaponHighlight = weaponHL,
			billboard = bb,
			nameLabel = nameLabel
		}
		playerVisuals[player] = data
	end

	local weapon = getEquippedWeapon(char)
	if weapon then
		data.weaponHighlight.Adornee = weapon
		data.weaponHighlight.Enabled = true
	else
		data.weaponHighlight.Adornee = nil
		data.weaponHighlight.Enabled = false
	end

	local teammate = isTeammate(player)
	local blocked = isBehindWall(char, head)
	local activeColor

	if teammate then
		activeColor = blocked and COLOR_BLUE or COLOR_GREEN
		data.nameLabel.TextColor3 = COLOR_GREEN
	else
		activeColor = blocked and COLOR_YELLOW or COLOR_RED
		data.nameLabel.TextColor3 = COLOR_RED
	end

	data.bodyHighlight.FillColor = activeColor
	data.bodyHighlight.OutlineColor = activeColor

	if data.weaponHighlight.Enabled then
		data.weaponHighlight.FillColor = activeColor
		data.weaponHighlight.OutlineColor = activeColor
	end
end

table.insert(connections, EspToggle.MouseButton1Click:Connect(function()
	ESP_ENABLED = not ESP_ENABLED
	if ESP_ENABLED then
		EspToggle.Text = "ESP: ON"
		EspToggle.BackgroundColor3 = Color3.fromRGB(32, 130, 75)
	else
		EspToggle.Text = "ESP: OFF"
		EspToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
		clearAllESP()
	end
end))

table.insert(connections, RunService.RenderStepped:Connect(function()
	if not ESP_ENABLED then
		return
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			pcall(function()
				ensurePlayerVisual(player)
			end)
		end
	end
end))

table.insert(connections, Players.PlayerRemoving:Connect(function(player)
	clearPlayerVisual(player)
end))
