local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = script.Parent
local bridge = gui:WaitForChild("Bridge")
local remote = bridge:WaitForChild("Remote").Value
local seat = bridge:WaitForChild("Seat").Value
local bridgeSeatNameValue = bridge:FindFirstChild("SeatName")
local config = require(gui:WaitForChild("VehicleSystemsConfig"))
local pluginConfigsFolder = gui:WaitForChild("PluginConfigs")
local gaugesConfig = require(pluginConfigsFolder:WaitForChild("Gauges"))
local ENTER_VEHICLE_KEY = (config.Keybinds and config.Keybinds.EnterVehicle) or Enum.KeyCode.R
local EXIT_VEHICLE_KEY = (config.Keybinds and config.Keybinds.ExitVehicle) or Enum.KeyCode.Y

if not remote or not remote:IsA("RemoteEvent") then
	warn("[VehicleSystemsClient] Missing remote")
	return
end
if not seat or not (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
	warn("[VehicleSystemsClient] Missing seat")
	return
end

local seatName = (bridgeSeatNameValue and bridgeSeatNameValue:IsA("StringValue") and bridgeSeatNameValue.Value) or seat.Name
local isPassengerSeat = string.match(seatName, "PassSeat$") ~= nil
local isDriverSeat = not isPassengerSeat and (seat.Name == config.SeatName)

local pluginSeatAccessFolder = bridge:FindFirstChild("PluginSeatAccess")
local pluginRoleBySeatName = {}
local pluginDriverRole = nil
if pluginSeatAccessFolder then
	local driverRoleValue = pluginSeatAccessFolder:FindFirstChild("DriverRole")
	if driverRoleValue and driverRoleValue:IsA("StringValue") then
		pluginDriverRole = driverRoleValue.Value
	end
	local roleBySeatFolder = pluginSeatAccessFolder:FindFirstChild("RoleBySeatName")
	if roleBySeatFolder then
		for _, child in ipairs(roleBySeatFolder:GetChildren()) do
			if child:IsA("StringValue") and type(child.Name) == "string" and child.Name ~= "" then
				pluginRoleBySeatName[child.Name] = child.Value
			end
		end
	end
end

local seatScopedActionsBySeatName = {}
local seatScopedActionsFolder = bridge:FindFirstChild("SeatScopedActions")
if seatScopedActionsFolder then
	for _, seatFolder in ipairs(seatScopedActionsFolder:GetChildren()) do
		if seatFolder:IsA("Folder") and type(seatFolder.Name) == "string" and seatFolder.Name ~= "" then
			local allowedActions = {}
			for _, child in ipairs(seatFolder:GetChildren()) do
				if child:IsA("BoolValue") and child.Value == true then
					allowedActions[child.Name] = true
				end
			end
			seatScopedActionsBySeatName[seatFolder.Name] = allowedActions
		end
	end
end

local entryActionRoles = {}
local entryActionRolesFolder = bridge:FindFirstChild("EntryActionRoles")
if entryActionRolesFolder then
	for _, child in ipairs(entryActionRolesFolder:GetChildren()) do
		if child:IsA("StringValue") and type(child.Name) == "string" and child.Name ~= "" then
			entryActionRoles[child.Name] = child.Value
		end
	end
end

local windowActionByRole = {}
local windowAllAction = nil
local windowActionsFolder = bridge:FindFirstChild("WindowActions")
if windowActionsFolder then
	for _, child in ipairs(windowActionsFolder:GetChildren()) do
		if child:IsA("StringValue") then
			if child.Name == "All" then
				windowAllAction = child.Value
			else
				windowActionByRole[child.Name] = child.Value
			end
		end
	end
end

local function getSeatSuffix(name)
	if type(name) ~= "string" then
		return nil
	end
	local roleName = pluginRoleBySeatName[name]
	if name == config.SeatName and type(pluginDriverRole) == "string" and pluginDriverRole ~= "" then
		roleName = pluginDriverRole
	end
	if type(roleName) ~= "string" then
		return nil
	end
	return string.match(roleName, "^Door(%u%u)$")
end

local passengerSeatSuffix = getSeatSuffix(seatName)

local function getEntryRoleForSeatName(name)
	if name == config.SeatName and type(pluginDriverRole) == "string" and pluginDriverRole ~= "" then
		return pluginDriverRole
	end
	return pluginRoleBySeatName[name]
end

local function canUseActionForSeat(action)
	if not isPassengerSeat then
		return true
	end
	local allowedActions = seatScopedActionsBySeatName[seatName]
	return allowedActions and allowedActions[action] == true or false
end

local actionByKey = {
}

local pluginKeybindsFolder = bridge:FindFirstChild("PluginKeybinds")
if pluginKeybindsFolder then
	for _, child in ipairs(pluginKeybindsFolder:GetChildren()) do
		if child:IsA("StringValue") and type(child.Name) == "string" and child.Name ~= "" then
			local keyCode = Enum.KeyCode[child.Value]
			if keyCode then
				actionByKey[keyCode] = child.Name
			end
		end
	end
end

local pluginHoldBoolActionsByKey = {}
local pluginHoldPhaseBindingsByKey = {}
local pluginHeldActions = {}
local pluginInputBindingsFolder = bridge:FindFirstChild("PluginInputBindings")
if pluginInputBindingsFolder then
	for _, child in ipairs(pluginInputBindingsFolder:GetChildren()) do
		if child:IsA("Folder") and type(child.Name) == "string" and child.Name ~= "" then
			local keyCodeValue = child:FindFirstChild("KeyCode")
			local alternateKeyCodeValue = child:FindFirstChild("AlternateKeyCode")
			local modeValue = child:FindFirstChild("Mode")
			local stopSoundsValue = child:FindFirstChild("StopSounds")
			local keyCode = keyCodeValue and keyCodeValue:IsA("StringValue") and Enum.KeyCode[keyCodeValue.Value] or nil
			local alternateKeyCode = alternateKeyCodeValue and alternateKeyCodeValue:IsA("StringValue") and Enum.KeyCode[alternateKeyCodeValue.Value] or nil
			local mode = modeValue and modeValue:IsA("StringValue") and modeValue.Value or "Tap"
			local bindingSpec = {
				Action = child.Name,
				StopSounds = stopSoundsValue and stopSoundsValue:IsA("StringValue") and stopSoundsValue.Value or "",
			}
			local function registerBinding(targetKeyCode)
				if not targetKeyCode then
					return
				end
				if mode == "HoldBool" then
					pluginHoldBoolActionsByKey[targetKeyCode] = child.Name
				elseif mode == "HoldPhase" then
					pluginHoldPhaseBindingsByKey[targetKeyCode] = bindingSpec
				else
					actionByKey[targetKeyCode] = child.Name
				end
			end
			registerBinding(keyCode)
			registerBinding(alternateKeyCode)
		end
	end
end

local pluginPowerActions = {}
local pluginPowerActionsFolder = bridge:FindFirstChild("PluginPowerActions")
if pluginPowerActionsFolder then
	for _, child in ipairs(pluginPowerActionsFolder:GetChildren()) do
		if child:IsA("BoolValue") and child.Value == true then
			pluginPowerActions[child.Name] = true
		end
	end
end

local function cloneTableShallow(source)
	local out = {}
	for key, value in pairs(source or {}) do
		out[key] = value
	end
	return out
end

local function mergePluginSounds(baseSounds, pluginFolder)
	local merged = cloneTableShallow(baseSounds)
	if not pluginFolder then
		return merged
	end
	for _, soundFolder in ipairs(pluginFolder:GetChildren()) do
		if soundFolder:IsA("Folder") and type(soundFolder.Name) == "string" and soundFolder.Name ~= "" then
			local spec = cloneTableShallow(merged[soundFolder.Name])
			for _, valueObj in ipairs(soundFolder:GetChildren()) do
				if valueObj:IsA("StringValue") or valueObj:IsA("NumberValue") or valueObj:IsA("BoolValue") then
					spec[valueObj.Name] = valueObj.Value
				end
			end
			merged[soundFolder.Name] = spec
		end
	end
	return merged
end

local function loadPluginClientAudioRules(pluginFolder)
	local rules = {}
	if not pluginFolder then
		return rules
	end
	for _, ruleFolder in ipairs(pluginFolder:GetChildren()) do
		if ruleFolder:IsA("Folder") then
			local rule = {}
			for _, valueObj in ipairs(ruleFolder:GetChildren()) do
				if valueObj:IsA("StringValue") or valueObj:IsA("NumberValue") or valueObj:IsA("BoolValue") then
					rule[valueObj.Name] = valueObj.Value
				end
			end
			if type(rule.Type) == "string" and type(rule.State) == "string" and type(rule.Sound) == "string" then
				table.insert(rules, rule)
			end
		end
	end
	return rules
end

local function parseStateList(listText)
	local out = {}
	if type(listText) ~= "string" then
		return out
	end
	for token in string.gmatch(listText, "[^,]+") do
		local trimmed = string.gsub(token, "^%s+", "")
		trimmed = string.gsub(trimmed, "%s+$", "")
		if trimmed ~= "" then
			table.insert(out, trimmed)
		end
	end
	return out
end

local function getCarModel()
	return seat:FindFirstAncestorOfClass("Model")
end

local function getStateFolder()
	local car = getCarModel()
	if not car then
		return nil
	end
	return car:FindFirstChild(config.StateFolderName)
end

local function isDrivingThisVehicle()
	local character = player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.SeatPart == seat
end

local function isSeatedInThisVehicle()
	local character = player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local seatPart = humanoid and humanoid.SeatPart
	local car = getCarModel()
	return seatPart ~= nil and car ~= nil and seatPart:IsDescendantOf(car)
end

local function getLocalHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid") or nil
end

local jumpLocked = false
local function updateJumpLock()
	local humanoid = getLocalHumanoid()
	if not humanoid then
		jumpLocked = false
		return
	end
	local shouldLock = isSeatedInThisVehicle()
	if jumpLocked == shouldLock then
		return
	end
	jumpLocked = shouldLock
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not shouldLock)
	if shouldLock then
		humanoid.Jump = false
	end
end

