local Tags = {}

Tags.Name = "ConvertibleTop"
Tags.Role = "ConvertibleTop"
Tags.Action = "ToggleConvertibleTop"

Tags.Required = {
	Root = "PS1_ConvertibleTop_Root",
	Part = "PS1_ConvertibleTop_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	ClickInteraction = "PS1_Click_ConvertibleTop",
}

return Tags
