local Lighting = {}
Lighting.__index = Lighting

local LightingConfig = require(script.Parent:WaitForChild("Config"))
local LightingTags = require(script.Parent:WaitForChild("Tags"))
local Exterior = require(script.Parent:WaitForChild("Exterior"))
local Interior = require(script.Parent:WaitForChild("Interior"))
local Emergency = require(script.Parent:WaitForChild("Emergency"))
local AmbientLighting = require(script.Parent:WaitForChild("AmbientLighting"):WaitForChild("init"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))

function Lighting.getPluginInfo()
	local info = {
		Name = LightingTags.Name,
		StateValues = {
			-- Lighting owns the blink pulse; turn signals only set left/right/hazard state.
			IndicatorPulse = {ClassName = "BoolValue", Default = false},
			EmergencySirenType = {ClassName = "StringValue", Default = "Auto"},
		},
		Sounds = LightingConfig.Sounds,
		ClientAudio = LightingConfig.ClientAudio,
	}
	local childInfo = AmbientLighting.getPluginInfo()
	for _, actionName in ipairs(childInfo.Actions or {}) do
		info.Actions = info.Actions or {}
		table.insert(info.Actions, actionName)
	end
	for actionName, keyCode in pairs(childInfo.Keybinds or {}) do
		info.Keybinds = info.Keybinds or {}
		info.Keybinds[actionName] = keyCode
	end
	for actionName, binding in pairs(childInfo.InputBindings or {}) do
		info.InputBindings = info.InputBindings or {}
		info.InputBindings[actionName] = binding
	end
	for stateName, spec in pairs(childInfo.StateValues or {}) do
		info.StateValues[stateName] = spec
	end
	for actionName, enabled in pairs(childInfo.PowerActions or {}) do
		info.PowerActions = info.PowerActions or {}
		info.PowerActions[actionName] = enabled
	end
	for _, interaction in ipairs(childInfo.ClickInteractions or {}) do
		info.ClickInteractions = info.ClickInteractions or {}
		table.insert(info.ClickInteractions, interaction)
	end
	return info
end

function Lighting.create(context)
	local partAccess = PartAccess.new(context.CollectionService, context.VehicleModel)
	local childContext = table.clone(context)
	childContext.TaggedInstances = function(tagName)
		return partAccess:taggedInstances(tagName)
	end
	childContext.ResolveBasePart = function(inst)
		return PartAccess.resolveBasePart(inst)
	end
	childContext.ResolveRootPart = function(inst)
		return PartAccess.resolveRootPart(inst)
	end
	local self = setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = childContext.TaggedInstances,
		ResolveBasePart = childContext.ResolveBasePart,
		ResolveRootPart = childContext.ResolveRootPart,
		Config = LightingConfig,
		Tags = LightingTags,
		Lights = {
			DRL = {},
			Low = {},
			High = {},
			Fog = {},
			Brake = {},
			Reverse = {},
			LicensePlate = {},
			PuddleLeft = {},
			PuddleRight = {},
			Roof = {},
			SideMarkerLeft = {},
			SideMarkerRight = {},
			SignalLeft = {},
			SignalRight = {},
			EmergencyRed = {},
			EmergencyBlue = {},
			EmergencyWhite = {},
			EmergencyAmber = {},
		},
		Reflectors = {
			Low = {},
			High = {},
			Fog = {},
			Brake = {},
			Reverse = {},
			SignalLeft = {},
			SignalRight = {},
		},
		InteriorLights = {
			Dome = {},
			Welcome = {},
		},
		EmergencyGroups = {},
		EmergencyThemeCount = 0,
		EmergencyStep = 0,
		IndicatorBlinkPhase = false,
		EmergencyBlinkPhase = false,
		IndicatorElapsed = 0,
		EmergencyElapsed = 0,
		Children = {},
	}, Lighting)
	table.insert(self.Children, AmbientLighting.create(childContext))
	return self
end