local cachedSeatPrompts = nil
local function refreshSeatEnterPrompts()
	local car = getCarModel()
	if not car then
		return
	end
	local state = getStateFolder()
	if not cachedSeatPrompts then
		cachedSeatPrompts = {}
		for _, inst in ipairs(car:GetDescendants()) do
			if inst:IsA("ProximityPrompt") and inst.Name == "PS1_SeatEnterPrompt" then
				table.insert(cachedSeatPrompts, inst)
			end
		end
	end
	local showAnySeatPrompt = not isSeatedInThisVehicle()
	for _, prompt in ipairs(cachedSeatPrompts) do
		if prompt and prompt.Parent then
			local seatObj = prompt.Parent
			local roleName = getEntryRoleForSeatName(seatObj.Name)
			local doorOpen = true
			if roleName and state then
				local doorValue = state:FindFirstChild(roleName)
				if doorValue and doorValue:IsA("BoolValue") then
					doorOpen = doorValue.Value
				end
			end
			prompt.Enabled = showAnySeatPrompt and doorOpen
		end
	end
end

local cachedAChassisValues = nil
local cachedSpeedScale = nil
local cachedTune = nil

local function resolveAChassisValues()
	if cachedAChassisValues and cachedAChassisValues.Parent then
		return cachedAChassisValues
	end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return nil
	end

	for _, ifaceName in ipairs({"A-Chassis Interface", " Interface"}) do
		local iface = playerGui:FindFirstChild(ifaceName)
		local values = iface and iface:FindFirstChild("Values")
		if values and values:IsA("Folder") then
			cachedAChassisValues = values
			return values
		end
	end
	return nil
end

local function resolveAChassisIgnitionValues()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return nil, nil
	end
	for _, ifaceName in ipairs({"A-Chassis Interface", " Interface"}) do
		local iface = playerGui:FindFirstChild(ifaceName)
		if iface then
			local isOn = iface:FindFirstChild("IsOn")
			local starting = isOn and isOn:FindFirstChild("Starting")
			if isOn and isOn:IsA("BoolValue") and starting and starting:IsA("BoolValue") then
				return isOn, starting
			end
		end
	end
	return nil, nil
end

local function resolveAChassisTune()
	if cachedTune ~= nil then
		return cachedTune
	end
	local car = getCarModel()
	if not car then
		return nil
	end
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if tuneModule and tuneModule:IsA("ModuleScript") then
		local ok, tune = pcall(require, tuneModule)
		if ok and type(tune) == "table" then
			cachedTune = tune
			return tune
		end
	end
	cachedTune = false
	return nil
end

local function resolveSpeedScale(unit)
	if cachedSpeedScale then
		return cachedSpeedScale[unit]
	end
	local mphScale = (gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.StudsPerSecondToMph)) or 0.681818
	local kphScale = mphScale * 1.60934

	local car = getCarModel()
	if car then
		local tuneModule = car:FindFirstChild("A-Chassis Tune")
		local readme = tuneModule and tuneModule:FindFirstChild("README")
		local unitsModule = readme and readme:FindFirstChild("Units")
		if unitsModule and unitsModule:IsA("ModuleScript") then
			local ok, units = pcall(require, unitsModule)
			if ok and type(units) == "table" and type(units.Length_mm) == "number" then
				local lengthScale = units.Length_mm / 1000
				mphScale = lengthScale * 2.23693629
				kphScale = lengthScale * 3.6
			end
		end
	end

	cachedSpeedScale = {
		MPH = mphScale,
		KPH = kphScale,
	}
	return cachedSpeedScale[unit]
end

local function formatGearDisplay(rawGear, transmissionMode)
	if type(rawGear) ~= "number" then
		return "N"
	end
	local g = math.floor(rawGear)
	if g == -2 then
		return "P"
	elseif g == -1 then
		return "R"
	elseif g == 0 then
		return "N"
	end

	local tune = resolveAChassisTune()
	if tune and tune.ClutchType == "CVT" then
		return "D"
	end

	local mode = tostring(transmissionMode or "")
	if mode == "Manual" then
		return "M" .. tostring(g)
	elseif mode == "Semi" then
		return "S" .. tostring(g)
	end
	return "D" .. tostring(g)
end

local function resolveDialSpec()
	local speedMaxMph = 180
	local rpmMax = (gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.MaxRPM)) or 7000
	local tune = resolveAChassisTune()
	if tune then
		local redline = tonumber(tune.Redline) or rpmMax
		if tune.Electric and not tune.Engine and tonumber(tune.E_Redline) then
			redline = tonumber(tune.E_Redline)
		end
		rpmMax = math.max(1000, math.ceil(redline / 500) * 500)
		if tonumber(tune.SpeedLimit) and tune.SpeedLimit > 0 then
			-- A-Chassis SpeedLimit is typically km/h.
			speedMaxMph = math.max(60, math.ceil((tune.SpeedLimit * 0.621371) / 10) * 10)
		end
	end
	return speedMaxMph, rpmMax
end

local function clearDialMarks(container, templateName)
	if not container then
		return
	end
	for _, child in ipairs(container:GetChildren()) do
		if child.Name == templateName then
			child:Destroy()
		end
	end
end

local function initLegacyHudDialGraphics(hud)
	if not hud or not hud.AdvancedRoot then
		return
	end
	if hud.AdvancedRoot:GetAttribute("PS1_DialsInitialized") == true then
		return
	end
	hud.AdvancedRoot:SetAttribute("PS1_DialsInitialized", true)

	local tune = resolveAChassisTune()
	local redline = (tune and tonumber(tune.Redline)) or (hud.RpmMax or 7000)
	if tune and tune.Electric and not tune.Engine and tonumber(tune.E_Redline) then
		redline = tonumber(tune.E_Redline)
	end

	-- Tach dial ticks/numbers (from legacy script behavior).
	if hud.TachBackground and hud.LnTemplate then
		clearDialMarks(hud.TachBackground, hud.LnTemplate.Name)
		local revScale = math.ceil(redline / 12000) * 250
		local revEnd = (math.ceil(redline / 1000) * 1000) / revScale
		for i = 0, revEnd do
			local newln = hud.LnTemplate:Clone()
			newln.Parent = hud.TachBackground
			newln.Rotation = -135 + 225 * (i / revEnd)
			local num = newln:FindFirstChild("Num")
			if num and num:IsA("TextLabel") then
				num.Text = tostring((i * revScale) / 1000)
				num.Rotation = -newln.Rotation
				if i % 4 ~= 0 then
					num:Destroy()
				end
			end
			local frame = newln:FindFirstChild("Frame")
			if frame and frame:IsA("Frame") then
				if (i + 1) % 2 == 0 then
					frame.Size = UDim2.new(0.005, 0, 0.02, 0)
				elseif (i + 2) % 4 == 0 then
					frame.Size = UDim2.new(0.01, 0, 0.05, 0)
				end
			end
			newln.Visible = true
		end
	end

	-- Speed dial ticks/numbers (legacy mph-only baseline).
	if hud.SpeedoBackground and hud.LnTemplate then
		clearDialMarks(hud.SpeedoBackground, hud.LnTemplate.Name)
		local maxSpeed = math.max(60, math.floor((hud.SpeedMaxMph or 180) / 10) * 10)
		local spInc = 10
		for i = 0, maxSpeed, spInc / 2 do
			local ln = hud.LnTemplate:Clone()
			ln.Parent = hud.SpeedoBackground
			ln.Rotation = -135 + 225 * (i / maxSpeed)
			local num = ln:FindFirstChild("Num")
			if num and num:IsA("TextLabel") then
				num.Text = tostring(i)
				num.Size = UDim2.new(0.2, 0, 0.07, 0)
				num.Position = UDim2.new(0.5, 0, 0.06, 0)
				num.Rotation = -ln.Rotation
				if i % spInc ~= 0 then
					num:Destroy()
				end
			end
			local frame = ln:FindFirstChild("Frame")
			if frame and frame:IsA("Frame") and i % spInc ~= 0 then
				frame.Size = UDim2.new(0.01, 0, 0.05, 0)
			end
			ln.Visible = true
		end
	end

	-- Boost dial ticks/numbers.
	if hud.BoostBackground and hud.BlnTemplate then
		clearDialMarks(hud.BoostBackground, hud.BlnTemplate.Name)
		for i = 0, 12 do
			local newbln = hud.BlnTemplate:Clone()
			newbln.Parent = hud.BoostBackground
			newbln.Rotation = -180 + 270 * (i / 12)
			local frame = newbln:FindFirstChild("Frame")
			if frame and frame:IsA("Frame") and i % 4 ~= 0 then
				frame.Size = UDim2.new(0.03, 0, 0.05, 0)
			end
			local num = newbln:FindFirstChild("Num")
			if num and num:IsA("TextLabel") then
				num.Text = "0"
				num.Rotation = -newbln.Rotation
				if i ~= 4 then
					num:Destroy()
				end
			end
			newbln.Visible = true
		end
	end
end

