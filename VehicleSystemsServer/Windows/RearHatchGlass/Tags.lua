local Tags = {}

Tags.Name = "RearHatchGlass"
Tags.Role = "RearHatchGlass"
Tags.Action = "ToggleRearHatchGlass"

Tags.Required = {
	Root = "PS1_RearHatchGlass_Root",
	Part = "PS1_RearHatchGlass_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	ClickInteraction = "PS1_Click_RearHatchGlass",
}

return Tags
