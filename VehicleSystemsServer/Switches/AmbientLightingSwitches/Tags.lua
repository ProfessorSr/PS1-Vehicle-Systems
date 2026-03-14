local Tags = {}

Tags.Name = "AmbientLightingSwitches"

Tags.Required = {
	Root = "PS1_AmbientLightingSwitch_Root",
	Part = "PS1_AmbientLightingSwitch_Part",
}

Tags.Click = {
	Switch = "PS1_Click_AmbientLighting",
}

Tags.Optional = {
	PivotAttachment = "PS1_MotorPivot",
	OffAngleAttribute = "PS1_AmbientOffAngle",
	OnAngleAttribute = "PS1_AmbientOnAngle",
	AxisAttribute = "PS1_AmbientAxis",
}

Tags.Instructions = {
	"Tag the ambient-lighting switch body with PS1_AmbientLightingSwitch_Root and any extra trim pieces that should move with it as PS1_AmbientLightingSwitch_Part. All _Part pieces are welded to the root so the whole switch rotates as one assembly.",
	"Add an attachment named PS1_MotorPivot to the root exactly where you want the switch to rotate. The plugin uses that attachment to place the Motor6D pivot.",
	"Optional: tag a clickable part with PS1_Click_AmbientLighting if you want click interaction to toggle ambient lighting. Keybinds remain the primary interaction path.",
	"Optional: set PS1_AmbientOffAngle, PS1_AmbientOnAngle, or PS1_AmbientAxis on the root to override the default switch motion for a specific vehicle.",
}

return Tags