local function buildGaugeUi()
	local function makeCard(parent, name, pos, size, color)
		local card = Instance.new("Frame")
		card.Name = name
		card.Position = pos
		card.Size = size
		card.BackgroundColor3 = color
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		card.Parent = parent
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 14)
		corner.Parent = card
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(160, 180, 220)
		stroke.Transparency = 0.76
		stroke.Thickness = 1
		stroke.Parent = card
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 33, 45)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 20, 30)),
		})
		g.Rotation = -90
		g.Parent = card
		return card
	end
	local function makeLabel(parent, text, pos, size, font, textSize, color, align)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.Position = pos
		lbl.Size = size
		lbl.Font = font
		lbl.TextSize = textSize
		lbl.TextColor3 = color
		lbl.TextXAlignment = align or Enum.TextXAlignment.Left
		lbl.Parent = parent
		return lbl
	end
	local function makeBar(parent, name, pos, size, fillColor)
		local base = Instance.new("Frame")
		base.Name = name
		base.Position = pos
		base.Size = size
		base.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
		base.BackgroundTransparency = 0.15
		base.BorderSizePixel = 0
		base.Parent = parent
		local baseCorner = Instance.new("UICorner")
		baseCorner.CornerRadius = UDim.new(0, 6)
		baseCorner.Parent = base
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale(0, 1)
		fill.BackgroundColor3 = fillColor
		fill.BorderSizePixel = 0
		fill.Parent = base
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0, 6)
		fillCorner.Parent = fill
		return fill
	end
	local function makeHiddenNeedle(parent)
		local n = Instance.new("Frame")
		n.Name = "NeedleAnchor"
		n.AnchorPoint = Vector2.new(0.5, 0.5)
		n.Position = UDim2.fromScale(0.5, 0.5)
		n.Size = UDim2.fromOffset(1, 1)
		n.BackgroundTransparency = 1
		n.Visible = false
		n.Parent = parent
		return n
	end
	local function makeWindowSwitch(parent, name, pos, label)
		local holder = Instance.new("Frame")
		holder.Name = name
		holder.Position = pos
		holder.Size = UDim2.fromOffset(82, 76)
		holder.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
		holder.BorderSizePixel = 0
		holder.Parent = parent
		local holderCorner = Instance.new("UICorner")
		holderCorner.CornerRadius = UDim.new(0, 22)
		holderCorner.Parent = holder
		local holderStroke = Instance.new("UIStroke")
		holderStroke.Color = Color3.fromRGB(85, 92, 106)
		holderStroke.Transparency = 0.35
		holderStroke.Thickness = 1
		holderStroke.Parent = holder
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(44, 48, 58)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 16, 22)),
		})
		g.Rotation = 90
		g.Parent = holder

		local labelText = Instance.new("TextLabel")
		labelText.BackgroundTransparency = 1
		labelText.Size = UDim2.fromOffset(40, 14)
		labelText.Position = UDim2.fromOffset(6, 4)
		labelText.Font = Enum.Font.GothamBold
		labelText.TextSize = 10
		labelText.TextColor3 = Color3.fromRGB(184, 194, 214)
		labelText.TextXAlignment = Enum.TextXAlignment.Left
		labelText.Text = label
		labelText.Parent = holder

		local status = Instance.new("Frame")
		status.Name = "Status"
		status.Size = UDim2.fromOffset(8, 8)
		status.Position = UDim2.fromOffset(66, 6)
		status.BackgroundColor3 = Color3.fromRGB(78, 86, 100)
		status.BorderSizePixel = 0
		status.Parent = holder
		local statusCorner = Instance.new("UICorner")
		statusCorner.CornerRadius = UDim.new(1, 0)
		statusCorner.Parent = status

		local up = Instance.new("TextButton")
		up.Name = "Up"
		up.Position = UDim2.fromOffset(8, 20)
		up.Size = UDim2.fromOffset(66, 23)
		up.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
		up.BorderSizePixel = 0
		up.AutoButtonColor = false
		up.Text = "▲"
		up.Font = Enum.Font.GothamBlack
		up.TextSize = 14
		up.TextColor3 = Color3.fromRGB(236, 240, 248)
		up.Parent = holder
		local upCorner = Instance.new("UICorner")
		upCorner.CornerRadius = UDim.new(0, 10)
		upCorner.Parent = up

		local down = Instance.new("TextButton")
		down.Name = "Down"
		down.Position = UDim2.fromOffset(8, 47)
		down.Size = UDim2.fromOffset(66, 23)
		down.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
		down.BorderSizePixel = 0
		down.AutoButtonColor = false
		down.Text = "▼"
		down.Font = Enum.Font.GothamBlack
		down.TextSize = 14
		down.TextColor3 = Color3.fromRGB(236, 240, 248)
		down.Parent = holder
		local downCorner = Instance.new("UICorner")
		downCorner.CornerRadius = UDim.new(0, 10)
		downCorner.Parent = down

		return {
			Root = holder,
			Status = status,
			Up = up,
			Down = down,
		}
	end
	local root = Instance.new("Frame")
	root.Name = "Gauges"
	root.AnchorPoint = Vector2.new(0, 0)
	root.Position = UDim2.new(0, 0, 0, 0)
	root.Size = UDim2.new(1, 0, 1, 0)
	root.BackgroundTransparency = 1
	root.Parent = gui

	local cluster = Instance.new("Frame")
	cluster.Name = "Cluster"
	cluster.AnchorPoint = Vector2.new(0.5, 1)
	cluster.Position = UDim2.new(0.5, 0, 1, -14)
	cluster.Size = UDim2.fromOffset(1000, 250)
	cluster.BackgroundTransparency = 1
	cluster.Parent = root

	local uiScale = Instance.new("UIScale")
	uiScale.Name = "AutoScale"
	uiScale.Scale = 1
	uiScale.Parent = cluster

	local speedMaxMph, rpmMax = resolveDialSpec()
	local panel = makeCard(cluster, "Panel", UDim2.fromOffset(20, 20), UDim2.fromOffset(960, 210), Color3.fromRGB(20, 24, 35))
	local windowPanel = makeCard(cluster, "WindowPanel", UDim2.fromOffset(-198, 20), UDim2.fromOffset(190, 210), Color3.fromRGB(22, 25, 33))
	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(1, 0, 0, 2)
	accent.BackgroundColor3 = Color3.fromRGB(74, 196, 255)
	accent.BorderSizePixel = 0
	accent.Parent = panel
	local panelAccent = Instance.new("Frame")
	panelAccent.Size = UDim2.new(1, 0, 0, 2)
	panelAccent.BackgroundColor3 = Color3.fromRGB(124, 206, 255)
	panelAccent.BorderSizePixel = 0
	panelAccent.Parent = windowPanel

	local speedCard = makeCard(panel, "SpeedCard", UDim2.fromOffset(14, 14), UDim2.fromOffset(332, 130), Color3.fromRGB(18, 22, 30))
	local centerCard = makeCard(panel, "CenterCard", UDim2.fromOffset(356, 14), UDim2.fromOffset(250, 130), Color3.fromRGB(18, 22, 30))
	local rpmCard = makeCard(panel, "RpmCard", UDim2.fromOffset(612, 14), UDim2.fromOffset(334, 130), Color3.fromRGB(18, 22, 30))
	local bottomCard = makeCard(panel, "BottomCard", UDim2.fromOffset(14, 150), UDim2.fromOffset(932, 46), Color3.fromRGB(16, 20, 28))

	makeLabel(speedCard, "SPEED", UDim2.fromOffset(16, 10), UDim2.fromOffset(120, 18), Enum.Font.GothamBold, 13, Color3.fromRGB(145, 176, 220))
	local speedReadout = makeLabel(speedCard, "0", UDim2.fromOffset(16, 24), UDim2.fromOffset(220, 78), Enum.Font.GothamBlack, 68, Color3.fromRGB(236, 245, 255))
	speedReadout.Name = "SpeedReadout"
	local speedUnit = makeLabel(speedCard, "mph", UDim2.fromOffset(244, 72), UDim2.fromOffset(70, 24), Enum.Font.GothamMedium, 19, Color3.fromRGB(166, 189, 220))

	makeLabel(centerCard, "GEAR", UDim2.fromOffset(18, 10), UDim2.fromOffset(100, 18), Enum.Font.GothamBold, 13, Color3.fromRGB(145, 176, 220))
	local gearReadout = makeLabel(centerCard, "N", UDim2.fromOffset(18, 24), UDim2.fromOffset(145, 76), Enum.Font.GothamBlack, 66, Color3.fromRGB(230, 240, 255))
	gearReadout.Name = "GearReadout"
	local gearSub = makeLabel(centerCard, "A/T", UDim2.fromOffset(160, 72), UDim2.fromOffset(66, 22), Enum.Font.GothamMedium, 18, Color3.fromRGB(166, 189, 220))
	local powerText = makeLabel(centerCard, "OFF", UDim2.fromOffset(160, 14), UDim2.fromOffset(70, 18), Enum.Font.GothamBold, 12, Color3.fromRGB(235, 126, 96), Enum.TextXAlignment.Right)

	makeLabel(rpmCard, "ENGINE", UDim2.fromOffset(16, 10), UDim2.fromOffset(120, 18), Enum.Font.GothamBold, 13, Color3.fromRGB(145, 176, 220))
	local rpmReadout = makeLabel(rpmCard, "0", UDim2.fromOffset(16, 24), UDim2.fromOffset(226, 54), Enum.Font.GothamBlack, 54, Color3.fromRGB(239, 247, 255))
	local rpmUnit = makeLabel(rpmCard, "RPM", UDim2.fromOffset(242, 64), UDim2.fromOffset(70, 22), Enum.Font.GothamMedium, 18, Color3.fromRGB(166, 189, 220))
	local redlineTag = makeLabel(rpmCard, "REDLINE", UDim2.fromOffset(235, 11), UDim2.fromOffset(88, 16), Enum.Font.GothamBold, 11, Color3.fromRGB(245, 109, 109), Enum.TextXAlignment.Right)

	local speedBarFill = makeBar(bottomCard, "SpeedBar", UDim2.fromOffset(14, 8), UDim2.fromOffset(290, 12), Color3.fromRGB(80, 215, 255))
	local rpmBarFill = makeBar(bottomCard, "RpmBar", UDim2.fromOffset(312, 8), UDim2.fromOffset(290, 12), Color3.fromRGB(252, 120, 110))
	local boostBarFill = makeBar(bottomCard, "BoostBar", UDim2.fromOffset(610, 8), UDim2.fromOffset(310, 12), Color3.fromRGB(255, 186, 86))
	makeLabel(bottomCard, "SPD", UDim2.fromOffset(14, 24), UDim2.fromOffset(40, 15), Enum.Font.GothamBold, 11, Color3.fromRGB(145, 176, 220))
	makeLabel(bottomCard, "RPM", UDim2.fromOffset(312, 24), UDim2.fromOffset(40, 15), Enum.Font.GothamBold, 11, Color3.fromRGB(145, 176, 220))
	makeLabel(bottomCard, "BOOST", UDim2.fromOffset(610, 24), UDim2.fromOffset(60, 15), Enum.Font.GothamBold, 11, Color3.fromRGB(145, 176, 220))
	local psiText = makeLabel(bottomCard, "0.0 psi", UDim2.fromOffset(847, 23), UDim2.fromOffset(72, 16), Enum.Font.GothamMedium, 12, Color3.fromRGB(184, 205, 230), Enum.TextXAlignment.Right)
	psiText.Name = "PSIText"

	local tireWearText = makeLabel(bottomCard, "TIRE 100%", UDim2.fromOffset(14, 2), UDim2.fromOffset(120, 15), Enum.Font.GothamMedium, 11, Color3.fromRGB(184, 205, 230))
	local engineWearText = makeLabel(bottomCard, "ENG 100%", UDim2.fromOffset(134, 2), UDim2.fromOffset(120, 15), Enum.Font.GothamMedium, 11, Color3.fromRGB(184, 205, 230))
	local speedNeedle = makeHiddenNeedle(speedCard)
	local rpmNeedle = makeHiddenNeedle(rpmCard)
	local boostNeedle = makeHiddenNeedle(bottomCard)

	makeLabel(windowPanel, "WINDOWS", UDim2.fromOffset(12, 8), UDim2.fromOffset(120, 16), Enum.Font.GothamBlack, 12, Color3.fromRGB(196, 210, 233))
	local swFL = makeWindowSwitch(windowPanel, "SwitchFL", UDim2.fromOffset(10, 28), "FL")
	local swFR = makeWindowSwitch(windowPanel, "SwitchFR", UDim2.fromOffset(98, 28), "FR")
	local swRL = makeWindowSwitch(windowPanel, "SwitchRL", UDim2.fromOffset(10, 111), "RL")
	local swRR = makeWindowSwitch(windowPanel, "SwitchRR", UDim2.fromOffset(98, 111), "RR")
	local controlsCard = makeCard(windowPanel, "ControlsCard", UDim2.fromOffset(10, 194), UDim2.fromOffset(170, 72), Color3.fromRGB(16, 19, 25))

	local winLockBtn = Instance.new("TextButton")
	winLockBtn.Name = "WindowLock"
	winLockBtn.Position = UDim2.fromOffset(8, 8)
	winLockBtn.Size = UDim2.fromOffset(74, 22)
	winLockBtn.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
	winLockBtn.BorderSizePixel = 0
	winLockBtn.Text = "WIN UNLOCK"
	winLockBtn.Font = Enum.Font.GothamBold
	winLockBtn.TextSize = 10
	winLockBtn.TextColor3 = Color3.fromRGB(213, 225, 244)
	winLockBtn.Parent = controlsCard
	local winLockCorner = Instance.new("UICorner")
	winLockCorner.CornerRadius = UDim.new(0, 8)
	winLockCorner.Parent = winLockBtn

	local doorLockBtn = Instance.new("TextButton")
	doorLockBtn.Name = "DoorLock"
	doorLockBtn.Position = UDim2.fromOffset(88, 8)
	doorLockBtn.Size = UDim2.fromOffset(74, 22)
	doorLockBtn.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
	doorLockBtn.BorderSizePixel = 0
	doorLockBtn.Text = "DOOR UNLOCK"
	doorLockBtn.Font = Enum.Font.GothamBold
	doorLockBtn.TextSize = 10
	doorLockBtn.TextColor3 = Color3.fromRGB(213, 225, 244)
	doorLockBtn.Parent = controlsCard
	local doorLockCorner = Instance.new("UICorner")
	doorLockCorner.CornerRadius = UDim.new(0, 8)
	doorLockCorner.Parent = doorLockBtn

	local mirrorCard = Instance.new("Frame")
	mirrorCard.Name = "MirrorCard"
	mirrorCard.Position = UDim2.fromOffset(8, 34)
	mirrorCard.Size = UDim2.fromOffset(154, 30)
	mirrorCard.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
	mirrorCard.BorderSizePixel = 0
	mirrorCard.Parent = controlsCard
	local mirrorCorner = Instance.new("UICorner")
	mirrorCorner.CornerRadius = UDim.new(0, 8)
	mirrorCorner.Parent = mirrorCard

	local mirrorLabel = Instance.new("TextLabel")
	mirrorLabel.BackgroundTransparency = 1
	mirrorLabel.Position = UDim2.fromOffset(4, 3)
	mirrorLabel.Size = UDim2.fromOffset(44, 10)
	mirrorLabel.Text = "MIRROR"
	mirrorLabel.Font = Enum.Font.GothamBold
	mirrorLabel.TextSize = 9
	mirrorLabel.TextColor3 = Color3.fromRGB(182, 196, 220)
	mirrorLabel.TextXAlignment = Enum.TextXAlignment.Left
	mirrorLabel.Parent = mirrorCard

	local mirrorL = Instance.new("TextButton")
	mirrorL.Name = "MirrorL"
	mirrorL.Position = UDim2.fromOffset(47, 2)
	mirrorL.Size = UDim2.fromOffset(18, 11)
	mirrorL.BackgroundColor3 = Color3.fromRGB(42, 46, 58)
	mirrorL.BorderSizePixel = 0
	mirrorL.Text = "L"
	mirrorL.Font = Enum.Font.GothamBold
	mirrorL.TextSize = 10
	mirrorL.TextColor3 = Color3.fromRGB(230, 238, 252)
	mirrorL.Parent = mirrorCard
	local mirrorLCorner = Instance.new("UICorner")
	mirrorLCorner.CornerRadius = UDim.new(0, 5)
	mirrorLCorner.Parent = mirrorL

	local mirrorR = Instance.new("TextButton")
	mirrorR.Name = "MirrorR"
	mirrorR.Position = UDim2.fromOffset(68, 2)
	mirrorR.Size = UDim2.fromOffset(18, 11)
	mirrorR.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
	mirrorR.BorderSizePixel = 0
	mirrorR.Text = "R"
	mirrorR.Font = Enum.Font.GothamBold
	mirrorR.TextSize = 10
	mirrorR.TextColor3 = Color3.fromRGB(164, 176, 198)
	mirrorR.Parent = mirrorCard
	local mirrorRCorner = Instance.new("UICorner")
	mirrorRCorner.CornerRadius = UDim.new(0, 5)
	mirrorRCorner.Parent = mirrorR

	local mUp = Instance.new("TextButton")
	mUp.Name = "MirrorUp"
	mUp.Position = UDim2.fromOffset(121, 2)
	mUp.Size = UDim2.fromOffset(29, 12)
	mUp.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
	mUp.BorderSizePixel = 0
	mUp.Text = "▲"
	mUp.Font = Enum.Font.GothamBlack
	mUp.TextSize = 10
	mUp.TextColor3 = Color3.fromRGB(206, 216, 232)
	mUp.Parent = mirrorCard
	local mUpCorner = Instance.new("UICorner")
	mUpCorner.CornerRadius = UDim.new(0, 5)
	mUpCorner.Parent = mUp

	local mDn = Instance.new("TextButton")
	mDn.Name = "MirrorDown"
	mDn.Position = UDim2.fromOffset(121, 16)
	mDn.Size = UDim2.fromOffset(29, 12)
	mDn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
	mDn.BorderSizePixel = 0
	mDn.Text = "▼"
	mDn.Font = Enum.Font.GothamBlack
	mDn.TextSize = 10
	mDn.TextColor3 = Color3.fromRGB(206, 216, 232)
	mDn.Parent = mirrorCard
	local mDnCorner = Instance.new("UICorner")
	mDnCorner.CornerRadius = UDim.new(0, 5)
	mDnCorner.Parent = mDn

	local mLt = Instance.new("TextButton")
	mLt.Name = "MirrorLeft"
	mLt.Position = UDim2.fromOffset(89, 16)
	mLt.Size = UDim2.fromOffset(29, 12)
	mLt.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
	mLt.BorderSizePixel = 0
	mLt.Text = "◀"
	mLt.Font = Enum.Font.GothamBlack
	mLt.TextSize = 10
	mLt.TextColor3 = Color3.fromRGB(206, 216, 232)
	mLt.Parent = mirrorCard
	local mLtCorner = Instance.new("UICorner")
	mLtCorner.CornerRadius = UDim.new(0, 5)
	mLtCorner.Parent = mLt

	local mRt = Instance.new("TextButton")
	mRt.Name = "MirrorRight"
	mRt.Position = UDim2.fromOffset(89, 2)
	mRt.Size = UDim2.fromOffset(29, 12)
	mRt.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
	mRt.BorderSizePixel = 0
	mRt.Text = "▶"
	mRt.Font = Enum.Font.GothamBlack
	mRt.TextSize = 10
	mRt.TextColor3 = Color3.fromRGB(206, 216, 232)
	mRt.Parent = mirrorCard
	local mRtCorner = Instance.new("UICorner")
	mRtCorner.CornerRadius = UDim.new(0, 5)
	mRtCorner.Parent = mRt

	return {
		Root = root,
		Cluster = cluster,
		MainPanel = panel,
		WindowPanel = windowPanel,
		ControlsCard = controlsCard,
		Scale = uiScale,
		SpeedMaxMph = speedMaxMph,
		RpmMax = rpmMax,
		SpeedNeedle = speedNeedle,
		RpmNeedle = rpmNeedle,
		BoostNeedle = boostNeedle,
		SpeedReadout = speedReadout,
		SpeedUnit = speedUnit,
		GearReadout = gearReadout,
		GearSub = gearSub,
		RpmReadout = rpmReadout,
		RpmUnit = rpmUnit,
		PowerText = powerText,
		RedlineTag = redlineTag,
		SpeedBarFill = speedBarFill,
		RpmBarFill = rpmBarFill,
		BoostBarFill = boostBarFill,
		PSIText = psiText,
		TireWearText = tireWearText,
		EngineWearText = engineWearText,
		WindowSwitches = {
			FL = swFL,
			FR = swFR,
			RL = swRL,
			RR = swRR,
		},
		WindowControls = {
			WindowLock = winLockBtn,
			DoorLock = doorLockBtn,
			MirrorL = mirrorL,
			MirrorR = mirrorR,
			MirrorUp = mUp,
			MirrorDown = mDn,
			MirrorLeft = mLt,
			MirrorRight = mRt,
		},
	}
