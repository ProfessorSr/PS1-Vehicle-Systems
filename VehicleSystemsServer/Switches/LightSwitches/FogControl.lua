local FogControl = {}

function FogControl.getPluginInfo(config, tags)
	return {
		Actions = {"ToggleFog"},
		Keybinds = {
			ToggleFog = config.Keybinds.ToggleFog,
		},
		StateValues = {
			Fog = config.StateValues.Fog,
		},
		PowerActions = {
			ToggleFog = true,
		},
		ClickInteractions = {
			{
				Role = "Fog",
				Tag = tags.Click.Fog,
				Action = "ToggleFog",
			},
		},
	}
end

function FogControl.setup(self)
	self.FogControlItems = self:setupControlAssembly(
		self.Tags.FogControl.Root,
		self.Tags.FogControl.Part,
		"PS1_FogControlMotor",
		"PS1_FogControlWeld",
		self.Tags.Optional.PivotAttachment
	)
	if self.State.Fog then
		self.State.Fog.Value = false
	end
end

function FogControl.apply(self)
	self:applyBinaryItems(
		self.FogControlItems,
		self.State.Fog and self.State.Fog.Value == true or false,
		self.Config.FogControl.OffAngle,
		self.Config.FogControl.OnAngle,
		self.Tags.Optional.FogOffAngleAttribute,
		self.Tags.Optional.FogOnAngleAttribute,
		self.Tags.Optional.FogAxisAttribute,
		self.Config.FogControl.Axis
	)
end

function FogControl.forceClosed(self)
	if self.State.Fog then
		self.State.Fog.Value = false
	end
end

function FogControl.handleAction(self, action)
	if action == "ToggleFog" then
		if self.State.Fog then
			self.State.Fog.Value = not self.State.Fog.Value
		end
		return true
	end
	return false
end

return FogControl
