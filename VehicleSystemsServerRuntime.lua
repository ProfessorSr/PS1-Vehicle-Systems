local Runtime = {}

function Runtime.start(serverScript)
	local script = serverScript
	local CollectionService = game:GetService("CollectionService")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local vehicleFolder = script.Parent
	local vehicleModel = vehicleFolder.Parent
	local config = require(vehicleFolder:WaitForChild("VehicleSystemsConfig"))
	
	local function requireServerModule(moduleName)
		local moduleScript = script:FindFirstChild(moduleName)
		if not moduleScript then
			local legacyFolder = vehicleFolder:FindFirstChild("ServerModules")
			if legacyFolder then
				moduleScript = legacyFolder:FindFirstChild(moduleName)
			end
		end
		if not moduleScript then
			moduleScript = script:WaitForChild(moduleName)
		end
		return require(moduleScript)
	end
	
	local PartResolverModule = requireServerModule("PartResolver")
	local WindowsModule = requireServerModule("Windows")
	local EmergencyThemesModule = requireServerModule("EmergencyThemes")
	local DoorControlModule = requireServerModule("DoorControl")
	local SlidingDoorControlModule = requireServerModule("SlidingDoorControl")
	local WindowControlModule = requireServerModule("WindowControl")
	local HoodControlModule = requireServerModule("HoodControl")
	local TrunkControlModule = requireServerModule("TrunkControl")
	local PopupControlModule = requireServerModule("PopupControl")
	local WiperControlModule = requireServerModule("WiperControl")
	local AerodynamicsControlModule = requireServerModule("AerodynamicsControl")
	local TireWearModule = requireServerModule("TireWear")
	local EngineWearModule = requireServerModule("EngineWear")
	local VehicleDamageModule = requireServerModule("VehicleDamage")
	local LightCommandControlModule = requireServerModule("LightCommandControl")
	local HornControlModule = requireServerModule("HornControl")
	local IgnitionControlModule = requireServerModule("IgnitionControl")
	local OpenableClickDetectorsModule = requireServerModule("OpenableClickDetectors")
	local RemoteActionRouterModule = requireServerModule("RemoteActionRouter")
	local SeatClientBinderModule = requireServerModule("SeatClientBinder")
	local GaugeNeedleControlModule = requireServerModule("GaugeNeedleControl")
	local OpenableUtilsModule = requireServerModule("OpenableUtils")
	local DEBUG_REVERSE = config.Debug and config.Debug.ReverseTrace == true
	
	local function waitForAChassisReady()
		if vehicleModel:GetAttribute("AChassisReady") == true then
			return
		end
		vehicleModel:GetAttributeChangedSignal("AChassisReady"):Wait()
		while vehicleModel:GetAttribute("AChassisReady") ~= true do
			task.wait()
		end
	end
	
	waitForAChassisReady()
	
	local postReadyDelay = tonumber(vehicleModel:GetAttribute("VS_PostAChassisDelay")) or config.PostAChassisDelay or 0
	if postReadyDelay > 0 then
		task.wait(postReadyDelay)
	end
	
	local postReadyFrames = math.max(0, math.floor(tonumber(vehicleModel:GetAttribute("VS_PostAChassisFrames")) or config.PostAChassisFrames or 0))
	for _ = 1, postReadyFrames do
		RunService.Heartbeat:Wait()
	end
	
	local seat = vehicleModel:WaitForChild(config.SeatName)
	local clientGuiName = config.ClientGuiName .. "_" .. tostring(vehicleModel:GetAttribute("VIN") or vehicleModel.Name)
	if not seat:IsA("VehicleSeat") then
		error("[VehicleSystems] Seat is not a VehicleSeat: " .. seat:GetFullName())
	end
	vehicleModel:SetAttribute("VS_PluginEnabled", true)
	local remote = vehicleModel:FindFirstChild(config.RemoteName)
	if remote and not remote:IsA("RemoteEvent") then
		remote:Destroy()
		remote = nil
	end
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = config.RemoteName
		remote.Parent = vehicleModel
	end
	local stateFolder = vehicleModel:FindFirstChild(config.StateFolderName)
	if stateFolder and not stateFolder:IsA("Folder") then
		stateFolder:Destroy()
		stateFolder = nil
	end
	if not stateFolder then
		stateFolder = Instance.new("Folder")
		stateFolder.Name = config.StateFolderName
		stateFolder.Parent = vehicleModel
	end
	local function ensureValue(className, name, defaultValue)
		local v = stateFolder:FindFirstChild(name)
		local created = false
		if v and v.ClassName ~= className then
			v:Destroy()
			v = nil
		end
		if not v then
			v = Instance.new(className)
			v.Name = name
			v.Parent = stateFolder
			created = true
		end
		if defaultValue ~= nil and (created or v.Value == nil) then
			v.Value = defaultValue
		end
		return v
	end
	local state = {
		HeadlightMode = ensureValue("IntValue", "HeadlightMode", 0),
		Fog = ensureValue("BoolValue", "Fog", false),
		SignalLeft = ensureValue("BoolValue", "SignalLeft", false),
		SignalRight = ensureValue("BoolValue", "SignalRight", false),
		Hazard = ensureValue("BoolValue", "Hazard", false),
		EmergencyOn = ensureValue("BoolValue", "EmergencyOn", false),
		Brake = ensureValue("BoolValue", "Brake", false),
		Reverse = ensureValue("BoolValue", "Reverse", false),
		Running = ensureValue("BoolValue", "Running", false),
		Horn = ensureValue("BoolValue", "Horn", false),
		DoorFL = ensureValue("BoolValue", "DoorFL", false),
		DoorFR = ensureValue("BoolValue", "DoorFR", false),
		DoorRL = ensureValue("BoolValue", "DoorRL", false),
		DoorRR = ensureValue("BoolValue", "DoorRR", false),
		DoorSL = ensureValue("BoolValue", "DoorSL", false),
		DoorSR = ensureValue("BoolValue", "DoorSR", false),
		WindowFL = ensureValue("BoolValue", "WindowFL", false),
		WindowFR = ensureValue("BoolValue", "WindowFR", false),
		WindowRL = ensureValue("BoolValue", "WindowRL", false),
		WindowRR = ensureValue("BoolValue", "WindowRR", false),
		Hood = ensureValue("BoolValue", "Hood", false),
		Trunk = ensureValue("BoolValue", "Trunk", false),
		Popups = ensureValue("BoolValue", "Popups", false),
		Wipers = ensureValue("BoolValue", "Wipers", false),
		AccessoryOn = ensureValue("BoolValue", "AccessoryOn", false),
		IgnitionStarting = ensureValue("BoolValue", "IgnitionStarting", false),
		EngineOn = ensureValue("BoolValue", "EngineOn", (config.Engine and config.Engine.DefaultOn) ~= false),
		EngineRPM = ensureValue("NumberValue", "EngineRPM", 0),
		Speed = ensureValue("NumberValue", "Speed", 0),
		Gear = ensureValue("NumberValue", "Gear", 0),
		FuelLevel = ensureValue("NumberValue", "FuelLevel", (config.FuelSystem and config.FuelSystem.StartingFuel) or 100),
		EngineTemp = ensureValue("NumberValue", "EngineTemp", (config.EngineTemp and config.EngineTemp.Ambient) or 80),
		TireWear = ensureValue("NumberValue", "TireWear", (config.Wear and config.Wear.StartingTireWear) or 100),
		EngineWear = ensureValue("NumberValue", "EngineWear", (config.Wear and config.Wear.StartingEngineWear) or 100),
		VehicleDamage = ensureValue("NumberValue", "VehicleDamage", (config.Damage and config.Damage.StartingDamage) or 0),
		DoorLocked = ensureValue("BoolValue", "DoorLocked", false),
		IndicatorPulse = ensureValue("BoolValue", "IndicatorPulse", false),
		DoorLockPulse = ensureValue("IntValue", "DoorLockPulse", 0),
		DoorChimePulse = ensureValue("IntValue", "DoorChimePulse", 0),
		EngineStartPulse = ensureValue("IntValue", "EngineStartPulse", 0),
	}
	
	-- Force deterministic closed startup for openables.
	state.DoorFL.Value = false
	state.DoorFR.Value = false
	state.DoorRL.Value = false
	state.DoorRR.Value = false
	state.DoorSL.Value = false
	state.DoorSR.Value = false
	state.WindowFL.Value = false
	state.WindowFR.Value = false
	state.WindowRL.Value = false
	state.WindowRR.Value = false
	state.Hood.Value = false
	state.Trunk.Value = false
	state.Popups.Value = false
	state.Wipers.Value = false
	local clientTemplate = vehicleFolder:WaitForChild("VehicleSystemsClient")
	local function getDriverPlayer()
		local occ = seat.Occupant
		if not occ or not occ.Parent then
			return nil
		end
		return Players:GetPlayerFromCharacter(occ.Parent)
	end
	local function isDriver(player)
		return player == getDriverPlayer()
	end
	local seatAccessCfg = config.SeatAccess or {}
	local doorBySeatName = seatAccessCfg.DoorBySeatName or {}
	local seatByDoorRole = seatAccessCfg.SeatByDoorRole or {}
	local pendingSeatAuth = {}
	local pendingExitAuth = {}
	local seatTransitionBusy = {}
	local seatAuthWindow = tonumber(seatAccessCfg.AuthorizationWindowSeconds) or 1.0
	seatAuthWindow = math.max(0.1, seatAuthWindow)
	local function beginSeatTransition(player)
		if not player or seatTransitionBusy[player] then
			return false
		end
		seatTransitionBusy[player] = true
		return true
	end
	local function endSeatTransition(player)
		if player then
			seatTransitionBusy[player] = nil
		end
	end
	local function seatSuffixFromName(seatName)
		if type(seatName) ~= "string" then
			return nil
		end
		local u = string.upper(seatName)
		if string.find(u, "FR", 1, true) then
			return "FR"
		elseif string.find(u, "FL", 1, true) then
			return "FL"
		elseif string.find(u, "RR", 1, true) then
			return "RR"
		elseif string.find(u, "RL", 1, true) then
			return "RL"
		end
		return nil
	end
	local function getDoorRoleForSeatObj(seatObj)
		if not seatObj then
			return nil
		end
		local name = seatObj.Name
		local explicit = doorBySeatName[name]
		if type(explicit) == "string" and explicit ~= "" then
			return explicit
		end
		if seatObj == seat then
			return (type(seatAccessCfg.DriverDoorRole) == "string" and seatAccessCfg.DriverDoorRole ~= "") and seatAccessCfg.DriverDoorRole or "DoorFL"
		end
		local suffix = seatSuffixFromName(name)
		return suffix and ("Door" .. suffix) or nil
	end
	local function getSeatForDoorRole(roleName)
		if roleName == "DoorFL" then
			return seat
		end
		local explicitSeatName = seatByDoorRole[roleName]
		if type(explicitSeatName) == "string" and explicitSeatName ~= "" then
			local explicitSeat = vehicleModel:FindFirstChild(explicitSeatName, true)
			if explicitSeat and (explicitSeat:IsA("Seat") or explicitSeat:IsA("VehicleSeat")) then
				return explicitSeat
			end
		end
		local suffix = string.match(roleName or "", "^Door(FL|FR|RL|RR)$")
		if suffix then
			local fallbackName = suffix .. "PassSeat"
			local fallbackSeat = vehicleModel:FindFirstChild(fallbackName, true)
			if fallbackSeat and (fallbackSeat:IsA("Seat") or fallbackSeat:IsA("VehicleSeat")) then
				return fallbackSeat
			end
		end
		return nil
	end
	local function grantSeatAuth(player, seatObj)
		if not player or not seatObj then
			return
		end
		pendingSeatAuth[player] = {
			Seat = seatObj,
			Expire = tick() + seatAuthWindow,
		}
	end
	local function canPlayerOccupySeat(player, seatObj)
		if not player or not seatObj then
			return false
		end
		if seatObj == seat then
			return true
		end
		local role = getDoorRoleForSeatObj(seatObj)
		if not role then
			return true
		end
		local doorValue = state[role]
		if not (doorValue and doorValue.Value == true) then
			return false
		end
		local auth = pendingSeatAuth[player]
		if not auth then
			return false
		end
		if auth.Seat ~= seatObj or auth.Expire < tick() then
			pendingSeatAuth[player] = nil
			return false
		end
		pendingSeatAuth[player] = nil
		return true
	end
	local function grantExitAuth(player, seatObj)
		if not player or not seatObj then
			return
		end
		pendingExitAuth[player] = {
			Seat = seatObj,
			Expire = tick() + seatAuthWindow,
		}
	end
	local function canPlayerLeaveSeat(player, seatObj)
		if not player or not seatObj then
			return false
		end
		local auth = pendingExitAuth[player]
		if not auth then
			return false
		end
		if auth.Seat ~= seatObj or auth.Expire < tick() then
			pendingExitAuth[player] = nil
			return false
		end
		pendingExitAuth[player] = nil
		return true
	end
	local partResolver = PartResolverModule.new(CollectionService, vehicleModel)
	local function taggedInstances(tagName)
		return partResolver:taggedInstances(tagName)
	end
	local function resolveBasePart(inst)
		return PartResolverModule.resolveBasePart(inst)
	end
	local function resolveRootPart(inst)
		return PartResolverModule.resolveRootPart(inst)
	end
	local function getPartColor(part, fallback)
		local r = part:GetAttribute("VS_ColorR")
		local g = part:GetAttribute("VS_ColorG")
		local b = part:GetAttribute("VS_ColorB")
		if typeof(r) == "number" and typeof(g) == "number" and typeof(b) == "number" then
			return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
		end
		return fallback
	end
	local function ensureSpotlight(part, profile)
		local attachment = part:FindFirstChild("VS_LightAttachment")
		if not attachment or not attachment:IsA("Attachment") then
			attachment = Instance.new("Attachment")
			attachment.Name = "VS_LightAttachment"
			attachment.Parent = part
		end
		local spot = attachment:FindFirstChild("VS_SpotLight")
		if not spot or not spot:IsA("SpotLight") then
			if spot then
				spot:Destroy()
			end
			spot = Instance.new("SpotLight")
			spot.Name = "VS_SpotLight"
			spot.Parent = attachment
		end
		spot.Brightness = tonumber(part:GetAttribute("VS_Brightness")) or profile.Brightness
		spot.Range = tonumber(part:GetAttribute("VS_Range")) or profile.Range
		spot.Angle = tonumber(part:GetAttribute("VS_Angle")) or profile.Angle
		local shadows = part:GetAttribute("VS_Shadows")
		spot.Shadows = (typeof(shadows) == "boolean") and shadows or profile.Shadows
		spot.Color = getPartColor(part, profile.Color)
		spot.Enabled = false
		return spot
	end
	local function ensurePointLight(part, profile)
		local attachment = part:FindFirstChild("VS_InteriorLightAttachment")
		if not attachment or not attachment:IsA("Attachment") then
			attachment = Instance.new("Attachment")
			attachment.Name = "VS_InteriorLightAttachment"
			attachment.Parent = part
		end
		local point = attachment:FindFirstChild("VS_InteriorPointLight")
		if not point or not point:IsA("PointLight") then
			if point then
				point:Destroy()
			end
			point = Instance.new("PointLight")
			point.Name = "VS_InteriorPointLight"
			point.Parent = attachment
		end
		point.Brightness = tonumber(part:GetAttribute("VS_Brightness")) or profile.Brightness
		point.Range = tonumber(part:GetAttribute("VS_Range")) or profile.Range
		point.Color = getPartColor(part, profile.Color)
		point.Enabled = false
		point.Shadows = false
		return point
	end
	local function getRoleDirection(roleName, part)
		local override = part:GetAttribute("VS_Direction")
		if typeof(override) == "string" then
			local key = string.upper(override)
			if key == "FORWARD" then
				return part.CFrame.LookVector
			elseif key == "BACKWARD" then
				return -part.CFrame.LookVector
			elseif key == "UP" then
				return part.CFrame.UpVector
			elseif key == "DOWN" then
				return -part.CFrame.UpVector
			elseif key == "RIGHT" then
				return part.CFrame.RightVector
			elseif key == "LEFT" then
				return -part.CFrame.RightVector
			end
		end
		if roleName == "Brake" or roleName == "Reverse" or roleName == "SignalRear" then
			return -part.CFrame.LookVector
		elseif roleName == "SignalSideLeft" then
			return -part.CFrame.RightVector
		elseif roleName == "SignalSideRight" then
			return part.CFrame.RightVector
		end
		return part.CFrame.LookVector
	end
	local function setAttachmentDirection(attachment, worldDirection)
		local localDir = attachment.Parent.CFrame:VectorToObjectSpace(worldDirection.Unit)
		attachment.CFrame = CFrame.lookAt(Vector3.zero, localDir)
	end
	local emergencyThemes = EmergencyThemesModule.new({
		Config = config,
		Seat = seat,
		EnsureSpotlight = ensureSpotlight,
		ResolveBasePart = resolveBasePart,
		TaggedInstances = taggedInstances,
		GetRoleDirection = getRoleDirection,
		SetAttachmentDirection = setAttachmentDirection,
	})
	local lights = {
		Low = {},
		High = {},
		Fog = {},
		Brake = {},
		Reverse = {},
		SignalLeft = {},
		SignalRight = {},
		EmergencyRed = {},
		EmergencyBlue = {},
		EmergencyWhite = {},
		EmergencyAmber = {},
	}
	local reflectors = {
		Low = {},
		High = {},
		Fog = {},
		Brake = {},
		Reverse = {},
		SignalLeft = {},
		SignalRight = {},
	}
	local interiorLights = {
		Dome = {},
		DoorFL = {},
		DoorFR = {},
		DoorRL = {},
		DoorRR = {},
	}
	local emergencyThemeCount = 0
	local emergencyStep = 0
	local function mapLight(roleName, tagName, profile, directionRole, append)
		if not append then
			lights[roleName] = {}
		end
		if typeof(tagName) ~= "string" or tagName == "" then
			return
		end
		for _, inst in ipairs(taggedInstances(tagName)) do
			local part = resolveBasePart(inst)
			if part then
				local spot = ensureSpotlight(part, profile)
				local attachment = spot.Parent
				if attachment and attachment:IsA("Attachment") then
					setAttachmentDirection(attachment, getRoleDirection(directionRole or roleName, part))
				end
				table.insert(lights[roleName], {
					Spot = spot,
					Part = part,
					Profile = profile,
					OrigMaterial = part.Material,
					OrigColor = part.Color,
				})
			end
		end
	end
	local function mapEmergencyTheme(themeName, zoneName, tagName, append)
		emergencyThemes:map(themeName, zoneName, tagName, append)
	end
	local function setEmergencyThemeLightsEnabled(enabled)
		emergencyThemes:setEnabled(enabled, emergencyStep)
	end
	local function getReflectorRoleColor(roleName)
		local reflectorCfg = config.Reflectors or {}
		if roleName == "Low" then
			return reflectorCfg.LowColor or (config.Lights and config.Lights.Low and config.Lights.Low.Color) or Color3.fromRGB(255, 244, 214)
		elseif roleName == "High" then
			return reflectorCfg.HighColor or (config.Lights and config.Lights.High and config.Lights.High.Color) or Color3.fromRGB(245, 245, 255)
		elseif roleName == "Fog" then
			return reflectorCfg.FogColor or (config.Lights and config.Lights.Fog and config.Lights.Fog.Color) or Color3.fromRGB(255, 237, 181)
		elseif roleName == "Brake" then
			return reflectorCfg.BrakeColor or (config.Lights and config.Lights.Brake and config.Lights.Brake.Color) or Color3.fromRGB(255, 60, 60)
		elseif roleName == "Reverse" then
			return reflectorCfg.ReverseColor or (config.Lights and config.Lights.Reverse and config.Lights.Reverse.Color) or Color3.fromRGB(255, 255, 255)
		end
		return reflectorCfg.SignalColor or (config.Lights and config.Lights.Signal and config.Lights.Signal.Color) or Color3.fromRGB(255, 170, 0)
	end
	local function mapReflector(roleName, tagName)
		reflectors[roleName] = {}
		local reflectorCfg = config.Reflectors or {}
		if reflectorCfg.Enabled == false then
			return
		end
		if typeof(tagName) ~= "string" or tagName == "" then
			return
		end
		for _, inst in ipairs(taggedInstances(tagName)) do
			local part = resolveBasePart(inst)
			if part then
				local entry = {
					Part = part,
					OrigMaterial = part.Material,
					OrigColor = part.Color,
					OnColor = getPartColor(part, getReflectorRoleColor(roleName)),
				}
				table.insert(reflectors[roleName], entry)
				local useRoleColors = reflectorCfg.UseRoleColors ~= false
				part.Material = reflectorCfg.Material or part.Material
				local reflectanceValue = tonumber(part:GetAttribute("VS_Reflectance"))
				if reflectanceValue == nil then
					reflectanceValue = tonumber(reflectorCfg.Reflectance)
				end
				if reflectanceValue == nil then
					reflectanceValue = tonumber(part.Reflectance) or 0
				end
				part.Reflectance = math.clamp(reflectanceValue, 0, 1)
				if useRoleColors then
					part.Color = entry.OnColor or part.Color
				end
			end
		end
	end
	local function mapInteriorLight(roleName, tagName, profile)
		interiorLights[roleName] = {}
		for _, inst in ipairs(taggedInstances(tagName)) do
			local part = resolveBasePart(inst)
			if part then
				local point = ensurePointLight(part, profile)
				table.insert(interiorLights[roleName], {
					Point = point,
					Part = part,
					Profile = profile,
					OrigMaterial = part.Material,
					OrigColor = part.Color,
				})
			end
		end
	end
	mapLight("Low", config.Tags.LightLow, config.Lights.Low)
	mapLight("High", config.Tags.LightHigh, config.Lights.High)
	mapLight("Fog", config.Tags.LightFog, config.Lights.Fog)
	mapLight("Brake", config.Tags.LightBrake, config.Lights.Brake)
	mapLight("Reverse", config.Tags.LightReverse, config.Lights.Reverse)
	mapLight("SignalLeft", config.Tags.LightSignalLeft, config.Lights.Signal, "SignalFront")
	mapLight("SignalRight", config.Tags.LightSignalRight, config.Lights.Signal, "SignalFront")
	mapLight("SignalLeft", config.Tags.LightSignalLeftFront, config.Lights.Signal, "SignalFront", true)
	mapLight("SignalRight", config.Tags.LightSignalRightFront, config.Lights.Signal, "SignalFront", true)
	mapLight("SignalLeft", config.Tags.LightSignalLeftRear, config.Lights.Signal, "SignalRear", true)
	mapLight("SignalRight", config.Tags.LightSignalRightRear, config.Lights.Signal, "SignalRear", true)
	mapLight("SignalLeft", config.Tags.LightSignalLeftSide, config.Lights.Signal, "SignalSideLeft", true)
	mapLight("SignalRight", config.Tags.LightSignalRightSide, config.Lights.Signal, "SignalSideRight", true)
	mapLight("EmergencyRed", config.Tags.LightEmergencyRed, config.Lights.EmergencyRed or config.Lights.Signal, "SignalFront")
	mapLight("EmergencyBlue", config.Tags.LightEmergencyBlue, config.Lights.EmergencyBlue or config.Lights.Signal, "SignalFront")
	mapLight("EmergencyWhite", config.Tags.LightEmergencyWhite, config.Lights.EmergencyWhite or config.Lights.High, "SignalFront")
	mapLight("EmergencyAmber", config.Tags.LightEmergencyAmber, config.Lights.EmergencyAmber or config.Lights.Signal, "SignalFront")
	-- Backward compatibility aliases
	mapLight("EmergencyRed", config.Tags.LightEmergencyLeft, config.Lights.EmergencyRed or config.Lights.Signal, "SignalFront", true)
	mapLight("EmergencyBlue", config.Tags.LightEmergencyRight, config.Lights.EmergencyBlue or config.Lights.Signal, "SignalFront", true)
	mapEmergencyTheme("Police", "Front", config.Tags.LightEmergencyPoliceFront)
	mapEmergencyTheme("Police", "Side", config.Tags.LightEmergencyPoliceSide)
	mapEmergencyTheme("Police", "SideLeft", config.Tags.LightEmergencyPoliceSideLeft)
	mapEmergencyTheme("Police", "SideRight", config.Tags.LightEmergencyPoliceSideRight)
	mapEmergencyTheme("Police", "Rear", config.Tags.LightEmergencyPoliceRear)
	mapEmergencyTheme("Ambulance", "Front", config.Tags.LightEmergencyAmbulanceFront)
	mapEmergencyTheme("Ambulance", "Side", config.Tags.LightEmergencyAmbulanceSide)
	mapEmergencyTheme("Ambulance", "SideLeft", config.Tags.LightEmergencyAmbulanceSideLeft)
	mapEmergencyTheme("Ambulance", "SideRight", config.Tags.LightEmergencyAmbulanceSideRight)
	mapEmergencyTheme("Ambulance", "Rear", config.Tags.LightEmergencyAmbulanceRear)
	mapEmergencyTheme("Firetruck", "Front", config.Tags.LightEmergencyFiretruckFront)
	mapEmergencyTheme("Firetruck", "Side", config.Tags.LightEmergencyFiretruckSide)
	mapEmergencyTheme("Firetruck", "SideLeft", config.Tags.LightEmergencyFiretruckSideLeft)
	mapEmergencyTheme("Firetruck", "SideRight", config.Tags.LightEmergencyFiretruckSideRight)
	mapEmergencyTheme("Firetruck", "Rear", config.Tags.LightEmergencyFiretruckRear)
	-- Backward compatible theme-wide tags default to front behavior
	mapEmergencyTheme("Police", "Front", config.Tags.LightEmergencyPolice, true)
	mapEmergencyTheme("Ambulance", "Front", config.Tags.LightEmergencyAmbulance, true)
	mapEmergencyTheme("Firetruck", "Front", config.Tags.LightEmergencyFiretruck, true)
	-- Simple aliases
	mapEmergencyTheme("Police", "Front", "PoliceFront", true)
	mapEmergencyTheme("Police", "Side", "PoliceSide", true)
	mapEmergencyTheme("Police", "SideLeft", "PoliceSideLeft", true)
	mapEmergencyTheme("Police", "SideRight", "PoliceSideRight", true)
	mapEmergencyTheme("Police", "Rear", "PoliceRear", true)
	mapEmergencyTheme("Ambulance", "Front", "AmbulanceFront", true)
	mapEmergencyTheme("Ambulance", "Side", "AmbulanceSide", true)
	mapEmergencyTheme("Ambulance", "SideLeft", "AmbulanceSideLeft", true)
	mapEmergencyTheme("Ambulance", "SideRight", "AmbulanceSideRight", true)
	mapEmergencyTheme("Ambulance", "Rear", "AmbulanceRear", true)
	mapEmergencyTheme("Firetruck", "Front", "FiretruckFront", true)
	mapEmergencyTheme("Firetruck", "Side", "FiretruckSide", true)
	mapEmergencyTheme("Firetruck", "SideLeft", "FiretruckSideLeft", true)
	mapEmergencyTheme("Firetruck", "SideRight", "FiretruckSideRight", true)
	mapEmergencyTheme("Firetruck", "Rear", "FiretruckRear", true)
	emergencyThemeCount = emergencyThemes.Count
	mapReflector("Low", config.Tags.ReflectorLow)
	mapReflector("High", config.Tags.ReflectorHigh)
	mapReflector("Fog", config.Tags.ReflectorFog)
	mapReflector("Brake", config.Tags.ReflectorBrake)
	mapReflector("Reverse", config.Tags.ReflectorReverse)
	mapReflector("SignalLeft", config.Tags.ReflectorSignalLeft)
	mapReflector("SignalRight", config.Tags.ReflectorSignalRight)
	mapInteriorLight("Dome", config.Tags.InteriorDome, (config.InteriorLights and config.InteriorLights.Dome) or {Brightness = 1.2, Range = 10, Color = Color3.fromRGB(255, 240, 210)})
	mapInteriorLight("DoorFL", config.Tags.InteriorDoorFL, (config.InteriorLights and config.InteriorLights.Door) or {Brightness = 1.0, Range = 8, Color = Color3.fromRGB(255, 236, 205)})
	mapInteriorLight("DoorFR", config.Tags.InteriorDoorFR, (config.InteriorLights and config.InteriorLights.Door) or {Brightness = 1.0, Range = 8, Color = Color3.fromRGB(255, 236, 205)})
	mapInteriorLight("DoorRL", config.Tags.InteriorDoorRL, (config.InteriorLights and config.InteriorLights.Door) or {Brightness = 1.0, Range = 8, Color = Color3.fromRGB(255, 236, 205)})
	local gaugeNeedles3D = {
		Speed = {},
		RPM = {},
		Fuel = {},
		Temp = {},
	}
	local openableUtils = OpenableUtilsModule.new({
		CollectionService = CollectionService,
		VehicleModel = vehicleModel,
		Seat = seat,
		Config = config,
		TaggedInstances = taggedInstances,
		ResolveBasePart = resolveBasePart,
		ResolveRootPart = resolveRootPart,
		Debug = DEBUG_REVERSE,
	})
	local function rebuildGaugeNeedles3D()
		gaugeNeedles3D.Speed = openableUtils:mapGaugeNeedles("Speed", config.Tags.GaugeSpeedRoot, config.Tags.GaugeSpeedPart)
		gaugeNeedles3D.RPM = openableUtils:mapGaugeNeedles("RPM", config.Tags.GaugeRPMRoot, config.Tags.GaugeRPMPart)
		gaugeNeedles3D.Fuel = openableUtils:mapGaugeNeedles("Fuel", config.Tags.GaugeFuelRoot, config.Tags.GaugeFuelPart)
		gaugeNeedles3D.Temp = openableUtils:mapGaugeNeedles("Temp", config.Tags.GaugeTempRoot, config.Tags.GaugeTempPart)
	end
	rebuildGaugeNeedles3D()
	local function setLightsEnabled(lightList, enabled)
		for _, entry in ipairs(lightList) do
			local spot = entry.Spot
			local part = entry.Part
			local profile = entry.Profile
			if spot and spot.Parent then
				spot.Enabled = enabled
			end
			if part and part.Parent then
				local glowOn = part:GetAttribute("VS_GlowEnabled")
				if glowOn == nil then
					glowOn = true
				end
				if enabled and glowOn then
					part.Material = Enum.Material.Neon
					part.Color = getPartColor(part, profile.Color)
				else
					part.Material = entry.OrigMaterial
					part.Color = entry.OrigColor
				end
			end
		end
	end
	local function setInteriorLightsEnabled(lightList, enabled)
		for _, entry in ipairs(lightList) do
			local point = entry.Point
			local part = entry.Part
			local profile = entry.Profile
			if point and point.Parent then
				point.Enabled = enabled
			end
			if part and part.Parent then
				local glowOn = part:GetAttribute("VS_GlowEnabled")
				if glowOn == nil then
					glowOn = true
				end
				if enabled and glowOn then
					part.Material = Enum.Material.Neon
					part.Color = getPartColor(part, profile.Color)
				else
					part.Material = entry.OrigMaterial
					part.Color = entry.OrigColor
				end
			end
		end
	end
	local windowsSystem = WindowsModule.new({
		Config = config,
		Seat = seat,
		TaggedInstances = taggedInstances,
		ResolveBasePart = resolveBasePart,
		TweenService = TweenService,
	})
	local doorControl = nil
	local slidingDoorControl = nil
	local windowControl = nil
	local hoodControl = nil
	local trunkControl = nil
	local popupControl = nil
	local wiperControl = nil
	local aerodynamicsControl = nil
	local tireWearSystem = nil
	local engineWearSystem = nil
	local vehicleDamageSystem = nil
	local lightCommandControl = nil
	local hornControl = nil
	local ignitionControl = nil
	local gaugeNeedleControl = nil
	local openableClickDetectors = nil
	local remoteActionRouter = nil
	local seatClientBinder = nil
	local function forceClosedOpenables()
		if doorControl then doorControl:forceClosed() end
		if slidingDoorControl then slidingDoorControl:forceClosed() end
		if windowControl then windowControl:forceClosed() end
		if hoodControl then hoodControl:forceClosed() end
		if trunkControl then trunkControl:forceClosed() end
		if popupControl then popupControl:forceClosed() end
		if wiperControl then wiperControl:forceClosed() end
	end
	local indicatorBlinkPhase = false
	local emergencyBlinkPhase = false
	local wiperSweepPhase = false
	local reverseHintFromClient = nil
	local reverseHintStamp = 0
	local gearHintFromClient = nil
	local gearHintStamp = 0
	local speedHintFromClient = nil
	local speedHintStamp = 0
	local rpmHintFromClient = nil
	local rpmHintStamp = 0
	local brakeHintFromClient = nil
	local brakeHintStamp = 0
	local lastServerReverseLog = nil
	local function applyStateVisuals()
		local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
		local mode = math.clamp(tonumber(state.HeadlightMode.Value) or 0, 0, 2)
		local lowOn = hasPower and mode >= 1
		if config.LowBeamsFollowRunning == true then
			lowOn = lowOn or state.Running.Value
		end
		local highOn = hasPower and mode >= 2
		setLightsEnabled(lights.Low, lowOn and not highOn)
		setLightsEnabled(lights.High, highOn)
		setLightsEnabled(lights.Fog, hasPower and state.Fog.Value)
		setLightsEnabled(lights.Brake, hasPower and state.Brake.Value)
		setLightsEnabled(lights.Reverse, hasPower and state.Reverse.Value)
		local leftOn = state.Hazard.Value or state.SignalLeft.Value
		local rightOn = state.Hazard.Value or state.SignalRight.Value
		setLightsEnabled(lights.SignalLeft, hasPower and leftOn and indicatorBlinkPhase)
		setLightsEnabled(lights.SignalRight, hasPower and rightOn and indicatorBlinkPhase)
		local emergencyCfg = config.Emergency or {}
		local emergencyHasPower = (emergencyCfg.RequirePower == false) or hasPower
		local emergencyActive = (emergencyCfg.Enabled ~= false) and state.EmergencyOn.Value and emergencyHasPower
		local emergencyAlternate = emergencyCfg.Alternate ~= false
		if emergencyThemeCount > 0 then
			setLightsEnabled(lights.EmergencyRed, false)
			setLightsEnabled(lights.EmergencyBlue, false)
			setLightsEnabled(lights.EmergencyWhite, false)
			setLightsEnabled(lights.EmergencyAmber, false)
			setEmergencyThemeLightsEnabled(emergencyActive)
		else
			local emergencyRedOn = emergencyActive and (emergencyAlternate and emergencyBlinkPhase or true)
			local emergencyBlueOn = emergencyActive and (emergencyAlternate and (not emergencyBlinkPhase) or true)
			local emergencyWhiteOn = emergencyActive and (emergencyCfg.WhiteStrobe ~= false) and emergencyBlinkPhase
			local emergencyAmberOn = emergencyActive and (emergencyCfg.AmberFlash ~= false) and (emergencyAlternate and (not emergencyBlinkPhase) or emergencyBlinkPhase)
			setLightsEnabled(lights.EmergencyRed, emergencyRedOn)
			setLightsEnabled(lights.EmergencyBlue, emergencyBlueOn)
			setLightsEnabled(lights.EmergencyWhite, emergencyWhiteOn)
			setLightsEnabled(lights.EmergencyAmber, emergencyAmberOn)
		end
		local interiorCfg = config.InteriorLights or {}
		local anyDoorOpen = state.DoorFL.Value or state.DoorFR.Value or state.DoorRL.Value or state.DoorRR.Value or state.DoorSL.Value or state.DoorSR.Value
		local domeEnabled = interiorCfg.DomeEnabled ~= false
		setInteriorLightsEnabled(interiorLights.Dome, domeEnabled and anyDoorOpen)
		setInteriorLightsEnabled(interiorLights.DoorFL, hasPower and state.DoorFL.Value)
		setInteriorLightsEnabled(interiorLights.DoorFR, hasPower and state.DoorFR.Value)
		setInteriorLightsEnabled(interiorLights.DoorRL, hasPower and state.DoorRL.Value)
		setInteriorLightsEnabled(interiorLights.DoorRR, hasPower and state.DoorRR.Value)
		if config.AutoPopupsOnHeadlights then
			local popupState = mode > 0
			if popupControl then
				popupControl:applyVisuals(popupState)
			end
		else
			if popupControl then
				popupControl:applyVisuals()
			end
		end
		if doorControl then
			doorControl:applyVisuals()
		end
		if slidingDoorControl then
			slidingDoorControl:applyVisuals()
		end
		if windowControl then
			windowControl:applyVisuals()
		end
		if hoodControl then
			hoodControl:applyVisuals()
		end
		if trunkControl then
			trunkControl:applyVisuals()
		end
		if wiperControl then
			wiperControl:applyByPower(wiperSweepPhase, hasPower)
		end
	end
	for _, v in pairs(state) do
		v.Changed:Connect(applyStateVisuals)
	end
	task.spawn(function()
		while vehicleModel.Parent do
			local blinking = state.Hazard.Value or state.SignalLeft.Value or state.SignalRight.Value
			if blinking then
				indicatorBlinkPhase = not indicatorBlinkPhase
				state.IndicatorPulse.Value = not state.IndicatorPulse.Value
				applyStateVisuals()
				task.wait(config.IndicatorFlashRate)
			else
				if indicatorBlinkPhase then
					indicatorBlinkPhase = false
					applyStateVisuals()
				end
				task.wait(0.05)
			end
		end
	end)
	task.spawn(function()
		local emergencyCfg = config.Emergency or {}
		local flashRate = tonumber(emergencyCfg.FlashRate) or 0.12
		flashRate = math.max(0.05, tonumber(flashRate) or 0.12)
		while vehicleModel.Parent do
			if (emergencyCfg.Enabled ~= false) and state.EmergencyOn.Value then
				emergencyBlinkPhase = not emergencyBlinkPhase
				emergencyStep += 1
				applyStateVisuals()
				task.wait(flashRate)
			else
				if emergencyBlinkPhase then
					emergencyBlinkPhase = false
					applyStateVisuals()
				end
				task.wait(0.15)
			end
		end
	end)
	task.spawn(function()
		local wiperCfg = config.Wipers or {}
		local stepTime = tonumber(wiperCfg.StepTime) or 0.4
		while vehicleModel.Parent do
			local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
			if state.Wipers.Value and hasPower then
				wiperSweepPhase = not wiperSweepPhase
				applyStateVisuals()
				task.wait(stepTime)
			else
				if wiperSweepPhase then
					wiperSweepPhase = false
					applyStateVisuals()
				end
				task.wait(0.1)
			end
		end
	end)
	
	local function getSpeedMph()
		local velocity = seat.AssemblyLinearVelocity
		local studsToMph = (config.Gauges and tonumber(config.Gauges.StudsPerSecondToMph)) or 0.681818
		return velocity.Magnitude * studsToMph
	end
	
	local cachedAChassisVelocity = nil
	local cachedAChassisSpeedScale = nil
	local function resolveAChassisVelocityValue()
		if cachedAChassisVelocity and cachedAChassisVelocity.Parent then
			return cachedAChassisVelocity
		end
		local tuneModule = vehicleModel:FindFirstChild("A-Chassis Tune")
		if tuneModule then
			local interface = tuneModule:FindFirstChild("A-Chassis Interface")
			local values = interface and interface:FindFirstChild("Values")
			local velocity = values and values:FindFirstChild("Velocity")
			if velocity and velocity:IsA("Vector3Value") then
				cachedAChassisVelocity = velocity
				return velocity
			end
		end
		return nil
	end
	local function resolveAChassisSpeedScale()
		if cachedAChassisSpeedScale then
			return cachedAChassisSpeedScale
		end
		local tuneModule = vehicleModel:FindFirstChild("A-Chassis Tune")
		local readme = tuneModule and tuneModule:FindFirstChild("README")
		local unitsModule = readme and readme:FindFirstChild("Units")
		if unitsModule and unitsModule:IsA("ModuleScript") then
			local ok, units = pcall(require, unitsModule)
			if ok and type(units) == "table" and type(units.Length_mm) == "number" then
				cachedAChassisSpeedScale = (units.Length_mm / 1000) * 2.23693629
				return cachedAChassisSpeedScale
			end
		end
		cachedAChassisSpeedScale = nil
		return nil
	end
	local function getVehicleSpeedMph()
		local aVelocity = resolveAChassisVelocityValue()
		local aScale = resolveAChassisSpeedScale()
		if aVelocity and aScale then
			return aVelocity.Value.Magnitude * aScale
		end
		return getSpeedMph()
	end
	
	task.spawn(function()
		local function resolveGearValueObject()
			-- A-Chassis specific path first
			local aChassisValues = vehicleModel:FindFirstChild("A-Chassis Tune", true)
			if aChassisValues then
				local interface = aChassisValues:FindFirstChild("A-Chassis Interface")
				if interface then
					local vals = interface:FindFirstChild("Values")
					if vals then
						local g = vals:FindFirstChild("Gear")
						if g and (g:IsA("IntValue") or g:IsA("NumberValue")) then
							return g
						end
					end
				end
			end
			-- Fallback to other paths
			local values = vehicleModel:FindFirstChild("Values", true)
			if values then
				local g = values:FindFirstChild("Gear")
				if g and (g:IsA("IntValue") or g:IsA("NumberValue")) then
					return g
				end
			end
			for _, inst in ipairs(vehicleModel:GetDescendants()) do
				if inst.Name == "Gear" and (inst:IsA("IntValue") or inst:IsA("NumberValue")) then
					return inst
				end
			end
			return nil
		end
		local gearValueObject = resolveGearValueObject()
		local function readGear()
			if gearValueObject and gearValueObject.Parent then
				return gearValueObject.Value, "ValueObject:Gear"
			end
			gearValueObject = resolveGearValueObject()
			if gearValueObject and gearValueObject.Parent then
				return gearValueObject.Value, "ValueObject:Gear(Refreshed)"
			end
			for _, name in ipairs({"Gear", "CurrentGear", "TransmissionGear", "SelectedGear"}) do
				local v = vehicleModel:GetAttribute(name)
				if typeof(v) == "number" then
					return v, "CarAttr:" .. name
				end
				local sv = seat:GetAttribute(name)
				if typeof(sv) == "number" then
					return sv, "SeatAttr:" .. name
				end
			end
			-- A-Chassis specific fallback
			local aChassisValues = vehicleModel:FindFirstChild("A-Chassis Tune", true)
			if aChassisValues then
				local interface = aChassisValues:FindFirstChild("A-Chassis Interface")
				if interface then
					local vals = interface:FindFirstChild("Values")
					if vals then
						local g = vals:FindFirstChild("Gear")
						if g and (g:IsA("IntValue") or g:IsA("NumberValue")) then
							return g.Value, "A-Chassis.Values.Gear"
						end
					end
				end
			end
			if (tick() - gearHintStamp) <= 1.0 and type(gearHintFromClient) == "number" then
				return gearHintFromClient, "ClientHint:Gear"
			end
			return nil, "NotFound"
		end
		local idleRpm = (config.Gauges and config.Gauges.IdleRPM) or 800
		local maxRpm = (config.Gauges and config.Gauges.MaxRPM) or 7000
		local fuelCfg = config.FuelSystem or {}
		local tempCfg = config.EngineTemp or {}
		local fuelEnabled = fuelCfg.Enabled ~= false
		local tempEnabled = tempCfg.Enabled ~= false
		local fuelBurnIdle = tonumber(fuelCfg.BurnRateIdle) or 0.0015
		local fuelBurnLoad = tonumber(fuelCfg.BurnRateLoad) or 0.015
		local ambientTemp = tonumber(tempCfg.Ambient) or 80
		local normalTemp = tonumber(tempCfg.Normal) or 195
		local maxTemp = tonumber(tempCfg.Max) or 260
		local warmupRate = tonumber(tempCfg.WarmupRate) or 22
		local cooldownRate = tonumber(tempCfg.CooldownRate) or 14
		while vehicleModel.Parent do
			local dt = 0.05
			local throttle = seat.ThrottleFloat
			local gear, source = readGear()
			local brakeByThrottle = throttle < -0.05
			local brakeByHint = ((tick() - brakeHintStamp) <= 0.35) and (brakeHintFromClient == true)
			state.Brake.Value = brakeByThrottle or brakeByHint
			state.Gear.Value = (type(gear) == "number") and gear or 0
			local liveSpeedMph = getVehicleSpeedMph()
			local gaugeSpeedMph = liveSpeedMph
			if (tick() - speedHintStamp) <= 1.0 and type(speedHintFromClient) == "number" then
					gaugeSpeedMph = math.max(0, tonumber(speedHintFromClient) or 0)
			end
			state.Speed.Value = liveSpeedMph
			if (tick() - reverseHintStamp) <= 1.0 and type(reverseHintFromClient) == "boolean" then
				state.Reverse.Value = reverseHintFromClient
				if DEBUG_REVERSE then
					local msg = string.format("using client hint reverse=%s", tostring(reverseHintFromClient))
					if msg ~= lastServerReverseLog then
						print("[VehicleSystemsServer][ReverseTrace] " .. msg)
						lastServerReverseLog = msg
					end
				end
			elseif gear ~= nil then
				state.Reverse.Value = gear == -1
				if DEBUG_REVERSE then
					local msg = string.format("source=%s gear=%s reverse=%s", tostring(source), tostring(gear), tostring(state.Reverse.Value))
					if msg ~= lastServerReverseLog then
						print("[VehicleSystemsServer][ReverseTrace] " .. msg)
						lastServerReverseLog = msg
					end
				end
			else
				state.Reverse.Value = false
				if DEBUG_REVERSE then
					local msg = "gear source not found; forcing reverse=false"
					if msg ~= lastServerReverseLog then
						print("[VehicleSystemsServer][ReverseTrace] " .. msg)
						lastServerReverseLog = msg
					end
				end
			end
			if config.AutoRunningLightsOnOccupant then
				state.Running.Value = seat.Occupant ~= nil
			else
				state.Running.Value = state.EngineOn.Value
			end
			-- Intentionally do not auto-start on seat entry; engine state changes must be explicit.
			if state.EngineOn.Value then
				local throttleNorm = math.clamp(math.abs(tonumber(throttle) or 0), 0, 1)
				local speedNorm = math.clamp((tonumber(state.Speed.Value) or 0) / 140, 0, 1)
				state.EngineRPM.Value = math.clamp(idleRpm + ((maxRpm - idleRpm) * math.max(tonumber(throttleNorm) or 0, (tonumber(speedNorm) or 0) * 0.8)), idleRpm, maxRpm)
			else
				state.EngineRPM.Value = 0
			end
			if state.EngineOn.Value and (tick() - rpmHintStamp) <= 0.35 and type(rpmHintFromClient) == "number" then
				state.EngineRPM.Value = math.clamp(tonumber(rpmHintFromClient) or 0, 0, maxRpm)
			end
			if fuelEnabled and state.EngineOn.Value then
				local throttleNorm = math.clamp(math.abs(tonumber(throttle) or 0), 0, 1)
				local speedNorm = math.clamp((tonumber(state.Speed.Value) or 0) / 140, 0, 1)
				local burnRate = fuelBurnIdle + fuelBurnLoad * math.max(tonumber(throttleNorm) or 0, tonumber(speedNorm) or 0)
				state.FuelLevel.Value = math.clamp(state.FuelLevel.Value - (burnRate * dt), 0, 100)
			end
			if tempEnabled then
				local targetTemp = ambientTemp
				if state.EngineOn.Value then
					local rpmNorm = math.clamp((maxRpm > 0) and ((tonumber(state.EngineRPM.Value) or 0) / maxRpm) or 0, 0, 1)
					targetTemp = normalTemp + (maxTemp - normalTemp) * rpmNorm
					local t = math.clamp(warmupRate * dt / math.max(1, (tonumber(maxTemp) or 0) - (tonumber(ambientTemp) or 0)), 0, 1)
					local engineTempNow = tonumber(state.EngineTemp.Value) or ambientTemp
					state.EngineTemp.Value = engineTempNow + (targetTemp - engineTempNow) * t
				else
					local t = math.clamp(cooldownRate * dt / math.max(1, (tonumber(maxTemp) or 0) - (tonumber(ambientTemp) or 0)), 0, 1)
					local engineTempNow = tonumber(state.EngineTemp.Value) or ambientTemp
					state.EngineTemp.Value = engineTempNow + (ambientTemp - engineTempNow) * t
				end
				state.EngineTemp.Value = math.clamp(tonumber(state.EngineTemp.Value) or ambientTemp, ambientTemp, maxTemp)
			end
		if gaugeNeedleControl then
			gaugeNeedleControl:drive(gaugeNeedles3D, dt, gaugeSpeedMph)
		end
		if aerodynamicsControl then
			aerodynamicsControl:update(dt)
		end
		task.wait(dt)
	end
end)
	task.spawn(function()
		while vehicleModel.Parent do
			if engineWearSystem then
				engineWearSystem:update(state, seat)
			end
			if tireWearSystem then
				tireWearSystem:update(state, seat)
			end
			if vehicleDamageSystem then
				vehicleDamageSystem:update(state)
			end
			task.wait(1)
		end
	end)
	local function pulseInt(v)
		v.Value = (v.Value + 1) % 1000000
	end
	doorControl = DoorControlModule.new(state, function()
		pulseInt(state.DoorChimePulse)
	end, {Utils = openableUtils, Config = config})
	slidingDoorControl = SlidingDoorControlModule.new(state, function()
		pulseInt(state.DoorChimePulse)
	end, {
		Utils = openableUtils,
		Config = config,
		TweenService = TweenService,
		TaggedInstances = taggedInstances,
		ResolveBasePart = resolveBasePart,
	})
	windowControl = WindowControlModule.new(state, function()
		pulseInt(state.DoorChimePulse)
	end, {Utils = openableUtils, Config = config, WindowsSystem = windowsSystem})
	hoodControl = HoodControlModule.new(state, function()
		pulseInt(state.DoorChimePulse)
	end, {Utils = openableUtils, Config = config})
	trunkControl = TrunkControlModule.new(state, function()
		pulseInt(state.DoorChimePulse)
	end, {Utils = openableUtils, Config = config})
	popupControl = PopupControlModule.new(state, {Utils = openableUtils, Config = config})
	wiperControl = WiperControlModule.new(state, config, {Utils = openableUtils})
	aerodynamicsControl = AerodynamicsControlModule.new(config, vehicleModel, seat)
	doorControl:setup()
	slidingDoorControl:setup()
	windowControl:setup()
	hoodControl:setup()
	trunkControl:setup()
	popupControl:setup()
	wiperControl:setup()
	aerodynamicsControl:setup()
	gaugeNeedleControl = GaugeNeedleControlModule.new(config, state)
	tireWearSystem = TireWearModule.new(config)
	engineWearSystem = EngineWearModule.new(config)
	vehicleDamageSystem = VehicleDamageModule.new(config)
	lightCommandControl = LightCommandControlModule.new(state, config)
	hornControl = HornControlModule.new(state)
	ignitionControl = IgnitionControlModule.new(state, config, function()
		pulseInt(state.EngineStartPulse)
	end)
	
	local function setWindowByRole(roleName, isOpen)
		if windowControl then
			windowControl:setByRole(roleName, isOpen)
		end
	end
	local function toggleOpenableByRole(roleName)
		if roleName == "DoorFL" or roleName == "DoorFR" or roleName == "DoorRL" or roleName == "DoorRR" then
			if doorControl then
				doorControl:toggle(roleName)
			end
		elseif roleName == "DoorSL" or roleName == "DoorSR" then
			if slidingDoorControl then
				slidingDoorControl:toggle(roleName)
			end
		elseif roleName == "WindowFL" or roleName == "WindowFR" or roleName == "WindowRL" or roleName == "WindowRR" then
			if windowControl then
				windowControl:toggleByRole(roleName)
			end
		elseif roleName == "WindowsAll" then
			if windowControl then
				windowControl:toggleAll()
			end
		elseif roleName == "Trunk" then
			if trunkControl then
				trunkControl:toggle()
			end
		elseif roleName == "Hood" then
			if hoodControl then
				hoodControl:toggle()
			end
		elseif roleName == "Popups" then
			if popupControl then
				popupControl:toggle()
			end
		elseif roleName == "Wipers" then
			if wiperControl then
				wiperControl:toggle()
			end
		end
	end
	local function tryExitFromSeatForRole(player, roleName)
		if not player or type(roleName) ~= "string" then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		local targetSeat = getSeatForDoorRole(roleName)
		if not (seatPart and targetSeat and seatPart == targetSeat) then
			return
		end
		local doorValue = state[roleName]
		if not (doorValue and doorValue.Value == true) then
			return
		end
		if not beginSeatTransition(player) then
			return
		end
		grantExitAuth(player, targetSeat)
		task.spawn(function()
			local ok = pcall(function()
				local root = humanoid.Parent and humanoid.Parent:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then
					local ejectSign = 1
					if roleName == "DoorFL" or roleName == "DoorRL" or roleName == "DoorSL" then
						ejectSign = -1
					end
					local ejectVector = targetSeat.CFrame.RightVector * ejectSign
					local backwardVector = -targetSeat.CFrame.LookVector
					local endCFrame = targetSeat.CFrame + (ejectVector * 6) + (backwardVector * 2) + Vector3.new(0, 1.5, 0)
					local oldWalkSpeed = humanoid.WalkSpeed
					local oldJumpPower = humanoid.JumpPower
					local oldAutoRotate = humanoid.AutoRotate
					local oldAnchored = root.Anchored
					humanoid.WalkSpeed = 0
					humanoid.JumpPower = 0
					humanoid.AutoRotate = false
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
					humanoid.Sit = false
					RunService.Heartbeat:Wait()
					root.Anchored = true
					local tween = TweenService:Create(root, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = endCFrame})
					tween:Play()
					tween.Completed:Wait()
					root.Anchored = oldAnchored
					humanoid.WalkSpeed = oldWalkSpeed
					humanoid.JumpPower = oldJumpPower
					humanoid.AutoRotate = oldAutoRotate
					if humanoid.Health > 0 then
						humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
					end
				end
			end)
			endSeatTransition(player)
		end)
	end
	local function tryEnterVehicleFromNearbyDoor(player)
		if not player then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root then
			return
		end
		if humanoid.SeatPart and humanoid.SeatPart:IsDescendantOf(vehicleModel) then
			return
		end
		local maxEnterDistance = math.max(2, tonumber(seatAccessCfg.MaxEnterDistance) or 10)
		local bestRole = nil
		local bestSeat = nil
		local bestDistance = nil
		for _, roleName in ipairs({"DoorFL", "DoorFR", "DoorRL", "DoorRR", "DoorSL", "DoorSR"}) do
			local doorValue = state[roleName]
			if doorValue and doorValue.Value == true then
				local seatObj = getSeatForDoorRole(roleName)
				if seatObj and seatObj.Occupant == nil then
					local d = (seatObj.Position - root.Position).Magnitude
					if d <= maxEnterDistance and (bestDistance == nil or d < bestDistance) then
						bestDistance = d
						bestRole = roleName
						bestSeat = seatObj
					end
				end
			end
		end
		if bestRole and bestSeat then
			grantSeatAuth(player, bestSeat)
			bestSeat:Sit(humanoid)
		end
	end
	local function requestEnterSeat(player, targetSeat)
		if not player or not targetSeat then
			return
		end
		local roleName = getDoorRoleForSeatObj(targetSeat)
		if not roleName then
			return
		end
		local doorValue = state[roleName]
		if not (doorValue and doorValue.Value == true) then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end
		if humanoid.SeatPart and humanoid.SeatPart:IsDescendantOf(vehicleModel) then
			return
		end
		if targetSeat.Occupant ~= nil then
			return
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		local maxEnterDistance = math.max(2, tonumber(seatAccessCfg.MaxEnterDistance) or 10)
		if root and (targetSeat.Position - root.Position).Magnitude > maxEnterDistance then
			return
		end
		if not beginSeatTransition(player) then
			return
		end
		local ok = pcall(function()
			if root and root:IsA("BasePart") then
				local oldWalkSpeed = humanoid.WalkSpeed
				local oldJumpPower = humanoid.JumpPower
				local oldAutoRotate = humanoid.AutoRotate
				local oldAnchored = root.Anchored
				humanoid.WalkSpeed = 0
				humanoid.JumpPower = 0
				humanoid.AutoRotate = false
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				root.Anchored = true
				local targetCFrame = targetSeat.CFrame + Vector3.new(0, 2.2, 0)
				local tween = TweenService:Create(root, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {CFrame = targetCFrame})
				tween:Play()
				tween.Completed:Wait()
				root.Anchored = oldAnchored
				humanoid.WalkSpeed = oldWalkSpeed
				humanoid.JumpPower = oldJumpPower
				humanoid.AutoRotate = oldAutoRotate
			end
			grantSeatAuth(player, targetSeat)
			targetSeat:Sit(humanoid)
		end)
		endSeatTransition(player)
	end
	local function handleDoorInteractByRole(player, roleName)
		if type(roleName) ~= "string" then
			return
		end
		toggleOpenableByRole(roleName)
	end
	local function tryExitVehicleFromCurrentSeat(player)
		if not player then
			return
		end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		if not (seatPart and seatPart:IsDescendantOf(vehicleModel)) then
			return
		end
		local role = getDoorRoleForSeatObj(seatPart)
		if not role then
			return
		end
		tryExitFromSeatForRole(player, role)
	end
	local function canUseDoorAction(player, action)
		local character = player and player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			return false
		end
		local tags = config.Tags or {}
		local roleByAction = {
			ToggleDoorFL = "DoorFL",
			ToggleDoorFR = "DoorFR",
			ToggleDoorRL = "DoorRL",
			ToggleDoorRR = "DoorRR",
			ToggleDoorSL = "DoorSL",
			ToggleDoorSR = "DoorSR",
		}
		local roleName = roleByAction[action]
		if not roleName then
			return false
		end
		local seatPart = humanoid and humanoid.SeatPart
		if seatPart and seatPart:IsDescendantOf(vehicleModel) then
			local seatRole = getDoorRoleForSeatObj(seatPart)
			return seatRole == roleName
		end
		local clickTagByRole = {
			DoorFL = tags.ClickDoorFL,
			DoorFR = tags.ClickDoorFR,
			DoorRL = tags.ClickDoorRL,
			DoorRR = tags.ClickDoorRR,
			DoorSL = tags.ClickDoorSL,
			DoorSR = tags.ClickDoorSR,
		}
		local rootTagByRole = {
			DoorFL = tags.DoorFLRoot,
			DoorFR = tags.DoorFRRoot,
			DoorRL = tags.DoorRLRoot,
			DoorRR = tags.DoorRRRoot,
			DoorSL = tags.DoorSLRoot,
			DoorSR = tags.DoorSRRoot,
		}
		local maxDistance = math.max(0, tonumber(config.DoorKeyMaxDistance) or 2)
		local targetParts = {}
		local function addTagged(tagName)
			if typeof(tagName) ~= "string" or tagName == "" then
				return
			end
			for _, inst in ipairs(taggedInstances(tagName)) do
				local p = resolveBasePart(inst)
				if p then
					table.insert(targetParts, p)
				end
			end
		end
		addTagged(clickTagByRole[roleName])
		if #targetParts == 0 and ((config.ClickDetectors or {}).UseDoorRootAsFallback ~= false) then
			addTagged(rootTagByRole[roleName])
		end
		for _, part in ipairs(targetParts) do
			local localPos = part.CFrame:PointToObjectSpace(root.Position)
			local halfSize = part.Size * 0.5
			local dx = math.max(math.abs(localPos.X) - halfSize.X, 0)
			local dy = math.max(math.abs(localPos.Y) - (halfSize.Y + 1.5), 0)
			local dz = math.max(math.abs(localPos.Z) - halfSize.Z, 0)
			local distanceToDoorBounds = math.sqrt((dx * dx) + (dy * dy) + (dz * dz))
			if distanceToDoorBounds <= maxDistance then
				return true
			end
		end
		return false
	end
	openableClickDetectors = OpenableClickDetectorsModule.new({
		Config = config,
		TaggedInstances = taggedInstances,
		ResolveBasePart = resolveBasePart,
		ToggleOpenableByRole = toggleOpenableByRole,
		HandleDoorInteract = handleDoorInteractByRole,
	})
	openableClickDetectors:attach()
	remoteActionRouter = RemoteActionRouterModule.new({
		State = state,
		Config = config,
		Remote = remote,
		VehicleModel = vehicleModel,
		IsDriver = isDriver,
		ToggleOpenableByRole = toggleOpenableByRole,
		SetWindowByRole = setWindowByRole,
		LightCommandControl = lightCommandControl,
		HornControl = hornControl,
		IgnitionControl = ignitionControl,
		PulseDoorLock = function()
			pulseInt(state.DoorLockPulse)
		end,
		SetReverseHint = function(value)
			reverseHintFromClient = value
			reverseHintStamp = tick()
		end,
		SetGearHint = function(value)
			gearHintFromClient = value
			gearHintStamp = tick()
		end,
		SetSpeedHint = function(value)
			speedHintFromClient = value
			speedHintStamp = tick()
		end,
		SetRPMHint = function(value)
			rpmHintFromClient = value
			rpmHintStamp = tick()
		end,
		SetBrakeHint = function(value)
			brakeHintFromClient = value
			brakeHintStamp = tick()
		end,
		CanUseDoorAction = canUseDoorAction,
		TryEnterVehicle = tryEnterVehicleFromNearbyDoor,
		TryExitVehicle = tryExitVehicleFromCurrentSeat,
		DebugReverse = DEBUG_REVERSE,
	})
	remote.OnServerEvent:Connect(function(player, action, payload)
		if remoteActionRouter then
			remoteActionRouter:handle(player, action, payload)
		end
	end)
	seatClientBinder = SeatClientBinderModule.new({
		Players = Players,
		VehicleModel = vehicleModel,
		Seat = seat,
		Config = config,
		ClientTemplate = clientTemplate,
		ConfigTemplate = vehicleFolder.VehicleSystemsConfig,
		ClientGuiName = clientGuiName,
		Remote = remote,
		CanOccupySeat = canPlayerOccupySeat,
		CanLeaveSeat = canPlayerLeaveSeat,
		RequestEnterSeat = requestEnterSeat,
	})
	seatClientBinder:start()
	
	applyStateVisuals()
	task.defer(forceClosedOpenables)

end

return Runtime