end

local hud = buildGaugeUi()
local windowLockEnabled = false
local doorLockEnabled = false
local mirrorSide = "L"
local function isWindowAction(action)
	if type(action) ~= "string" then
		return false
	end
	if windowAllAction == action then
		return true
	end
	for _, actionName in pairs(windowActionByRole) do
		if actionName == action then
			return true
		end
	end
	return false
end
local function isDoorAction(action)
	return type(action) == "string" and entryActionRoles[action] ~= nil
end
local function isActionBlockedByLocks(action)
	if windowLockEnabled and isWindowAction(action) then
		return true
	end
	if doorLockEnabled and isDoorAction(action) then
		return true
	end
	return false
end
local function refreshWindowControlUi()
	if not (hud and hud.WindowControls) then
		return
	end
	local c = hud.WindowControls
	c.WindowLock.Text = windowLockEnabled and "WIN LOCK" or "WIN UNLOCK"
	c.WindowLock.BackgroundColor3 = windowLockEnabled and Color3.fromRGB(196, 92, 92) or Color3.fromRGB(32, 35, 44)
	c.DoorLock.Text = doorLockEnabled and "DOOR LOCK" or "DOOR UNLOCK"
	c.DoorLock.BackgroundColor3 = doorLockEnabled and Color3.fromRGB(196, 92, 92) or Color3.fromRGB(32, 35, 44)
	c.MirrorL.BackgroundColor3 = (mirrorSide == "L") and Color3.fromRGB(62, 128, 196) or Color3.fromRGB(30, 34, 44)
	c.MirrorL.TextColor3 = (mirrorSide == "L") and Color3.fromRGB(240, 248, 255) or Color3.fromRGB(164, 176, 198)
	c.MirrorR.BackgroundColor3 = (mirrorSide == "R") and Color3.fromRGB(62, 128, 196) or Color3.fromRGB(30, 34, 44)
	c.MirrorR.TextColor3 = (mirrorSide == "R") and Color3.fromRGB(240, 248, 255) or Color3.fromRGB(164, 176, 198)