function Lighting:getPartColor(part, fallback)
	local r = part:GetAttribute(self.Tags.Optional.ColorR)
	local g = part:GetAttribute(self.Tags.Optional.ColorG)
	local b = part:GetAttribute(self.Tags.Optional.ColorB)
	if typeof(r) == "number" and typeof(g) == "number" and typeof(b) == "number" then
		return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
	end
	return fallback
end

function Lighting:ensureSpotlight(part, profile)
	local attachment = part:FindFirstChild(self.Tags.Optional.LightAttachment)
	if not attachment or not attachment:IsA("Attachment") then
		attachment = Instance.new("Attachment")
		attachment.Name = self.Tags.Optional.LightAttachment
		attachment.Parent = part
	end
	local spot = attachment:FindFirstChild(self.Tags.Optional.SpotLightName)
	if not spot or not spot:IsA("SpotLight") then
		if spot then spot:Destroy() end
		spot = Instance.new("SpotLight")
		spot.Name = self.Tags.Optional.SpotLightName
		spot.Parent = attachment
	end
	spot.Brightness = tonumber(part:GetAttribute(self.Tags.Optional.BrightnessAttribute)) or profile.Brightness
	spot.Range = tonumber(part:GetAttribute(self.Tags.Optional.RangeAttribute)) or profile.Range
	spot.Angle = tonumber(part:GetAttribute(self.Tags.Optional.AngleAttribute)) or profile.Angle
	local shadows = part:GetAttribute(self.Tags.Optional.ShadowsAttribute)
	spot.Shadows = (typeof(shadows) == "boolean") and shadows or profile.Shadows
	spot.Color = self:getPartColor(part, profile.Color)
	spot.Enabled = false
	return spot
end

function Lighting:ensurePointLight(part, profile)
	local attachment = part:FindFirstChild(self.Tags.Optional.InteriorLightAttachment)
	if not attachment or not attachment:IsA("Attachment") then
		attachment = Instance.new("Attachment")
		attachment.Name = self.Tags.Optional.InteriorLightAttachment
		attachment.Parent = part
	end
	local point = attachment:FindFirstChild(self.Tags.Optional.PointLightName)
	if not point or not point:IsA("PointLight") then
		if point then point:Destroy() end
		point = Instance.new("PointLight")
		point.Name = self.Tags.Optional.PointLightName
		point.Parent = attachment
	end
	point.Brightness = tonumber(part:GetAttribute(self.Tags.Optional.BrightnessAttribute)) or profile.Brightness
	point.Range = tonumber(part:GetAttribute(self.Tags.Optional.RangeAttribute)) or profile.Range
	point.Color = self:getPartColor(part, profile.Color)
	point.Enabled = false
	point.Shadows = false
	return point
end

function Lighting:getRoleDirection(roleName, part)
	local override = part:GetAttribute(self.Tags.Optional.DirectionAttribute)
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

function Lighting:setAttachmentDirection(attachment, worldDirection)
	local localDir = attachment.Parent.CFrame:VectorToObjectSpace(worldDirection.Unit)
	attachment.CFrame = CFrame.lookAt(Vector3.zero, localDir)
end

function Lighting:mapSpotRole(roleName, tagName, profile, directionRole)
	local list = {}
	self:appendSpotRole(list, tagName, profile, directionRole or roleName)
	return list
end

function Lighting:appendSpotRole(list, tagName, profile, directionRole)
	if typeof(tagName) ~= "string" or tagName == "" then
		return
	end
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local spot = self:ensureSpotlight(part, profile)
			local attachment = spot.Parent
			if attachment and attachment:IsA("Attachment") then
				self:setAttachmentDirection(attachment, self:getRoleDirection(directionRole or "Low", part))
			end
			table.insert(list, {
				Spot = spot,
				Part = part,
				Profile = profile,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
			})
		end
	end
end

function Lighting:mapInteriorRole(roleName, tagName, profile)
	local list = {}
	if typeof(tagName) ~= "string" or tagName == "" then
		return list
	end
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local point = self:ensurePointLight(part, profile)
			table.insert(list, {
				Point = point,
				Part = part,
				Profile = profile,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
			})
		end
	end
	return list
end

