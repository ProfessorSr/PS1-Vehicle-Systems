local Tags = {}

Tags.Name = "TowHitch"
Tags.Role = "TowHitch"

Tags.Required = {
	Root = "PS1_TowHitch_Root",
	Part = "PS1_TowHitch_Part",
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	ClickInteraction = "PS1_Click_TowHitch",
}

Tags.Instructions = {
	"Tag the main hitch part as Root and any attached decorative pieces as Part.",
	"All Part pieces are welded to the Root so the hitch moves as one assembly.",
	"Place PS1_HingePivot exactly where you want the hitch to rotate.",
}

return Tags
