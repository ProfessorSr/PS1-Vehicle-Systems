local Tags = {}

Tags.Name = "Wipers"

Tags.Roles = {
	WiperLeft = {
		Root = "PS1_WiperLeft_Root",
		Part = "PS1_WiperLeft_Part",
	},
	WiperRight = {
		Root = "PS1_WiperRight_Root",
		Part = "PS1_WiperRight_Part",
	},
	RearWiper = {
		Root = "PS1_RearWiper_Root",
		Part = "PS1_RearWiper_Part",
	},
	HeadlightWiperLeft = {
		Root = "PS1_HeadlightWiperLeft_Root",
		Part = "PS1_HeadlightWiperLeft_Part",
	},
	HeadlightWiperRight = {
		Root = "PS1_HeadlightWiperRight_Root",
		Part = "PS1_HeadlightWiperRight_Part",
	},
}

Tags.Actions = {
	ToggleWipers = {
		Label = "Front windshield wipers",
		ClickInteraction = "PS1_Click_Wipers",
	},
	ToggleRearWiper = {
		Label = "Rear window wiper",
		ClickInteraction = "PS1_Click_RearWiper",
	},
	ToggleHeadlightWipers = {
		Label = "Headlight wipers",
		ClickInteraction = "PS1_Click_HeadlightWipers",
	},
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	MinAngleAttribute = "PS1_WiperMinAngle",
	MaxAngleAttribute = "PS1_WiperMaxAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
}

Tags.Instructions = {
	"Tag the main left wiper part with PS1_WiperLeft_Root and any extra left wiper pieces with PS1_WiperLeft_Part. The extra pieces are welded to the root so the left wiper moves as one unit.",
	"Tag the main right wiper part with PS1_WiperRight_Root and any extra right wiper pieces with PS1_WiperRight_Part. The extra pieces are welded to the root so the right wiper moves as one unit.",
	"Tag the rear window wiper root with PS1_RearWiper_Root and any extra rear-wiper pieces with PS1_RearWiper_Part. Those extra pieces are welded to the rear wiper root so the rear assembly moves as one unit.",
	"Tag the left headlight wiper root with PS1_HeadlightWiperLeft_Root and the right headlight wiper root with PS1_HeadlightWiperRight_Root. Any extra pieces for each side use the matching _Part tag so each headlight wiper stays welded to its own root.",
	"Add an attachment named PS1_HingePivot to each wiper root exactly where you want that wiper hinge pivot to be. The plugin uses this attachment's position and axis to place the hinge.",
	"Place each PS1_HingePivot attachment carefully. If it is offset or rotated wrong, the wiper will rotate from the wrong location or on the wrong axis.",
	"Optional: tag a clickable part with PS1_Click_Wipers if you want click/prompt interaction to toggle the paired front windshield wipers together.",
	"Optional: tag a clickable part with PS1_Click_RearWiper if you want click/prompt interaction to toggle the rear window wiper by itself.",
	"Optional: tag a clickable part with PS1_Click_HeadlightWipers if you want click/prompt interaction to toggle both headlight wipers together.",
	"Optional: set PS1_WiperMinAngle or PS1_WiperMaxAngle on a wiper root to override parked and swept angles for that specific wiper.",
	"Optional: set PS1_OpenSpeed or PS1_OpenTorque on a wiper root to override servo motion for that specific wiper.",
	"Rain sensing belongs to this plugin. If you enable it in Config.lua, the front wiper group can react to a shared RainDetected state or vehicle attribute without requiring a separate rain-sensing plugin.",
}

return Tags