function Lighting:getReflectorRoleColor(roleName)
	local reflectorCfg = self.Config.Reflectors or {}
	if roleName == "Low" then
		return reflectorCfg.LowColor or self.Config.Lights.Low.Color
	elseif roleName == "High" then
		return reflectorCfg.HighColor or self.Config.Lights.High.Color
	elseif roleName == "Fog" then
		return reflectorCfg.FogColor or self.Config.Lights.Fog.Color
	elseif roleName == "Brake" then
		return reflectorCfg.BrakeColor or self.Config.Lights.Brake.Color
	elseif roleName == "Reverse" then
		return reflectorCfg.ReverseColor or self.Config.Lights.Reverse.Color
	end
	return reflectorCfg.SignalColor or self.Config.Lights.Signal.Color
end

function Lighting:mapReflectorRole(roleName, tagName)
	local list = {}
	local reflectorCfg = self.Config.Reflectors or {}
	if reflectorCfg.Enabled == false or typeof(tagName) ~= "string" or tagName == "" then
		return list
	end
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local entry = {
				Part = part,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
				OnColor = self:getPartColor(part, self:getReflectorRoleColor(roleName)),
			}
			table.insert(list, entry)
			part.Material = reflectorCfg.Material or part.Material
			local reflectanceValue = tonumber(part:GetAttribute(self.Tags.Optional.Reflectance))
			if reflectanceValue == nil then
				reflectanceValue = tonumber(reflectorCfg.Reflectance)
			end
			if reflectanceValue == nil then
				reflectanceValue = tonumber(part.Reflectance) or 0
			end
			part.Reflectance = math.clamp(reflectanceValue, 0, 1)
			if reflectorCfg.UseRoleColors ~= false then
				part.Color = entry.OnColor or part.Color
			end
		end
	end
	return list
end

function Lighting:setLightsEnabled(lightList, enabled)
	for _, entry in ipairs(lightList or {}) do
		local spot = entry.Spot
		local part = entry.Part
		local profile = entry.Profile
		if spot and spot.Parent then
			spot.Enabled = enabled
		end
		if part and part.Parent then
			local glowOn = part:GetAttribute(self.Tags.Optional.GlowEnabled)
			if glowOn == nil then glowOn = true end
			if enabled and glowOn then
				part.Material = Enum.Material.Neon
				part.Color = self:getPartColor(part, profile.Color)
			else
				part.Material = entry.OrigMaterial
				part.Color = entry.OrigColor
			end
		end
	end
end

function Lighting:setInteriorLightsEnabled(lightList, enabled)
	for _, entry in ipairs(lightList or {}) do
		local point = entry.Point
		local part = entry.Part
		local profile = entry.Profile
		if point and point.Parent then
			point.Enabled = enabled
		end
		if part and part.Parent then
			local glowOn = part:GetAttribute(self.Tags.Optional.GlowEnabled)
			if glowOn == nil then glowOn = true end
			if enabled and glowOn then
				part.Material = Enum.Material.Neon
				part.Color = self:getPartColor(part, profile.Color)
			else
				part.Material = entry.OrigMaterial
				part.Color = entry.OrigColor
			end
		end
	end
end

