local Tags = {}

Tags.Name = "Popups"
Tags.Action = "TogglePopups"

Tags.Roles = {
	PopupLeft = {
		Root = "PS1_PopupLeft_Root",
		Part = "PS1_PopupLeft_Part",
	},
	PopupRight = {
		Root = "PS1_PopupRight_Root",
		Part = "PS1_PopupRight_Part",
	},
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	ClickInteraction = "PS1_Click_Popups",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
}

Tags.Instructions = {
	"Tag the main left popup part with PS1_PopupLeft_Root and any extra left popup pieces with PS1_PopupLeft_Part. The extra pieces are welded to the root so the left popup moves as one unit.",
	"Tag the main right popup part with PS1_PopupRight_Root and any extra right popup pieces with PS1_PopupRight_Part. The extra pieces are welded to the root so the right popup moves as one unit.",
	"Add an attachment named PS1_HingePivot to each popup root exactly where you want that popup hinge pivot to be. The plugin uses this attachment's position and axis to place the hinge.",
	"Place each PS1_HingePivot attachment carefully. If it is offset or rotated wrong, the popup will rotate from the wrong location or on the wrong axis.",
	"Optional: tag a clickable part with PS1_Click_Popups if you want click/prompt interaction to toggle both popups together.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque attributes on popup roots to override the plugin defaults for this vehicle.",
}

return Tags
