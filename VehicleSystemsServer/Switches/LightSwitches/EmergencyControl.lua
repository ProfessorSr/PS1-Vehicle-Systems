local EmergencyControl = {}

function EmergencyControl.getPluginInfo(config, tags)
	local powerActions = {}
	if config.EmergencyControl.RequirePower == true then
		powerActions.ToggleEmergency = true
	end
	return {
		Actions = {"ToggleEmergency"},
		Keybinds = {
			ToggleEmergency = config.Keybinds.ToggleEmergency,
		},
		StateValues = {
			EmergencyOn = config.StateValues.EmergencyOn,
		},
		PowerActions = powerActions,
		ClickInteractions = {
			{
				Role = "Emergency",
				Tag = tags.Click.Emergency,
				Action = "ToggleEmergency",
			},
		},
	}
end

function EmergencyControl.setup(self)
	self.EmergencyControlItems = self:setupControlAssembly(
		self.Tags.EmergencyControl.Root,
		self.Tags.EmergencyControl.Part,
		"PS1_EmergencyControlMotor",
		"PS1_EmergencyControlWeld",
		self.Tags.Optional.PivotAttachment
	)
	if self.State.EmergencyOn then
		self.State.EmergencyOn.Value = false
	end
end

function EmergencyControl.apply(self)
	self:applyBinaryItems(
		self.EmergencyControlItems,
		self.State.EmergencyOn and self.State.EmergencyOn.Value == true or false,
		self.Config.EmergencyControl.OffAngle,
		self.Config.EmergencyControl.OnAngle,
		self.Tags.Optional.EmergencyOffAngleAttribute,
		self.Tags.Optional.EmergencyOnAngleAttribute,
		self.Tags.Optional.EmergencyAxisAttribute,
		self.Config.EmergencyControl.Axis
	)
end

function EmergencyControl.forceClosed(self)
	if self.State.EmergencyOn then
		self.State.EmergencyOn.Value = false
	end
end

function EmergencyControl.handleAction(self, action)
	if action == "ToggleEmergency" then
		if self.State.EmergencyOn then
			self.State.EmergencyOn.Value = not self.State.EmergencyOn.Value
		end
		return true
	end
	return false
end

return EmergencyControl