end
if hud and hud.WindowControls then
	hud.WindowControls.WindowLock.MouseButton1Click:Connect(function()
		windowLockEnabled = not windowLockEnabled
		refreshWindowControlUi()
	end)
	hud.WindowControls.DoorLock.MouseButton1Click:Connect(function()
		doorLockEnabled = not doorLockEnabled
		refreshWindowControlUi()
		remote:FireServer("ToggleDoorLock")
	end)
	hud.WindowControls.MirrorL.MouseButton1Click:Connect(function()
		mirrorSide = "L"
		refreshWindowControlUi()
		remote:FireServer("SelectMirrorLeft")
	end)
	hud.WindowControls.MirrorR.MouseButton1Click:Connect(function()
		mirrorSide = "R"
		refreshWindowControlUi()
		remote:FireServer("SelectMirrorRight")
	end)
	local pulseBtn = function(btn)
		local old = btn.BackgroundColor3
		btn.BackgroundColor3 = Color3.fromRGB(82, 146, 214)
		task.delay(0.08, function()
			if btn and btn.Parent then
				btn.BackgroundColor3 = old
				refreshWindowControlUi()
			end
		end)
	end
	hud.WindowControls.MirrorUp.MouseButton1Click:Connect(function()
		pulseBtn(hud.WindowControls.MirrorUp)
		remote:FireServer("AdjustMirrorUp")
	end)
	hud.WindowControls.MirrorDown.MouseButton1Click:Connect(function()
		pulseBtn(hud.WindowControls.MirrorDown)
		remote:FireServer("AdjustMirrorDown")
	end)
	hud.WindowControls.MirrorLeft.MouseButton1Click:Connect(function()
		pulseBtn(hud.WindowControls.MirrorLeft)
		remote:FireServer("AdjustMirrorLeft")
	end)
	hud.WindowControls.MirrorRight.MouseButton1Click:Connect(function()
		pulseBtn(hud.WindowControls.MirrorRight)
		remote:FireServer("AdjustMirrorRight")
	end)
	refreshWindowControlUi()
end
if hud and hud.WindowSwitches then
	local byRole = {}
	for roleName, actionName in pairs(windowActionByRole) do
		local suffix = string.match(roleName, "^Window(%u%u)$")
		if suffix then
			byRole[suffix] = actionName
		end
	end
	for key, sw in pairs(hud.WindowSwitches) do
		local action = byRole[key]
		if sw and action then
			sw.Up.MouseButton1Click:Connect(function()
				if not canUseActionForSeat(action) then
					return
				end
				if isActionBlockedByLocks(action) then
					return
				end
				remote:FireServer(action, "Up")
			end)
			sw.Down.MouseButton1Click:Connect(function()
				if not canUseActionForSeat(action) then
					return
				end
				if isActionBlockedByLocks(action) then
					return
				end
				remote:FireServer(action, "Down")
			end)
		end
	end
end
if hud and hud.WindowPanel and hud.MainPanel and hud.WindowControls and hud.WindowSwitches then
	local controlsCard = hud.ControlsCard

	local function setAllSwitchLayout()
		hud.WindowSwitches.FL.Root.Position = UDim2.fromOffset(10, 28)
		hud.WindowSwitches.FR.Root.Position = UDim2.fromOffset(98, 28)
		hud.WindowSwitches.RL.Root.Position = UDim2.fromOffset(10, 111)
		hud.WindowSwitches.RR.Root.Position = UDim2.fromOffset(98, 111)
	end

	local function setControlVisibility(windowLockVisible, doorLockVisible, mirrorVisible)
		local c = hud.WindowControls
		c.WindowLock.Visible = windowLockVisible
		c.DoorLock.Visible = doorLockVisible
		c.MirrorL.Visible = mirrorVisible
		c.MirrorR.Visible = mirrorVisible
		c.MirrorUp.Visible = mirrorVisible
		c.MirrorDown.Visible = mirrorVisible
		c.MirrorLeft.Visible = mirrorVisible
		c.MirrorRight.Visible = mirrorVisible
		local mirrorCard = c.MirrorL.Parent
		if mirrorCard and mirrorCard:IsA("Frame") then
			mirrorCard.Visible = mirrorVisible
		end
	end

	local function placePanelForSide(isRightSide, bottomOffset)
		if isRightSide then
			hud.WindowPanel.AnchorPoint = Vector2.new(1, 1)
			-- Cluster is centered; 1.5 lands on screen-right edge with margin.
			hud.WindowPanel.Position = UDim2.new(1.5, -12, 1, -bottomOffset)
		else
			hud.WindowPanel.AnchorPoint = Vector2.new(0, 1)
			-- Cluster is centered; -0.5 lands on screen-left edge with margin.
			hud.WindowPanel.Position = UDim2.new(-0.5, 12, 1, -bottomOffset)
		end
	end

	if isPassengerSeat then
		hud.MainPanel.Visible = false
		local isRightSide = passengerSeatSuffix == "FR" or passengerSeatSuffix == "RR"
		local isRearSeat = passengerSeatSuffix == "RL" or passengerSeatSuffix == "RR"

		-- All passenger door panels: far bottom corner on their respective side.
		placePanelForSide(isRightSide, 18)
		hud.WindowPanel.Size = isRearSeat and UDim2.fromOffset(112, 124) or UDim2.fromOffset(190, 210)

		for role, sw in pairs(hud.WindowSwitches) do
			sw.Root.Visible = (role == passengerSeatSuffix)
		end

		if passengerSeatSuffix and hud.WindowSwitches[passengerSeatSuffix] then
			if isRearSeat then
				hud.WindowSwitches[passengerSeatSuffix].Root.Position = UDim2.fromOffset(15, 28)
			else
				hud.WindowSwitches[passengerSeatSuffix].Root.Position = UDim2.fromOffset(54, 36)
			end
		end

		if controlsCard then
			if passengerSeatSuffix == "FR" then
				-- Front-right passenger gets door lock control.
				controlsCard.Visible = true
				controlsCard.Position = UDim2.fromOffset(10, 132)
				controlsCard.Size = UDim2.fromOffset(170, 34)
				setControlVisibility(false, true, false)
				hud.WindowControls.DoorLock.Position = UDim2.fromOffset(48, 6)
			else
				controlsCard.Visible = false
				setControlVisibility(false, false, false)
			end
		else
			setControlVisibility(false, false, false)
		end
	else
		-- Driver panel: far bottom-left, but raised a bit from the bottom edge.
		hud.MainPanel.Visible = true
		placePanelForSide(false, 62)
		hud.WindowPanel.Size = UDim2.fromOffset(190, 270)
		setAllSwitchLayout()
		setControlVisibility(true, true, true)
		if controlsCard then
			controlsCard.Visible = true
			controlsCard.Position = UDim2.fromOffset(10, 194)
			controlsCard.Size = UDim2.fromOffset(170, 72)
		end
		hud.WindowControls.DoorLock.Position = UDim2.fromOffset(88, 8)
	end
end
if hud then
	local tune = resolveAChassisTune()
	local redline = (tune and tonumber(tune.Redline)) or (hud.RpmMax or ((gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.MaxRPM)) or 7000))
	local shiftRpm = (tune and tonumber(tune.ShiftRPM)) or redline
	if tune and tune.Electric and not tune.Engine and tonumber(tune.E_Redline) then
		redline = tonumber(tune.E_Redline)
		shiftRpm = redline
	end
	if shiftRpm <= 0 then
		shiftRpm = redline
	end
	local revScale = math.ceil(redline / 12000) * 250
	local revEnd = (math.ceil(redline / 1000) * 1000) / revScale
	local redlineRotation = ((1 - shiftRpm / (revEnd * revScale)) * 225)
	if hud.RedlineHighImage then
		hud.RedlineHighImage.Rotation = math.clamp(180 - redlineRotation, 0, 180)
		hud.RedlineHighImage.Visible = redlineRotation > 0
	end
	if hud.RedlineLowImage then
		hud.RedlineLowImage.Rotation = math.clamp(180 - redlineRotation, -45, 0)
		hud.RedlineLowImage.Visible = redlineRotation > 180
	end
	if hud.RedlineAlt then
		hud.RedlineAlt.Rotation = 180 - redlineRotation
		hud.RedlineAlt.Visible = not (hud.RedlineHighImage and hud.RedlineHighImage.IsLoaded)
	end
end
local startupAnimation = true
local starting = false
local startingPressed = false
local startAnimAlpha = 0
local startAnimStart = tick()
local startAnimTime = 0
local startAnimLength = 0.5
local startOldAlpha = 0

task.spawn(function()
	while gui.Parent do
		local _, aStartingValue = resolveAChassisIgnitionValues()
		if aStartingValue and aStartingValue:IsA("BoolValue") then
			aStartingValue.Changed:Connect(function()
				if aStartingValue.Value then
					starting = true
					startingPressed = true
					startAnimStart = tick()
				else
					startingPressed = false
					startAnimStart = tick()
					startOldAlpha = startAnimAlpha
				end
			end)
			return
		end
		task.wait(0.25)
	end
end)
local function updateHudScale()
	if not hud or not hud.Scale then
		return
	end
	local camera = workspace.CurrentCamera
	local viewport = (camera and camera.ViewportSize) or Vector2.new(1920, 1080)
	local widthScale = viewport.X / 1920
	local heightScale = viewport.Y / 1080
	hud.Scale.Scale = math.clamp(math.min(widthScale, heightScale), 0.80, 1.05)
end
updateHudScale()
local cam = workspace.CurrentCamera
if cam then
	cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateHudScale)
end

local function mapToAngle(value, maxValue, minAngle, maxAngle)
	local n = math.clamp((maxValue > 0) and (value / maxValue) or 0, 0, 1)
	return minAngle + (maxAngle - minAngle) * n
end

local function soundIdToAsset(soundId)
	if type(soundId) ~= "string" or soundId == "" then
		return nil
	end
	if string.find(soundId, "rbxassetid://", 1, true) then
		return soundId
	end
	if tonumber(soundId) then
		return "rbxassetid://" .. soundId
	end
	return nil
end

local function makeSound(name, spec)
	local soundId = spec and soundIdToAsset(spec.SoundId)
	if not soundId then
		return nil
	end

	local found = {}
	for _, child in ipairs(seat:GetChildren()) do
		if child:IsA("Sound") and child.Name == name then
			table.insert(found, child)
		end
	end
	local s = found[1]
	for i = 2, #found do
		found[i]:Stop()
		found[i]:Destroy()
	end
	if not s then
		s = Instance.new("Sound")
		s.Name = name
		s.Parent = seat
	else
		s:Stop()
	end
	s.SoundId = soundId
	s.Volume = tonumber(spec.Volume) or 0.5
	s.Looped = spec.Looped == true
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMaxDistance = 90
	return s
