--// Core Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Make sure PlayerGui exists
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 10)

--// Create Main ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SubnoatHelperGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999999
ScreenGui.Parent = PlayerGui

--// Configuration Options & States
local States = {
	AutoFly = false,
	DropBrainrot = false,
	SpamBat = false,
	LaggerMode = false,
	NoWalkAnim = false,
	PlateBuilder = false,
}
local CustomSpeed = 16
local FlightSpeed = 250 -- [CUSTOMIZE FLY SPEED HERE] (Default: 250 for instant/ultra-fast travel)

--// 1. Loading Screen & Intro Text
local LoadingScreen = Instance.new("Frame")
LoadingScreen.Size = UDim2.new(1, 0, 1, 0)
LoadingScreen.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
LoadingScreen.ZIndex = 10
LoadingScreen.Parent = ScreenGui

local LoadingText = Instance.new("TextLabel")
LoadingText.Size = UDim2.new(0, 300, 0, 100)
LoadingText.Position = UDim2.new(0.5, -150, 0.4, -50)
LoadingText.BackgroundTransparency = 1
LoadingText.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadingText.Font = Enum.Font.GothamBold
LoadingText.TextSize = 45
LoadingText.Text = "100%"
LoadingText.ZIndex = 11
LoadingText.Parent = LoadingScreen

local SplashText = Instance.new("TextLabel")
SplashText.Size = UDim2.new(0, 600, 0, 100)
SplashText.Position = UDim2.new(0.5, -300, 0.5, 0)
SplashText.BackgroundTransparency = 1
SplashText.TextColor3 = Color3.fromRGB(255, 255, 255)
SplashText.Font = Enum.Font.GothamBlack
SplashText.TextSize = 55
SplashText.Text = "SUBNOAT HELPER"
SplashText.TextTransparency = 1
SplashText.ZIndex = 11
SplashText.Parent = LoadingScreen

--// 2. Side Button Layout
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(0, 150, 0, 350)
ButtonContainer.Position = UDim2.new(0, 15, 0.25, 0)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Visible = false
ButtonContainer.ZIndex = 5
ButtonContainer.Parent = ScreenGui

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ButtonContainer

local function createSideButton(name, text, layoutOrder)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, 0, 0, 28)
	btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Text = text
	btn.LayoutOrder = layoutOrder
	btn.ZIndex = 6
	btn.Parent = ButtonContainer
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(60, 60, 60)
	stroke.Thickness = 1
	stroke.Parent = btn

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 4)
	corner.Parent = btn
	
	return btn
end

local FlyBtn = createSideButton("FlyBtn", "Fly to Closest: OFF", 1)
local BrainrotBtn = createSideButton("BrainrotBtn", "Drop Brainrot: OFF", 2)
local BatBtn = createSideButton("BatBtn", "Spam Bat: OFF", 3)
local LaggerBtn = createSideButton("LaggerBtn", "Lagger Mode: OFF", 4)
local AnimBtn = createSideButton("AnimBtn", "No Walk Anim: OFF", 5)
local PlateBtn = createSideButton("PlateBtn", "Plate Builder: OFF", 6)

local SpeedInput = Instance.new("TextBox")
SpeedInput.Size = UDim2.new(1, 0, 0, 28)
SpeedInput.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.Font = Enum.Font.GothamBold
SpeedInput.TextSize = 11
SpeedInput.Text = "Speed Boost (1-100)"
SpeedInput.PlaceholderText = "Speed..."
SpeedInput.LayoutOrder = 7
SpeedInput.ZIndex = 6
SpeedInput.Parent = ButtonContainer

local InputStroke = Instance.new("UIStroke")
InputStroke.Color = Color3.fromRGB(60, 60, 60)
InputStroke.Parent = SpeedInput
Instance.new("UICorner").Parent = SpeedInput

local CreditsLabel = Instance.new("TextLabel")
CreditsLabel.Size = UDim2.new(1, 0, 0, 35)
CreditsLabel.BackgroundTransparency = 1
CreditsLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
CreditsLabel.Font = Enum.Font.SourceSansBold
CreditsLabel.TextSize = 11
CreditsLabel.TextWrapped = true
CreditsLabel.Text = "Owner: " .. LocalPlayer.Name .. "\n@subnoat hub on TikTok"
CreditsLabel.LayoutOrder = 8
CreditsLabel.ZIndex = 6
CreditsLabel.Parent = ButtonContainer

local function visualToggle(button, state, textOn, textOff)
	if state then
		button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		button.TextColor3 = Color3.fromRGB(0, 0, 0)
		button.Text = textOn
	else
		button.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
		button.Text = textOff
	end
end

