local Exterior = {}

function Exterior.setup(self)
	local tags = self.Tags.Exterior
	self.Lights.DRL = self:mapSpotRole("DRL", tags.LightDRL, self.Config.Lights.DRL)
	self.Lights.Low = self:mapSpotRole("Low", tags.LightLow, self.Config.Lights.Low)
	self.Lights.High = self:mapSpotRole("High", tags.LightHigh, self.Config.Lights.High)
	self.Lights.Fog = self:mapSpotRole("Fog", tags.LightFog, self.Config.Lights.Fog)
	self.Lights.Brake = self:mapSpotRole("Brake", tags.LightBrake, self.Config.Lights.Brake)
	self.Lights.Reverse = self:mapSpotRole("Reverse", tags.LightReverse, self.Config.Lights.Reverse)
	self.Lights.LicensePlate = self:mapSpotRole("LicensePlate", tags.LightLicensePlate, self.Config.Lights.LicensePlate)
	self.Lights.PuddleLeft = self:mapSpotRole("PuddleLeft", tags.LightPuddleLeft, self.Config.Lights.Puddle, "DOWN")
	self.Lights.PuddleRight = self:mapSpotRole("PuddleRight", tags.LightPuddleRight, self.Config.Lights.Puddle, "DOWN")
	self.Lights.Roof = self:mapSpotRole("Roof", tags.LightRoof, self.Config.Lights.Roof)
	self.Lights.SideMarkerLeft = self:mapSpotRole("SideMarkerLeft", tags.LightSideMarkerLeft, self.Config.Lights.SideMarker, "SignalSideLeft")
	self.Lights.SideMarkerRight = self:mapSpotRole("SideMarkerRight", tags.LightSideMarkerRight, self.Config.Lights.SideMarker, "SignalSideRight")
	self.Lights.SignalLeft = self:mapSpotRole("SignalLeft", tags.LightSignalLeft, self.Config.Lights.Signal, "SignalFront")
	self.Lights.SignalRight = self:mapSpotRole("SignalRight", tags.LightSignalRight, self.Config.Lights.Signal, "SignalFront")
	self:appendSpotRole(self.Lights.SignalLeft, tags.LightSignalLeftFront, self.Config.Lights.Signal, "SignalFront")
	self:appendSpotRole(self.Lights.SignalRight, tags.LightSignalRightFront, self.Config.Lights.Signal, "SignalFront")
	self:appendSpotRole(self.Lights.SignalLeft, tags.LightSignalLeftRear, self.Config.Lights.Signal, "SignalRear")
	self:appendSpotRole(self.Lights.SignalRight, tags.LightSignalRightRear, self.Config.Lights.Signal, "SignalRear")
	self:appendSpotRole(self.Lights.SignalLeft, tags.LightSignalLeftSide, self.Config.Lights.Signal, "SignalSideLeft")
	self:appendSpotRole(self.Lights.SignalRight, tags.LightSignalRightSide, self.Config.Lights.Signal, "SignalSideRight")

	self.Reflectors.Low = self:mapReflectorRole("Low", self.Tags.Reflectors.Low)
	self.Reflectors.High = self:mapReflectorRole("High", self.Tags.Reflectors.High)
	self.Reflectors.Fog = self:mapReflectorRole("Fog", self.Tags.Reflectors.Fog)
	self.Reflectors.Brake = self:mapReflectorRole("Brake", self.Tags.Reflectors.Brake)
	self.Reflectors.Reverse = self:mapReflectorRole("Reverse", self.Tags.Reflectors.Reverse)
	self.Reflectors.SignalLeft = self:mapReflectorRole("SignalLeft", self.Tags.Reflectors.SignalLeft)
	self.Reflectors.SignalRight = self:mapReflectorRole("SignalRight", self.Tags.Reflectors.SignalRight)
end

function Exterior.apply(self)
	local state = self.State
	local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
	local mode = math.clamp(tonumber(state.HeadlightMode.Value) or 0, 0, 3)
	local flashHigh = state.HighBeamFlash and state.HighBeamFlash.Value == true or false
	local drlOn = self.Config.Shared.DRLOnWithPower ~= false and hasPower
	-- Until parking lamps are split into their own tagged output path, parking reuses
	-- the low-beam lamp set so the switch still produces a visible result.
	local lowOn = hasPower and mode >= 1
	if self.Config.Shared.LowBeamsFollowRunning == true then
		lowOn = lowOn or state.Running.Value
	end
	local highOn = hasPower and (mode >= 3 or flashHigh)

	self:setLightsEnabled(self.Lights.DRL, drlOn)
	self:setLightsEnabled(self.Lights.Low, lowOn and not highOn)
	self:setLightsEnabled(self.Lights.High, highOn)
	self:setLightsEnabled(self.Lights.Fog, hasPower and state.Fog.Value)
	self:setLightsEnabled(self.Lights.Brake, hasPower and state.Brake.Value)
	self:setLightsEnabled(self.Lights.Reverse, hasPower and state.Reverse.Value)
	self:setLightsEnabled(self.Lights.LicensePlate, hasPower and mode >= 1)
	self:setLightsEnabled(self.Lights.PuddleLeft, (state.DoorFL and state.DoorFL.Value) or (state.DoorRL and state.DoorRL.Value))
	self:setLightsEnabled(self.Lights.PuddleRight, (state.DoorFR and state.DoorFR.Value) or (state.DoorRR and state.DoorRR.Value))
	self:setLightsEnabled(self.Lights.Roof, hasPower and mode >= 1)
	self:setLightsEnabled(self.Lights.SideMarkerLeft, hasPower and mode >= 1)
	self:setLightsEnabled(self.Lights.SideMarkerRight, hasPower and mode >= 1)

	local leftOn = state.Hazard.Value or state.SignalLeft.Value
	local rightOn = state.Hazard.Value or state.SignalRight.Value
	self:setLightsEnabled(self.Lights.SignalLeft, hasPower and leftOn and self.IndicatorBlinkPhase)
	self:setLightsEnabled(self.Lights.SignalRight, hasPower and rightOn and self.IndicatorBlinkPhase)
end

return Exterior
