local Tags = {}

Tags.Name = "Spoiler"
Tags.Role = "Spoiler"
Tags.Action = "ToggleSpoiler"

Tags.Required = {
	Root = "PS1_Spoiler_Root",
	Part = "PS1_Spoiler_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	ClickInteraction = "PS1_Click_Spoiler",
}

return Tags