-- Instant Load - Skip Loading Animation
task.spawn(function()
	ButtonContainer.Visible = true
	TweenService:Create(SplashText, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
	task.wait(0.5)
	TweenService:Create(SplashText, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
	local fadeTween = TweenService:Create(LoadingScreen, TweenInfo.new(0.2), {BackgroundTransparency = 1})
	fadeTween:Play()
	fadeTween.Completed:Wait()
	LoadingScreen:Destroy()
end)

--// 3. Systems, Mechanics, & Ultra-Fast Engine Control

local function getClosestPlayer()
	local closestPlayer = nil
	local shortestDistance = math.huge
	local myChar = LocalPlayer.Character
	if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return nil end
	
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") then
			if player.Character.Humanoid.Health > 0 then
				local distance = (myChar.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
				if distance < shortestDistance then
					shortestDistance = distance
					closestPlayer = player
				end
			end
		end
	end
	return closestPlayer
end

-- ULTRA-FAST FLIGHT SYSTEM (Vector Trajectory Translation Engine)
RunService.Heartbeat:Connect(function(deltaTime)
	if States.AutoFly then
		local myChar = LocalPlayer.Character
		local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
		
		if myHrp then
			local targetPlayer = getClosestPlayer()
			if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
				local targetHrp = targetPlayer.Character.HumanoidRootPart
				
				-- Kill physics gravity drop completely
				myHrp.Velocity = Vector3.new(0, 0, 0)
				
				-- Target coordinate system calculations
				local targetPosition = targetHrp.Position + Vector3.new(0, 1, 0)
				local directionVector = (targetPosition - myHrp.Position)
				local distance = directionVector.Magnitude
				
				if distance > 2 then
					-- Rapid mathematical positioning based on precise deltaTime framerates
					local moveStep = directionVector.Unit * (FlightSpeed * deltaTime)
					if moveStep.Magnitude > distance then
						myHrp.CFrame = CFrame.new(targetPosition, targetHrp.Position)
					else
						myHrp.CFrame = CFrame.new(myHrp.Position + moveStep, targetHrp.Position)
					end
				else
					myHrp.CFrame = CFrame.new(targetPosition, targetHrp.Position)
				end
			end
		end
	end
end)

FlyBtn.MouseButton1Click:Connect(function()
	States.AutoFly = not States.AutoFly
	visualToggle(FlyBtn, States.AutoFly, "Fly to Closest: ON", "Fly to Closest: OFF")
end)

-- AUTO DROP BRAINROT
BrainrotBtn.MouseButton1Click:Connect(function()
	States.DropBrainrot = not States.DropBrainrot
	visualToggle(BrainrotBtn, States.DropBrainrot, "Drop Brainrot: ON", "Drop Brainrot: OFF")
end)

-- SPAM BAT AUTO
BatBtn.MouseButton1Click:Connect(function()
	States.SpamBat = not States.SpamBat
	visualToggle(BatBtn, States.SpamBat, "Spam Bat: ON", "Spam Bat: OFF")
end)

task.spawn(function()
	while true do
		task.wait(0.1)
		if States.SpamBat then
			local char = LocalPlayer.Character
			if char then
				local bat = char:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
				if bat then
					if not char:FindFirstChild(bat.Name) then 
						char.Humanoid:EquipTool(bat) 
					end
					bat:Activate()
				end
			end
		end
	end
end)

-- LAGGER MODE
LaggerBtn.MouseButton1Click:Connect(function()
	States.LaggerMode = not States.LaggerMode
	visualToggle(LaggerBtn, States.LaggerMode, "Lagger Mode: ON", "Lagger Mode: OFF")
	
	local char = LocalPlayer.Character
	if char and char:FindFirstChildOfClass("Humanoid") then
		char.Humanoid.WalkSpeed = States.LaggerMode and 8 or CustomSpeed
	end
end)

-- NO WALKING ANIMATION
AnimBtn.MouseButton1Click:Connect(function()
	States.NoWalkAnim = not States.NoWalkAnim
	visualToggle(AnimBtn, States.NoWalkAnim, "No Walk Anim: ON", "No Walk Anim: OFF")
	
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("Animate") then
		char.Animate.Disabled = States.NoWalkAnim
	end
end)

-- SPEED BOOST
SpeedInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		local num = tonumber(SpeedInput.Text)
		if num then
			CustomSpeed = math.clamp(num, 1, 100)
			SpeedInput.Text = "Speed: " .. tostring(CustomSpeed)
			
			local char = LocalPlayer.Character
			if char and char:FindFirstChildOfClass("Humanoid") and not States.LaggerMode then
				char.Humanoid.WalkSpeed = CustomSpeed
			end
		else
			SpeedInput.Text = "Max 100"
		end
	end
end)

-- AUTO PLATE BUILDER 
local CurrentPlate = nil
PlateBtn.MouseButton1Click:Connect(function()
	States.PlateBuilder = not States.PlateBuilder
	visualToggle(PlateBtn, States.PlateBuilder, "Plate Builder: ON", "Plate Builder: OFF")
	
	if not States.PlateBuilder and CurrentPlate then
		CurrentPlate:Destroy()
		CurrentPlate = nil
	end
end)

RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	if States.PlateBuilder and char and char:FindFirstChild("HumanoidRootPart") then
		local hrp = char.HumanoidRootPart
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = {char, CurrentPlate}
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		
		local hitRay = workspace:Raycast(hrp.Position, Vector3.new(0, -5.5, 0), rayParams)
		
		if not hitRay then
			if not CurrentPlate then
				CurrentPlate = Instance.new("Part")
				CurrentPlate.Size = Vector3.new(6, 0.5, 6)
				CurrentPlate.Anchored = true
				CurrentPlate.Material = Enum.Material.Neon
				CurrentPlate.Color = Color3.fromRGB(255, 255, 255)
				CurrentPlate.Parent = workspace
			end
			CurrentPlate.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.2, hrp.Position.Z)
		else
			if CurrentPlate then
				CurrentPlate:Destroy()
				CurrentPlate = nil
			end
		end
	elseif not States.PlateBuilder and CurrentPlate then
		CurrentPlate:Destroy()
		CurrentPlate = nil
	end
end)

-- Respawn Hooks
LocalPlayer.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid")
	task.wait(0.4)
	if States.NoWalkAnim and char:FindFirstChild("Animate") then
		char.Animate.Disabled = true
	end
	if States.LaggerMode then
		hum.WalkSpeed = 8
	else
		hum.WalkSpeed = CustomSpeed
	end
end