end

local soundCfg = mergePluginSounds(config.Sounds or {}, bridge:FindFirstChild("PluginSounds"))
local pluginClientAudioRules = loadPluginClientAudioRules(bridge:FindFirstChild("PluginClientAudio"))
local sounds = {
	EngineStart = makeSound("PS1_EngineStart", soundCfg.EngineStart),
	EngineIdle = makeSound("PS1_EngineIdle", soundCfg.EngineIdle),
	EngineRev = makeSound("PS1_EngineRev", soundCfg.EngineRev),
	ExhaustRumble = makeSound("PS1_ExhaustRumble", soundCfg.ExhaustRumble),
	Transmission = makeSound("PS1_Transmission", soundCfg.Transmission),
	Reverse = makeSound("PS1_Reverse", soundCfg.Reverse),
	Turbo = makeSound("PS1_Turbo", soundCfg.Turbo),
	Shift = makeSound("PS1_Shift", soundCfg.Shift),
	Indicator = makeSound("PS1_Indicator", soundCfg.Indicator),
	DoorChime = makeSound("PS1_DoorChime", soundCfg.DoorChime),
	DoorLock = makeSound("PS1_DoorLock", soundCfg.DoorLock),
	DoorUnlock = makeSound("PS1_DoorUnlock", soundCfg.DoorUnlock),
	DoorClose = makeSound("PS1_DoorClose", soundCfg.DoorClose),
	TrunkPop = makeSound("PS1_TrunkPop", soundCfg.TrunkPop),
	TrunkClose = makeSound("PS1_TrunkClose", soundCfg.TrunkClose),
	HoodClose = makeSound("PS1_HoodClose", soundCfg.HoodClose),
	WindowWind = makeSound("PS1_WindowWind", soundCfg.WindowWind),
	EmergencySirenPolice = makeSound("PS1_EmergencySirenPolice", soundCfg.EmergencySirenPolice),
	EmergencySirenAmbulance = makeSound("PS1_EmergencySirenAmbulance", soundCfg.EmergencySirenAmbulance),
	EmergencySirenFiretruck = makeSound("PS1_EmergencySirenFiretruck", soundCfg.EmergencySirenFiretruck),
	Horn = makeSound("PS1_Horn", soundCfg.Horn),
}

for soundName, spec in pairs(soundCfg) do
	if sounds[soundName] == nil and type(spec) == "table" then
		sounds[soundName] = makeSound("PS1_" .. soundName, spec)
	end
end

local function playOneShot(sound)
	if sound then
		sound:Stop()
		sound.TimePosition = 0
		sound:Play()
	end
end

local function setLoopPlaying(sound, on)
	if not sound then
		return
	end
	if on then
		if not sound.IsPlaying then
			sound:Play()
		end
	else
		sound:Stop()
	end
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function stopAllSounds()
	for _, s in pairs(sounds) do
		if s then
			s:Stop()
		end
	end
end

local function ensureSoundFX(sound)
	if not sound then
		return nil, nil
	end
	local eq = sound:FindFirstChild("PS1_EQ")
	if not eq or not eq:IsA("EqualizerSoundEffect") then
		if eq then
			eq:Destroy()
		end
		eq = Instance.new("EqualizerSoundEffect")
		eq.Name = "PS1_EQ"
		eq.Parent = sound
	end
	local dist = sound:FindFirstChild("PS1_Distortion")
	if not dist or not dist:IsA("DistortionSoundEffect") then
		if dist then
			dist:Destroy()
		end
		dist = Instance.new("DistortionSoundEffect")
		dist.Name = "PS1_Distortion"
		dist.Parent = sound
	end
	return eq, dist
end

local timbreTargets = {
	EngineRev = {
		OffEQ = {High = -6, Mid = -3, Low = 1},
		OnEQ = {High = 5, Mid = 2, Low = -1},
		OffDist = 0.02,
		OnDist = 0.18,
	},
	ExhaustRumble = {
		OffEQ = {High = -8, Mid = -4, Low = 2},
		OnEQ = {High = 2, Mid = 1, Low = 0},
		OffDist = 0.01,
		OnDist = 0.12,
	},
}

local function applyThrottleTimbre(sound, profile, throttleNorm)
	if not sound or not profile then
		return
	end
	local eq, dist = ensureSoundFX(sound)
	if not eq or not dist then
		return
	end
	local t = math.clamp(throttleNorm, 0, 1)
	eq.HighGain = lerp(profile.OffEQ.High, profile.OnEQ.High, t)
	eq.MidGain = lerp(profile.OffEQ.Mid, profile.OnEQ.Mid, t)
	eq.LowGain = lerp(profile.OffEQ.Low, profile.OnEQ.Low, t)
	dist.Level = lerp(profile.OffDist, profile.OnDist, t)
end

local function parseGears(listText)
	local out = {}
	if type(listText) ~= "string" then
		return out
	end
	for token in string.gmatch(string.upper(string.gsub(listText, "%s+", "")), "[^,]+") do
		out[token] = true
	end
	return out
end

local gearGateCfg = (soundCfg and soundCfg.GearGates) or {}
local transmissionGears = parseGears(gearGateCfg.Transmission)
if next(transmissionGears) == nil then
	transmissionGears = {R = true}
	for i = 1, 10 do
		transmissionGears["D" .. i] = true
		transmissionGears["M" .. i] = true
		transmissionGears["S" .. i] = true
	end
end

local function isGearAllowedForTransmission(gearText)
	local g = string.upper(tostring(gearText or "N"))
	return transmissionGears[g] == true
end

local function actionRequiresPower(action)
	return pluginPowerActions[action] == true
end

local function hasVehiclePower()
	local isOnValue = resolveAChassisIgnitionValues()
	local state = getStateFolder()
	local accessoryValue = state and state:FindFirstChild("AccessoryOn")
	return ((accessoryValue and accessoryValue:IsA("BoolValue")) and accessoryValue.Value)
		or ((isOnValue and isOnValue:IsA("BoolValue")) and isOnValue.Value)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == ENTER_VEHICLE_KEY then
		if isSeatedInThisVehicle() then
			return
		end
		remote:FireServer("TryEnterVehicle")
		return
	end
end)

UserInputService.JumpRequest:Connect(function()
	if isSeatedInThisVehicle() then
		local humanoid = getLocalHumanoid()
		if humanoid then
			humanoid.Jump = false
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	local action = actionByKey[input.KeyCode]
	if action and isDoorAction(action) then
		if isActionBlockedByLocks(action) then
			return
		end
		remote:FireServer(action)
		return
	end
	if not isDrivingThisVehicle() then
		return
	end
	if input.KeyCode == EXIT_VEHICLE_KEY then
		remote:FireServer("TryExitVehicle")
		return
	end
	local holdPhaseBinding = pluginHoldPhaseBindingsByKey[input.KeyCode]
	if holdPhaseBinding then
		local holdAction = holdPhaseBinding.Action
		if not canUseActionForSeat(holdAction) then
			return
		end
		if isActionBlockedByLocks(holdAction) then
			return
		end
		if not pluginHeldActions[holdAction] then
			pluginHeldActions[holdAction] = true
			remote:FireServer(holdAction, "Begin")
		end
		return
	end
	local holdAction = pluginHoldBoolActionsByKey[input.KeyCode]
	if holdAction then
		if not canUseActionForSeat(holdAction) then
			return
		end
		if isActionBlockedByLocks(holdAction) then
			return
		end
		if actionRequiresPower(holdAction) and not hasVehiclePower() then
			return
		end
		if not pluginHeldActions[holdAction] then
			pluginHeldActions[holdAction] = true
			remote:FireServer(holdAction, true)
		end
		return
	end
	if action then
		if not canUseActionForSeat(action) then
			return
		end
		if isActionBlockedByLocks(action) then
			return
		end
		if actionRequiresPower(action) then
			if not hasVehiclePower() then
				return
			end
		end
		remote:FireServer(action)
	end
end)

UserInputService.InputEnded:Connect(function(input, gp)
	if gp then
		return
	end
	local holdPhaseBinding = pluginHoldPhaseBindingsByKey[input.KeyCode]
	if holdPhaseBinding and pluginHeldActions[holdPhaseBinding.Action] then
		pluginHeldActions[holdPhaseBinding.Action] = nil
		if holdPhaseBinding.StopSounds ~= "" then
			for soundName in string.gmatch(holdPhaseBinding.StopSounds, "[^,]+") do
				local sound = sounds and sounds[soundName]
				if sound and sound.IsPlaying then
					sound:Stop()
					sound.TimePosition = 0
				end
			end
		end
		remote:FireServer(holdPhaseBinding.Action, "End")
		return
	end
	local holdAction = pluginHoldBoolActionsByKey[input.KeyCode]
	if holdAction and pluginHeldActions[holdAction] then
		pluginHeldActions[holdAction] = nil
		remote:FireServer(holdAction, false)
	end
end)

local reverseSent = nil
task.spawn(function()
	while gui.Parent do
		if isDriverSeat and isDrivingThisVehicle() then
			local aValues = resolveAChassisValues()
			local gearValue = aValues and aValues:FindFirstChild("Gear")
			local gear = (gearValue and (gearValue:IsA("IntValue") or gearValue:IsA("NumberValue"))) and gearValue.Value or nil
			local rpmValue = aValues and aValues:FindFirstChild("RPM")
			if rpmValue and (rpmValue:IsA("IntValue") or rpmValue:IsA("NumberValue")) then
				remote:FireServer("SetRPMHint", rpmValue.Value)
			end
			local velocityValue = aValues and aValues:FindFirstChild("Velocity")
			if velocityValue and velocityValue:IsA("Vector3Value") then
				local mphScale = resolveSpeedScale("MPH")
				local mph = velocityValue.Value.Magnitude * mphScale
				remote:FireServer("SetSpeedHint", mph)
			end
			local brakeHint = false
			local brakeValue = aValues and aValues:FindFirstChild("Brake")
			if brakeValue then
				if brakeValue:IsA("BoolValue") then
					brakeHint = brakeValue.Value
				elseif brakeValue:IsA("NumberValue") then
					brakeHint = brakeValue.Value > 0.05
				end
			else
				brakeHint = seat.ThrottleFloat < -0.05
			end
			remote:FireServer("SetBrakeHint", brakeHint)
			local reverseNow = (type(gear) == "number") and (gear == -1) or false
			remote:FireServer("SetReverse", reverseNow)
			reverseSent = reverseNow
		else
			reverseSent = nil
		end
		task.wait(0.1)
	end
end)

