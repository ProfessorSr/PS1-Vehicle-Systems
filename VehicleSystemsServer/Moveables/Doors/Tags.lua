local Tags = {}

Tags.Name = "Doors"
Tags.LockAction = "ToggleDoorLock"

Tags.Roles = {
	DoorFL = {
		Root = "PS1_DoorFL_Root",
		Part = "PS1_DoorFL_Part",
		Click = "PS1_Click_DoorFL",
	},
	DoorFR = {
		Root = "PS1_DoorFR_Root",
		Part = "PS1_DoorFR_Part",
		Click = "PS1_Click_DoorFR",
	},
	DoorRL = {
		Root = "PS1_DoorRL_Root",
		Part = "PS1_DoorRL_Part",
		Click = "PS1_Click_DoorRL",
	},
	DoorRR = {
		Root = "PS1_DoorRR_Root",
		Part = "PS1_DoorRR_Part",
		Click = "PS1_Click_DoorRR",
	},
	DoorSL = {
		Root = "PS1_DoorSL_Root",
		Part = "PS1_DoorSL_Part",
		Click = "PS1_Click_DoorSL",
	},
	DoorSR = {
		Root = "PS1_DoorSR_Root",
		Part = "PS1_DoorSR_Part",
		Click = "PS1_Click_DoorSR",
	},
	GasDoor = {
		Root = "PS1_GasDoor_Root",
		Part = "PS1_GasDoor_Part",
		Click = "PS1_Click_GasDoor",
	},
}

Tags.Optional = {
	HingePivotAttachment = "PS1_HingePivot",
	SlideFrameAttachment = "PS1_SlideFrame",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	SlideDistanceAttribute = "PS1_OpenDistance",
	SlideAngleDegAttribute = "PS1_OpenAngleDeg",
	SlideAngleAxisAttribute = "PS1_OpenAngleAxis",
	SlideTweenTimeAttribute = "PS1_TweenTime",
}

Tags.Instructions = {
	"Tag the main door shell with the matching PS1_Door*_Root tag. The root is the part the plugin rotates or slides directly.",
	"Tag any extra door pieces with the matching PS1_Door*_Part tag. These extra pieces are welded to the root so the full door assembly moves together.",
	"For hinged doors, add an attachment named PS1_HingePivot to the door root exactly where you want the hinge pivot to be. That attachment position and axis define where and how the door rotates.",
	"For sliding doors, add an attachment named PS1_SlideFrame to the door frame or supporting body part. The sliding door motor uses that attachment to determine slide direction and anchor space.",
	"Optional: tag a clickable part with the matching PS1_Click_Door* tag if you want mouse/proximity interaction for that specific door.",
	"For the fuel door, use PS1_GasDoor_Root and PS1_GasDoor_Part exactly the same way. It is owned by the Doors plugin now and uses the same hinge setup rules.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque on hinged door roots to override the plugin config for that one door.",
	"Optional: set PS1_OpenDistance, PS1_OpenAngleDeg, PS1_OpenAngleAxis, or PS1_TweenTime on sliding door roots to override the plugin config for that one door.",
}

return Tags
