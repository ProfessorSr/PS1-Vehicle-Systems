local Tags = {}

Tags.Name = "TonneauCover"
Tags.Role = "TonneauCover"
Tags.Action = "ToggleTonneauCover"

Tags.Required = {
	-- Tag the main moving tonneau piece with this root tag.
	-- The hinge is created on this root part.
	Root = "PS1_TonneauCover_Root",
	-- Tag any extra cover pieces with this part tag.
	-- They are welded to the root so the full cover moves together.
	Part = "PS1_TonneauCover_Part",
}

Tags.Optional = {
	-- Put this attachment exactly where the hinge should pivot.
	HingePivotAttachment = "PS1_HingePivot",
	-- Per-part overrides for motion values.
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	-- Optional click/prompt interaction tag.
	ClickInteraction = "PS1_Click_TonneauCover",
}

Tags.Instructions = {
	"Tag the main bed-cover piece with PS1_TonneauCover_Root. This is the part the plugin hinges open and closed.",
	"Tag any extra cover pieces with PS1_TonneauCover_Part. Those parts are welded to the root so the full tonneau assembly moves together.",
	"Add an attachment named PS1_HingePivot exactly where you want the tonneau hinge to be. The plugin uses that attachment's position and axis to place the hinge.",
	"Optional: tag a clickable part with PS1_Click_TonneauCover if you want click/prompt interaction in addition to the keybind.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque on the root part to override the default config for that specific tonneau cover.",
}

return Tags
