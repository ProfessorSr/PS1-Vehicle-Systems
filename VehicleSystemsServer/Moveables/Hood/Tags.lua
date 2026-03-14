local Tags = {}

Tags.Name = "Hood"
Tags.Role = "Hood"
Tags.Action = "ToggleHood"

Tags.Required = {
	Root = "PS1_Hood_Root",
	Part = "PS1_Hood_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	ClickInteraction = "PS1_Click_Hood",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
}

Tags.Instructions = {
	"Tag the main hood part with PS1_Hood_Root. This is the part the plugin treats as the hinge-driving root.",
	"Tag any additional hood pieces with PS1_Hood_Part. These pieces are welded to the root so the full hood assembly moves as one unit.",
	"Add an attachment named PS1_HingePivot to the hood root exactly where you want the hinge pivot to be. The plugin uses this attachment's position and axis to place the hinge.",
	"Place the PS1_HingePivot attachment carefully. If it is offset or rotated wrong, the hood will open from the wrong location or on the wrong axis.",
	"Optional: tag a clickable part with PS1_Click_Hood if you want click/prompt interaction to toggle the hood.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque attributes on the hood root to override the plugin defaults for this vehicle.",
	"If no PS1_HingePivot attachment is present, the plugin falls back to the root part position and UpVector, which is only a safe fallback and not the preferred setup.",
}

return Tags
