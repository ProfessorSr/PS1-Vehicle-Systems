local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = script.Parent
local bridge = gui:WaitForChild("Bridge")
local remote = bridge:WaitForChild("Remote").Value
local vehicleModel = bridge:WaitForChild("VehicleModel").Value
local stateFolderName = bridge:WaitForChild("StateFolderName").Value
local config = require(gui:WaitForChild("KeyFobConfig"))

local root = Instance.new("Frame")
root.Name = "Root"
root.AnchorPoint = Vector2.new(1, 1)
root.Position = UDim2.new(1, -18, 1, -18)
root.Size = UDim2.new(0, 248, 0, 116)
root.BackgroundColor3 = Color3.fromRGB(10, 14, 20)
root.BackgroundTransparency = 0.12
root.BorderSizePixel = 0
root.Visible = false
root.Parent = gui

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(85, 170, 255)
stroke.Thickness = 1
stroke.Transparency = 0.1
stroke.Parent = root

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = root

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 14, 0, 8)
title.Size = UDim2.new(1, -28, 0, 18)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(230, 235, 245)
title.Text = tostring(config.Title or "KEY FOB")
title.Parent = root

local subtitle = Instance.new("TextLabel")
subtitle.Name = "Subtitle"
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.new(0, 14, 0, 28)
subtitle.Size = UDim2.new(1, -28, 0, 14)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.TextColor3 = Color3.fromRGB(145, 155, 170)
subtitle.Text = "Visible only outside vehicle while in freecam"
subtitle.Parent = root

local buttonRow = Instance.new("Frame")
buttonRow.Name = "Buttons"
buttonRow.BackgroundTransparency = 1
buttonRow.Position = UDim2.new(0, 12, 0, 54)
buttonRow.Size = UDim2.new(1, -24, 0, 48)
buttonRow.Parent = root

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0, 10)
layout.Parent = buttonRow

local buttonsById = {}

local function makeButton(id, label)
	local btn = Instance.new("TextButton")
	btn.Name = id
	btn.Size = UDim2.new(0, 102, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(235, 240, 248)
	btn.Text = label
	btn.Parent = buttonRow

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 10)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = Color3.fromRGB(75, 90, 115)
	btnStroke.Thickness = 1
	btnStroke.Parent = btn

	buttonsById[id] = btn
	return btn
end

makeButton("DoorLock", "LOCK")
makeButton("Trunk", "TRUNK")
makeButton("Alarm", "ARM")
makeButton("RemoteStart", "REMOTE")

local function getStateFolder()
	if not vehicleModel or not vehicleModel.Parent then
		return nil
	end
	return vehicleModel:FindFirstChild(stateFolderName)
end

local function getHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end

local function isOutsideVehicle()
	local humanoid = getHumanoid()
	local seatPart = humanoid and humanoid.SeatPart
	return not (seatPart and vehicleModel and seatPart:IsDescendantOf(vehicleModel))
end

local function isFreecam()
	return player:GetAttribute("PR1CameraMode") == "freecam"
end

local function pulseButton(button)
	if not button then
		return
	end
	local original = button.BackgroundColor3
	button.BackgroundColor3 = Color3.fromRGB(50, 110, 180)
	task.delay(0.14, function()
		if button and button.Parent then
			button.BackgroundColor3 = original
		end
	end)
end

local stateConn = nil
local function updateDoorLockLabel()
	local button = buttonsById.DoorLock
	if not button then
		return
	end
	local state = getStateFolder()
	local locked = state and state:FindFirstChild("DoorLocked")
	local isLocked = locked and locked:IsA("BoolValue") and locked.Value == true or false
	button.Text = isLocked and "UNLOCK" or "LOCK"
end

local function updateAlarmLabel()
	local button = buttonsById.Alarm
	if not button then
		return
	end
	local state = getStateFolder()
	local armed = state and state:FindFirstChild("AlarmArmed")
	local isArmed = armed and armed:IsA("BoolValue") and armed.Value == true or false
	button.Text = isArmed and "DISARM" or "ARM"
end

local function updateRemoteStartLabel()
	local button = buttonsById.RemoteStart
	if not button then
		return
	end
	local state = getStateFolder()
	local active = state and state:FindFirstChild("RemoteStartActive")
	local isActive = active and active:IsA("BoolValue") and active.Value == true or false
	button.Text = isActive and "STOP" or "REMOTE"
end

local function bindStateFolder()
	if stateConn then
		for _, conn in ipairs(stateConn) do
			conn:Disconnect()
		end
		stateConn = nil
	end
	local state = getStateFolder()
	stateConn = {}
	local locked = state and state:FindFirstChild("DoorLocked")
	if locked and locked:IsA("BoolValue") then
		table.insert(stateConn, locked.Changed:Connect(updateDoorLockLabel))
	end
	local armed = state and state:FindFirstChild("AlarmArmed")
	if armed and armed:IsA("BoolValue") then
		table.insert(stateConn, armed.Changed:Connect(updateAlarmLabel))
	end
	local remoteStart = state and state:FindFirstChild("RemoteStartActive")
	if remoteStart and remoteStart:IsA("BoolValue") then
		table.insert(stateConn, remoteStart.Changed:Connect(updateRemoteStartLabel))
	end
	updateDoorLockLabel()
	updateAlarmLabel()
	updateRemoteStartLabel()
end

buttonsById.DoorLock.MouseButton1Click:Connect(function()
	pulseButton(buttonsById.DoorLock)
	remote:FireServer("ToggleDoorLock")
end)

buttonsById.Trunk.MouseButton1Click:Connect(function()
	pulseButton(buttonsById.Trunk)
	remote:FireServer("ToggleTrunk")
end)

buttonsById.Alarm.MouseButton1Click:Connect(function()
	pulseButton(buttonsById.Alarm)
	remote:FireServer("ToggleAlarmArm")
end)

buttonsById.RemoteStart.MouseButton1Click:Connect(function()
	pulseButton(buttonsById.RemoteStart)
	remote:FireServer("ToggleRemoteStart")
end)

if vehicleModel then
	vehicleModel.ChildAdded:Connect(function(child)
		if child.Name == stateFolderName then
			bindStateFolder()
		end
	end)
	vehicleModel.ChildRemoved:Connect(function(child)
		if child.Name == stateFolderName then
			bindStateFolder()
		end
	end)
end

bindStateFolder()

RunService.RenderStepped:Connect(function()
	root.Visible = isOutsideVehicle() and isFreecam()
end)
