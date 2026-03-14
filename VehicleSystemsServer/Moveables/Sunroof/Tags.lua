local Tags = {}

Tags.Name = "Sunroof"

Tags.Role = "Sunroof"
Tags.Action = "ToggleSunroof"

Tags.Required = {
	Root = "PS1_Sunroof_Root",
	Part = "PS1_Sunroof_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	ClickInteraction = "PS1_Click_Sunroof",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
}

Tags.Instructions = {
	"Tag the main sunroof panel as PS1_Sunroof_Root and any extra pieces that should move with it as PS1_Sunroof_Part. All _Part pieces are welded to the root so the sunroof moves as one assembly.",
	"Add an attachment named PS1_HingePivot exactly where you want the sunroof to pivot from. The plugin uses that attachment to build the hinge location and axis.",
	"Optional: tag a clickable part with PS1_Click_Sunroof if you want click interaction. The keybind remains the primary interaction path.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque on the root to override the config for a specific vehicle.",
}

return Tags