local lastGearForShift = nil
local lastDoorLockedObserved = nil
local pluginAudioStateCache = {}

local function syncDoorLockFromState()
	local state = getStateFolder()
	local doorLockedValue = state and state:FindFirstChild("DoorLocked")
	local doorLocked = (doorLockedValue and doorLockedValue:IsA("BoolValue")) and doorLockedValue.Value or false
	if doorLockEnabled ~= doorLocked then
		doorLockEnabled = doorLocked
		refreshWindowControlUi()
	end
end

task.spawn(function()
	while gui.Parent do
		local state = getStateFolder()
		local doorLockedValue = state and state:FindFirstChild("DoorLocked")
			if doorLockedValue and doorLockedValue:IsA("BoolValue") then
				lastDoorLockedObserved = doorLockedValue.Value
				syncDoorLockFromState()
				local onDoorLockedChanged = function()
					local currentLocked = doorLockedValue.Value
					lastDoorLockedObserved = currentLocked
					syncDoorLockFromState()
				end
				if isDriverSeat then
					doorLockedValue.Changed:Connect(onDoorLockedChanged)
				else
					doorLockedValue:GetPropertyChangedSignal("Value"):Connect(onDoorLockedChanged)
				end
				return
			end
		task.wait(0.25)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	updateJumpLock()
	refreshSeatEnterPrompts()
	local showDashHud = isDriverSeat and isDrivingThisVehicle()
	if hud and hud.Root then
		hud.Root.Visible = showDashHud
	end
	local state = getStateFolder()
	if not state then
		return
	end
	local aValues = resolveAChassisValues()

	local rpmValue = state:FindFirstChild("EngineRPM")
	local speedValue = state:FindFirstChild("Speed")
	local gearValue = state:FindFirstChild("Gear")
	local tireWearValue = state:FindFirstChild("TireWear")
	local engineWearValue = state:FindFirstChild("EngineWear")
	local engineOnValue = state:FindFirstChild("EngineOn")
	local reverseValue = state:FindFirstChild("Reverse")
	local emergencyOnValue = state:FindFirstChild("EmergencyOn")
	local emergencySirenTypeValue = state:FindFirstChild("EmergencySirenType")
	local windowFLValue = state:FindFirstChild("WindowFL")
	local windowFRValue = state:FindFirstChild("WindowFR")
	local windowRLValue = state:FindFirstChild("WindowRL")
	local windowRRValue = state:FindFirstChild("WindowRR")
	local doorFLValue = state:FindFirstChild("DoorFL")
	local doorFRValue = state:FindFirstChild("DoorFR")
	local doorRLValue = state:FindFirstChild("DoorRL")
	local doorRRValue = state:FindFirstChild("DoorRR")
	local doorSLValue = state:FindFirstChild("DoorSL")
	local doorSRValue = state:FindFirstChild("DoorSR")

	local speedTextUnit = (gaugesConfig.Gauges and gaugesConfig.Gauges.SpeedUnit) or "MPH"
	local normalizedUnit = string.upper(speedTextUnit) == "KPH" and "KPH" or "MPH"

	local speedTextValue = 0
	local velocityFromAChassis = aValues and aValues:FindFirstChild("Velocity")
	if velocityFromAChassis and velocityFromAChassis:IsA("Vector3Value") then
		local unitScale = resolveSpeedScale(normalizedUnit)
		speedTextValue = velocityFromAChassis.Value.Magnitude * unitScale
	else
		local unitScale = resolveSpeedScale(normalizedUnit)
		local seatSpeed = seat.AssemblyLinearVelocity.Magnitude
		if normalizedUnit == "KPH" then
			speedTextValue = seatSpeed * unitScale
		else
			speedTextValue = seatSpeed * unitScale
		end
	end

	local rpmFromAChassis = aValues and aValues:FindFirstChild("RPM")
	local rpm = (rpmFromAChassis and rpmFromAChassis:IsA("NumberValue")) and rpmFromAChassis.Value or ((rpmValue and rpmValue:IsA("NumberValue")) and rpmValue.Value or 0)
	local idleRpmFloor = (gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.IdleRPM)) or 800
	if engineOnValue and engineOnValue:IsA("BoolValue") and engineOnValue.Value then
		rpm = math.max(rpm, idleRpmFloor)
	end
	local gearFromAChassis = aValues and aValues:FindFirstChild("Gear")
	local gear = (gearFromAChassis and (gearFromAChassis:IsA("NumberValue") or gearFromAChassis:IsA("IntValue"))) and gearFromAChassis.Value or ((gearValue and gearValue:IsA("NumberValue")) and gearValue.Value or 0)
	local transmissionModeValue = aValues and aValues:FindFirstChild("TransmissionMode")
	local transmissionMode = (transmissionModeValue and transmissionModeValue:IsA("StringValue")) and transmissionModeValue.Value or nil
	local boostTurboValue = aValues and aValues:FindFirstChild("BoostTurbo")
	local boostSuperValue = aValues and aValues:FindFirstChild("BoostSuper")
	local boostTurbo = (boostTurboValue and boostTurboValue:IsA("NumberValue")) and boostTurboValue.Value or 0
	local boostSuper = (boostSuperValue and boostSuperValue:IsA("NumberValue")) and boostSuperValue.Value or 0
	local totalBoost = math.max(0, boostTurbo + boostSuper)
	local tireWear = (tireWearValue and tireWearValue:IsA("NumberValue")) and tireWearValue.Value or 100
	local engineWear = (engineWearValue and engineWearValue:IsA("NumberValue")) and engineWearValue.Value or 100
	local gearText = formatGearDisplay(gear, transmissionMode)
	if hud then
		local displaySpeed = math.floor(speedTextValue + 0.5)
		local speedMax = hud.SpeedMaxMph or 180
		if normalizedUnit == "KPH" then
			speedMax = speedMax * 1.60934
		end
		if startupAnimation then
			startAnimTime = math.clamp((tick() - startAnimStart) / startAnimLength, 0, 1)
			local startAnimEquation = (math.sin(math.pi * (startAnimTime - 0.5)) + 1) / 2
			if startingPressed then
				startAnimAlpha = startAnimEquation
			else
				startAnimAlpha = (1 - startAnimEquation) * startOldAlpha
				if startAnimTime == 1 and starting then
					starting = false
				end
			end
		end

		hud.SpeedReadout.Text = tostring(displaySpeed)
		hud.SpeedUnit.Text = string.lower(normalizedUnit)
		hud.GearReadout.Text = gearText
		if hud.GearSub then
			hud.GearSub.Text = (transmissionMode == "Manual" and "M/T") or (transmissionMode == "Semi" and "S/T") or "A/T"
		end
		if hud.RpmReadout then
			hud.RpmReadout.Text = tostring(math.floor(rpm + 0.5))
		end
		if hud.TireWearText then
			hud.TireWearText.Text = string.format("TIRE %d%%", math.clamp(math.floor(tireWear + 0.5), 0, 100))
		end
		if hud.EngineWearText then
			hud.EngineWearText.Text = string.format("ENG %d%%", math.clamp(math.floor(engineWear + 0.5), 0, 100))
		end
		local tune = resolveAChassisTune()
		local redline = (tune and tonumber(tune.Redline)) or (hud.RpmMax or ((gaugesConfig.Gauges and gaugesConfig.Gauges.MaxRPM) or 7000))
		if tune and tune.Electric and not tune.Engine and tonumber(tune.E_Redline) then
			redline = tonumber(tune.E_Redline)
		end
		local revScale = math.ceil(redline / 12000) * 250
		local revEnd = (math.ceil(redline / 1000) * 1000) / revScale
		local tachRot = 225 * ((revEnd * revScale > 0) and (rpm / (revEnd * revScale)) or 0)
		local speedoRot = 225 * ((speedMax > 0) and (speedTextValue / speedMax) or 0)

		local tCount = (tune and tonumber(tune.Turbochargers)) or 0
		local sCount = (tune and tonumber(tune.Superchargers)) or 0
		local tMax = ((tune and tonumber(tune.T_Boost)) or 0) * tCount
		local sMax = ((tune and tonumber(tune.S_Boost)) or 0) * sCount
		local tboost = (boostTurbo * 1.2) - (tMax / 5)
		local sboost = boostSuper
		local boostDen = tMax + sMax
		local boostRot = math.clamp(90 + 180 * math.min(1, (boostDen > 0 and ((tboost + sboost) / boostDen) or 0)), 0, 270)
		local rpmNorm = math.clamp((redline > 0) and (rpm / redline) or 0, 0, 1)
		local speedNorm = math.clamp((speedMax > 0) and (speedTextValue / speedMax) or 0, 0, 1)
		local boostNorm = math.clamp((boostDen > 0) and ((tboost + sboost) / boostDen) or 0, 0, 1)

		hud.SpeedNeedle.Rotation = math.max(speedoRot + (225 - speedoRot) * startAnimAlpha, 0)
		hud.RpmNeedle.Rotation = math.max(tachRot + (225 - tachRot) * startAnimAlpha, 0)
		hud.BoostNeedle.Rotation = boostRot + (270 - boostRot) * startAnimAlpha
		if hud.PSIText then
			hud.PSIText.Text = string.format("%.1f", tboost + sboost)
		end
		if hud.SpeedBarFill then
			hud.SpeedBarFill.Size = UDim2.fromScale(speedNorm, 1)
		end
		if hud.RpmBarFill then
			hud.RpmBarFill.Size = UDim2.fromScale(rpmNorm, 1)
		end
		if hud.BoostBarFill then
			hud.BoostBarFill.Size = UDim2.fromScale(boostNorm, 1)
		end
		if hud.PowerText then
			local accessoryOnValue = state:FindFirstChild("AccessoryOn")
			local ignitionStartingValue = state:FindFirstChild("IgnitionStarting")
			local engineOnValue = state:FindFirstChild("EngineOn")
			local powerState = "OFF"
			local powerColor = Color3.fromRGB(235, 126, 96)
			if (ignitionStartingValue and ignitionStartingValue:IsA("BoolValue") and ignitionStartingValue.Value) then
				powerState = "START"
				powerColor = Color3.fromRGB(255, 198, 104)
			elseif (engineOnValue and engineOnValue:IsA("BoolValue") and engineOnValue.Value) then
				powerState = "RUN"
				powerColor = Color3.fromRGB(113, 231, 168)
			elseif (accessoryOnValue and accessoryOnValue:IsA("BoolValue") and accessoryOnValue.Value) then
				powerState = "ACC"
				powerColor = Color3.fromRGB(130, 205, 255)
			end
			hud.PowerText.Text = powerState
			hud.PowerText.TextColor3 = powerColor
		end
		if hud.RedlineTag then
			hud.RedlineTag.TextColor3 = (rpmNorm >= 0.9) and Color3.fromRGB(255, 104, 104) or Color3.fromRGB(245, 109, 109)
		end
		if hud.WindowSwitches then
			local statusColorOn = Color3.fromRGB(126, 236, 174)
			local statusColorOff = Color3.fromRGB(78, 86, 100)
			local function setWindowStatus(sw, isOn)
				if sw and sw.Status then
					sw.Status.BackgroundColor3 = isOn and statusColorOn or statusColorOff
				end
			end
			setWindowStatus(hud.WindowSwitches.FL, windowFLValue and windowFLValue:IsA("BoolValue") and windowFLValue.Value)
			setWindowStatus(hud.WindowSwitches.FR, windowFRValue and windowFRValue:IsA("BoolValue") and windowFRValue.Value)
			setWindowStatus(hud.WindowSwitches.RL, windowRLValue and windowRLValue:IsA("BoolValue") and windowRLValue.Value)
			setWindowStatus(hud.WindowSwitches.RR, windowRRValue and windowRRValue:IsA("BoolValue") and windowRRValue.Value)
		end
	end

	local aIsOnValue, aStartingValue = resolveAChassisIgnitionValues()
	local accessoryOnValue = state:FindFirstChild("AccessoryOn")
	local ignitionStartingValue = state:FindFirstChild("IgnitionStarting")
	local engineOn = (engineOnValue and engineOnValue:IsA("BoolValue")) and engineOnValue.Value or false
	local accessoryOn = (accessoryOnValue and accessoryOnValue:IsA("BoolValue")) and accessoryOnValue.Value or false
	local ignitionStarting = (ignitionStartingValue and ignitionStartingValue:IsA("BoolValue")) and ignitionStartingValue.Value or false
	if aIsOnValue and aIsOnValue:IsA("BoolValue") then
		-- Keep A-Chassis off during accessories stage; only engine-on should set IsOn.
		aIsOnValue.Value = engineOn
	end
	if aStartingValue and aStartingValue:IsA("BoolValue") then
		aStartingValue.Value = ignitionStarting
	end
		local reverseOn = (reverseValue and reverseValue:IsA("BoolValue")) and reverseValue.Value or false
	local soundsEnabled = soundCfg.Enabled ~= false
	if soundsEnabled then
		local throttleFloat = isDriverSeat and seat.ThrottleFloat or (((seat and seat:IsA("VehicleSeat")) and seat.ThrottleFloat) or 0)
		local throttleNorm = math.clamp(math.abs(throttleFloat), 0, 1)
		setLoopPlaying(sounds.EngineIdle, engineOn and not ignitionStarting)
		setLoopPlaying(sounds.EngineRev, engineOn)
		setLoopPlaying(sounds.ExhaustRumble, engineOn)
		setLoopPlaying(sounds.Reverse, engineOn and reverseOn)
		setLoopPlaying(sounds.Turbo, engineOn and totalBoost > 0.1)
		local transmissionOn = engineOn and isGearAllowedForTransmission(gearText)
		setLoopPlaying(sounds.Transmission, transmissionOn)
		local anyWindowOpen =
			(windowFLValue and windowFLValue:IsA("BoolValue") and windowFLValue.Value)
			or (windowFRValue and windowFRValue:IsA("BoolValue") and windowFRValue.Value)
			or (windowRLValue and windowRLValue:IsA("BoolValue") and windowRLValue.Value)
			or (windowRRValue and windowRRValue:IsA("BoolValue") and windowRRValue.Value)
		local windowWindMinSpeed = tonumber(soundCfg.WindowWind and soundCfg.WindowWind.MinSpeedMph) or 8
		local canHearWindowWind = isSeatedInThisVehicle() and anyWindowOpen and (math.abs(speedTextValue) >= windowWindMinSpeed)
		setLoopPlaying(sounds.WindowWind, canHearWindowWind)

		-- Blend engine timbre between off-throttle and on-throttle using EQ/distortion.
		applyThrottleTimbre(sounds.EngineRev, timbreTargets.EngineRev, throttleNorm)
		applyThrottleTimbre(sounds.ExhaustRumble, timbreTargets.ExhaustRumble, throttleNorm)
		if sounds.EngineRev then
			local maxRpm = (gaugesConfig.Gauges and gaugesConfig.Gauges.MaxRPM) or 7000
			local rpmNorm = math.clamp(rpm / maxRpm, 0, 1)
			sounds.EngineRev.PlaybackSpeed = 0.85 + (rpmNorm * 0.7)
			sounds.EngineRev.Volume = ((soundCfg.EngineRev and tonumber(soundCfg.EngineRev.Volume)) or 0.3) * (0.2 + rpmNorm * 0.8)
		end
		if sounds.ExhaustRumble then
			local maxRpm = (gaugesConfig.Gauges and gaugesConfig.Gauges.MaxRPM) or 7000
			local rpmNorm = math.clamp(rpm / maxRpm, 0, 1)
			sounds.ExhaustRumble.PlaybackSpeed = 0.78 + (rpmNorm * 0.5)
			sounds.ExhaustRumble.Volume = ((soundCfg.ExhaustRumble and tonumber(soundCfg.ExhaustRumble.Volume)) or 0.28) * (0.35 + rpmNorm * 0.65)
		end
		if sounds.Reverse then
			local maxRpm = (gaugesConfig.Gauges and gaugesConfig.Gauges.MaxRPM) or 7000
			local rpmNorm = math.clamp(rpm / maxRpm, 0, 1)
			sounds.Reverse.PlaybackSpeed = 0.95 + (rpmNorm * 0.15)
		end
		if sounds.Turbo then
			local boostNorm = math.clamp(totalBoost / 20, 0, 1)
			sounds.Turbo.PlaybackSpeed = 0.9 + (boostNorm * 0.5)
			sounds.Turbo.Volume = ((soundCfg.Turbo and tonumber(soundCfg.Turbo.Volume)) or 0.35) * boostNorm
		end
		if sounds.Transmission then
			local speedNorm = math.clamp(math.abs(speedTextValue) / 160, 0, 1)
			sounds.Transmission.PlaybackSpeed = 0.85 + speedNorm * 0.8
			sounds.Transmission.Volume = ((soundCfg.Transmission and tonumber(soundCfg.Transmission.Volume)) or 0.22) * (0.25 + speedNorm * 0.75)
		end
		if sounds.WindowWind then
			local windSpeedNorm = math.clamp(math.abs(speedTextValue) / 120, 0, 1)
			sounds.WindowWind.PlaybackSpeed = 0.8 + windSpeedNorm * 0.6
			sounds.WindowWind.Volume = ((soundCfg.WindowWind and tonumber(soundCfg.WindowWind.Volume)) or 0.35) * windSpeedNorm
		end
		if sounds.Shift then
			if lastGearForShift ~= nil and gear ~= lastGearForShift and engineOn then
				playOneShot(sounds.Shift)
			end
			lastGearForShift = gear
		end

		local emergencyOn = (emergencyOnValue and emergencyOnValue:IsA("BoolValue")) and emergencyOnValue.Value or false
		local sirenType = (emergencySirenTypeValue and emergencySirenTypeValue:IsA("StringValue")) and emergencySirenTypeValue.Value or tostring(soundCfg.EmergencySirenType or "Police")
		local sirenKey = string.upper(tostring(sirenType))
		local activeSiren = sounds.EmergencySirenPolice
		if sirenKey == "AMBULANCE" then
			activeSiren = sounds.EmergencySirenAmbulance
		elseif sirenKey == "FIRETRUCK" or sirenKey == "FIRE" then
			activeSiren = sounds.EmergencySirenFiretruck
		end
		setLoopPlaying(sounds.EmergencySirenPolice, emergencyOn and activeSiren == sounds.EmergencySirenPolice)
		setLoopPlaying(sounds.EmergencySirenAmbulance, emergencyOn and activeSiren == sounds.EmergencySirenAmbulance)
		setLoopPlaying(sounds.EmergencySirenFiretruck, emergencyOn and activeSiren == sounds.EmergencySirenFiretruck)

		for _, rule in ipairs(pluginClientAudioRules) do
			local sound = sounds[rule.Sound]
			if sound then
				local cacheKey = rule.Type .. ":" .. tostring(rule.State or rule.States or "") .. ":" .. rule.Sound
				local previousValue = pluginAudioStateCache[cacheKey]
				if rule.Type == "AnyTrueLoop" or rule.Type == "AllFalseTransition" then
					local anyOn = false
					for _, stateName in ipairs(parseStateList(rule.States)) do
						local valueObj = state:FindFirstChild(stateName)
						if valueObj and valueObj.Value == true then
							anyOn = true
							break
						end
					end
					if rule.Type == "AnyTrueLoop" then
						setLoopPlaying(sound, anyOn)
					elseif previousValue ~= nil and previousValue and (not anyOn) then
						playOneShot(sound)
					end
					pluginAudioStateCache[cacheKey] = anyOn
				else
					local stateValue = state:FindFirstChild(rule.State)
					if stateValue then
						local currentValue = stateValue.Value
						if rule.Type == "Pulse" then
							if previousValue ~= nil and currentValue ~= previousValue then
								playOneShot(sound)
							end
						elseif rule.Type == "TransitionFalse" then
							if previousValue ~= nil and previousValue and (not currentValue) then
								playOneShot(sound)
							end
						elseif rule.Type == "TransitionTrue" then
							if previousValue ~= nil and (not previousValue) and currentValue then
								playOneShot(sound)
							end
						elseif rule.Type == "StateLoop" then
							setLoopPlaying(sound, currentValue == true)
						end
						pluginAudioStateCache[cacheKey] = currentValue
					end
				end
			end
		end

		-- Startup pitch follows RPM while ignition phase is active.
		if sounds.EngineStart and sounds.EngineStart.IsPlaying then
			local tune = resolveAChassisTune()
			local ignRpm = (tune and tonumber(tune.IgnitionRPM)) or ((gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.IdleRPM)) or 800)
			ignRpm = math.max(1, ignRpm)
			local rpmNorm = math.clamp(rpm / ignRpm, 0, 1)
			sounds.EngineStart.PlaybackSpeed = 0.88 + (0.42 * rpmNorm)
		end
	else
		stopAllSounds()
	end
end)


player.CharacterAdded:Connect(function()
	task.defer(function()
		local humanoid = getLocalHumanoid()
		if humanoid then
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end
		jumpLocked = false
	end)
end)