function Lighting:setEmergencyThemeLightsEnabled(enabled)
	for _, group in pairs(self.EmergencyGroups) do
		local palette = defaultPalette(self.Config, group.Theme)
		local count = math.max(1, #palette)
		for _, entry in ipairs(group.Entries) do
			local color = palette[((self.EmergencyStep + (entry.Offset or 0)) % count) + 1]
			if entry.Spot and entry.Spot.Parent then
				entry.Spot.Color = color
				entry.Spot.Enabled = enabled
			end
			if entry.Part and entry.Part.Parent then
				local glowOn = entry.Part:GetAttribute(self.Tags.Optional.GlowEnabled)
				if glowOn == nil then glowOn = true end
				if enabled and glowOn then
					entry.Part.Material = Enum.Material.Neon
					entry.Part.Color = color
				else
					entry.Part.Material = entry.OrigMaterial
					entry.Part.Color = entry.OrigColor
				end
			end
		end
	end
end

function Lighting:countTagged(tagName)
	if typeof(tagName) ~= "string" or tagName == "" then
		return 0
	end
	return #self.TaggedInstances(tagName)
end

function Lighting:resolveEmergencySirenType()
	local policeCount =
		self:countTagged(self.Tags.Emergency.LightEmergencyPolice)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyPoliceFront)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyPoliceSide)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyPoliceSideLeft)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyPoliceSideRight)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyPoliceRear)
	local ambulanceCount =
		self:countTagged(self.Tags.Emergency.LightEmergencyAmbulance)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyAmbulanceFront)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyAmbulanceSide)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyAmbulanceSideLeft)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyAmbulanceSideRight)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyAmbulanceRear)
	local firetruckCount =
		self:countTagged(self.Tags.Emergency.LightEmergencyFiretruck)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyFiretruckFront)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyFiretruckSide)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyFiretruckSideLeft)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyFiretruckSideRight)
		+ self:countTagged(self.Tags.Emergency.LightEmergencyFiretruckRear)
	if policeCount >= ambulanceCount and policeCount >= firetruckCount and policeCount > 0 then
		return "Police"
	end
	if ambulanceCount >= firetruckCount and ambulanceCount > 0 then
		return "Ambulance"
	end
	if firetruckCount > 0 then
		return "Firetruck"
	end
	return "Police"
end

function Lighting:mapEmergencyTheme(themeName, zoneName, tagName, append)
	Emergency.map(self, themeName, zoneName, tagName, append)
end

function Lighting:setup()
	for _, child in ipairs(self.Children) do
		if child.setup then
			child:setup()
		end
	end
	Exterior.setup(self)
	Interior.setup(self)
	Emergency.setup(self)
	self:applyVisuals()
end

function Lighting:applyVisuals()
	Exterior.apply(self)
	Emergency.apply(self)
	Interior.apply(self)
	for _, child in ipairs(self.Children) do
		if child.applyVisuals then
			child:applyVisuals()
		end
	end
end

function Lighting:update(dt)
	local blinking = self.State.Hazard.Value or self.State.SignalLeft.Value or self.State.SignalRight.Value
	if blinking then
		self.IndicatorElapsed = self.IndicatorElapsed + (tonumber(dt) or 0)
		local flashRate = math.max(0.05, tonumber(self.Config.Shared.IndicatorFlashRate) or 0.32)
		if self.IndicatorElapsed >= flashRate then
			self.IndicatorElapsed = 0
			self.IndicatorBlinkPhase = not self.IndicatorBlinkPhase
			self.State.IndicatorPulse.Value = not self.State.IndicatorPulse.Value
			self:applyVisuals()
		end
	elseif self.IndicatorBlinkPhase then
		self.IndicatorBlinkPhase = false
		self.IndicatorElapsed = 0
		self:applyVisuals()
	end

	local emergencyCfg = self.Config.Emergency or {}
	if (emergencyCfg.Enabled ~= false) and self.State.EmergencyOn.Value then
		self.EmergencyElapsed = self.EmergencyElapsed + (tonumber(dt) or 0)
		local flashRate = math.max(0.05, tonumber(emergencyCfg.FlashRate) or 0.12)
		if self.EmergencyElapsed >= flashRate then
			self.EmergencyElapsed = 0
			self.EmergencyBlinkPhase = not self.EmergencyBlinkPhase
			self.EmergencyStep += 1
			self:applyVisuals()
		end
	elseif self.EmergencyBlinkPhase then
		self.EmergencyBlinkPhase = false
		self.EmergencyElapsed = 0
		self:applyVisuals()
	end

	for _, child in ipairs(self.Children) do
		if child.update then
			child:update(dt)
		end
	end
end

function Lighting:forceClosed()
	for _, child in ipairs(self.Children) do
		if child.forceClosed then
			child:forceClosed()
		end
	end
	self.IndicatorBlinkPhase = false
	self.EmergencyBlinkPhase = false
	self.IndicatorElapsed = 0
	self.EmergencyElapsed = 0
	Exterior.apply(self)
	Emergency.apply(self)
	Interior.apply(self)
end

return Lighting
