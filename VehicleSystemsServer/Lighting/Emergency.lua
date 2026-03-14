local Emergency = {}

local function defaultPalette(config, themeName)
	local cfg = config.EmergencyThemes or {}
	local palette = cfg[themeName]
	if typeof(palette) == "table" and #palette > 0 then
		return palette
	end
	if themeName == "Ambulance" then
		return {Color3.fromRGB(255, 30, 30), Color3.fromRGB(255, 255, 255)}
	elseif themeName == "Firetruck" then
		return {Color3.fromRGB(255, 35, 35), Color3.fromRGB(255, 170, 0), Color3.fromRGB(255, 255, 255)}
	end
	return {Color3.fromRGB(255, 30, 30), Color3.fromRGB(40, 130, 255), Color3.fromRGB(255, 255, 255)}
end

local function directionRole(self, zoneName, part)
	if zoneName == "Rear" then return "SignalRear" end
	if zoneName == "SideLeft" then return "SignalSideLeft" end
	if zoneName == "SideRight" then return "SignalSideRight" end
	if zoneName == "Side" then
		local rel = self.Seat.CFrame:PointToObjectSpace(part.Position)
		return (rel.X >= 0) and "SignalSideRight" or "SignalSideLeft"
	end
	return "SignalFront"
end

function Emergency.map(self, themeName, zoneName, tagName, append)
	local key = string.format("%s_%s", themeName, zoneName)
	if (not append) or self.EmergencyGroups[key] == nil then
		self.EmergencyGroups[key] = {Theme = themeName, Entries = {}, NextOffset = 0}
	end
	local group = self.EmergencyGroups[key]
	if typeof(tagName) ~= "string" or tagName == "" then return end
	local profile = self.Config.Lights.EmergencyRed or self.Config.Lights.Signal
	local palette = defaultPalette(self.Config, themeName)
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local spot = self:ensureSpotlight(part, profile)
			local attachment = spot.Parent
			if attachment and attachment:IsA("Attachment") then
				self:setAttachmentDirection(attachment, self:getRoleDirection(directionRole(self, zoneName, part), part))
			end
			local explicitOffset = tonumber(part:GetAttribute(self.Tags.Optional.EmergencyOffset))
			local offset = (typeof(explicitOffset) == "number") and math.floor(explicitOffset) or (group.NextOffset % math.max(1, #palette))
			group.NextOffset += 1
			table.insert(group.Entries, {
				Spot = spot,
				Part = part,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
				Offset = offset,
			})
			self.EmergencyThemeCount += 1
		end
	end
end

function Emergency.setup(self)
	local tags = self.Tags.Emergency
	self.Lights.EmergencyRed = self:mapSpotRole("EmergencyRed", tags.LightEmergencyRed, self.Config.Lights.EmergencyRed or self.Config.Lights.Signal, "SignalFront")
	self.Lights.EmergencyBlue = self:mapSpotRole("EmergencyBlue", tags.LightEmergencyBlue, self.Config.Lights.EmergencyBlue or self.Config.Lights.Signal, "SignalFront")
	self.Lights.EmergencyWhite = self:mapSpotRole("EmergencyWhite", tags.LightEmergencyWhite, self.Config.Lights.EmergencyWhite or self.Config.Lights.High, "SignalFront")
	self.Lights.EmergencyAmber = self:mapSpotRole("EmergencyAmber", tags.LightEmergencyAmber, self.Config.Lights.EmergencyAmber or self.Config.Lights.Signal, "SignalFront")
	self:appendSpotRole(self.Lights.EmergencyRed, tags.LightEmergencyLeft, self.Config.Lights.EmergencyRed or self.Config.Lights.Signal, "SignalFront")
	self:appendSpotRole(self.Lights.EmergencyBlue, tags.LightEmergencyRight, self.Config.Lights.EmergencyBlue or self.Config.Lights.Signal, "SignalFront")

	self:mapEmergencyTheme("Police", "Front", tags.LightEmergencyPoliceFront)
	self:mapEmergencyTheme("Police", "Side", tags.LightEmergencyPoliceSide)
	self:mapEmergencyTheme("Police", "SideLeft", tags.LightEmergencyPoliceSideLeft)
	self:mapEmergencyTheme("Police", "SideRight", tags.LightEmergencyPoliceSideRight)
	self:mapEmergencyTheme("Police", "Rear", tags.LightEmergencyPoliceRear)
	self:mapEmergencyTheme("Ambulance", "Front", tags.LightEmergencyAmbulanceFront)
	self:mapEmergencyTheme("Ambulance", "Side", tags.LightEmergencyAmbulanceSide)
	self:mapEmergencyTheme("Ambulance", "SideLeft", tags.LightEmergencyAmbulanceSideLeft)
	self:mapEmergencyTheme("Ambulance", "SideRight", tags.LightEmergencyAmbulanceSideRight)
	self:mapEmergencyTheme("Ambulance", "Rear", tags.LightEmergencyAmbulanceRear)
	self:mapEmergencyTheme("Firetruck", "Front", tags.LightEmergencyFiretruckFront)
	self:mapEmergencyTheme("Firetruck", "Side", tags.LightEmergencyFiretruckSide)
	self:mapEmergencyTheme("Firetruck", "SideLeft", tags.LightEmergencyFiretruckSideLeft)
	self:mapEmergencyTheme("Firetruck", "SideRight", tags.LightEmergencyFiretruckSideRight)
	self:mapEmergencyTheme("Firetruck", "Rear", tags.LightEmergencyFiretruckRear)
	self:mapEmergencyTheme("Police", "Front", tags.LightEmergencyPolice, true)
	self:mapEmergencyTheme("Ambulance", "Front", tags.LightEmergencyAmbulance, true)
	self:mapEmergencyTheme("Firetruck", "Front", tags.LightEmergencyFiretruck, true)

	self.State.EmergencySirenType.Value = self:resolveEmergencySirenType()
end

function Emergency.apply(self)
	local state = self.State
	local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
	local emergencyCfg = self.Config.Emergency or {}
	local emergencyHasPower = (emergencyCfg.RequirePower == false) or hasPower
	local emergencyActive = (emergencyCfg.Enabled ~= false) and state.EmergencyOn.Value and emergencyHasPower
	local emergencyAlternate = emergencyCfg.Alternate ~= false

	if self.EmergencyThemeCount > 0 then
		self:setLightsEnabled(self.Lights.EmergencyRed, false)
		self:setLightsEnabled(self.Lights.EmergencyBlue, false)
		self:setLightsEnabled(self.Lights.EmergencyWhite, false)
		self:setLightsEnabled(self.Lights.EmergencyAmber, false)
		self:setEmergencyThemeLightsEnabled(emergencyActive)
	else
		local emergencyRedOn = emergencyActive and (emergencyAlternate and self.EmergencyBlinkPhase or true)
		local emergencyBlueOn = emergencyActive and (emergencyAlternate and (not self.EmergencyBlinkPhase) or true)
		local emergencyWhiteOn = emergencyActive and (emergencyCfg.WhiteStrobe ~= false) and self.EmergencyBlinkPhase
		local emergencyAmberOn = emergencyActive and (emergencyCfg.AmberFlash ~= false) and (emergencyAlternate and (not self.EmergencyBlinkPhase) or self.EmergencyBlinkPhase)
		self:setLightsEnabled(self.Lights.EmergencyRed, emergencyRedOn)
		self:setLightsEnabled(self.Lights.EmergencyBlue, emergencyBlueOn)
		self:setLightsEnabled(self.Lights.EmergencyWhite, emergencyWhiteOn)
		self:setLightsEnabled(self.Lights.EmergencyAmber, emergencyAmberOn)
	end
end

return Emergency
