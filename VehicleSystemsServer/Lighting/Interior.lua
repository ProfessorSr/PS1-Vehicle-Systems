local Interior = {}

function Interior.setup(self)
	self.InteriorLights.Dome = self:mapInteriorRole("Dome", self.Tags.Interior.Dome, self.Config.InteriorLights.Dome)
	self.InteriorLights.Welcome = self:mapInteriorRole("Welcome", self.Tags.Interior.Welcome, self.Config.InteriorLights.Welcome or self.Config.InteriorLights.Dome)
	for stateName, tagKey in pairs(self.Config.InteriorLights.DoorStateTags or {}) do
		local tagName = self.Tags.Interior[tagKey]
		if tagName then
			self.InteriorLights[stateName] = self:mapInteriorRole(stateName, tagName, self.Config.InteriorLights.Door)
		end
	end
end

function Interior.apply(self)
	local state = self.State
	local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
	local anyEntryOpen = false
	for _, stateName in ipairs(self.Config.InteriorLights.EntryOpenStates or {}) do
		local value = state[stateName]
		if value and value.Value == true then
			anyEntryOpen = true
			break
		end
	end

	local domeEnabled = self.Config.InteriorLights.DomeEnabled ~= false
	self:setInteriorLightsEnabled(self.InteriorLights.Dome, domeEnabled and anyEntryOpen)
	local welcomeEnabled = self.Config.InteriorLights.WelcomeEnabled ~= false
	self:setInteriorLightsEnabled(self.InteriorLights.Welcome, welcomeEnabled and anyEntryOpen)
	for stateName, _ in pairs(self.Config.InteriorLights.DoorStateTags or {}) do
		local stateValue = state[stateName]
		self:setInteriorLightsEnabled(self.InteriorLights[stateName], hasPower and stateValue and stateValue.Value == true)
	end
end

return Interior
