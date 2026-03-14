local Tags = {}

Tags.Name = "Gauges"

Tags.Roles = {
	Speed = {
		Root = "PS1_GaugeSpeed_Root",
		Part = "PS1_GaugeSpeed_Part",
	},
	RPM = {
		Root = "PS1_GaugeRPM_Root",
		Part = "PS1_GaugeRPM_Part",
	},
	Fuel = {
		Root = "PS1_GaugeFuel_Root",
		Part = "PS1_GaugeFuel_Part",
	},
	Temp = {
		Root = "PS1_GaugeTemp_Root",
		Part = "PS1_GaugeTemp_Part",
	},
}

Tags.Optional = {
	MinAngleAttribute = "PS1_GaugeMinAngle",
	MaxAngleAttribute = "PS1_GaugeMaxAngle",
	MaxValueAttribute = "PS1_GaugeMaxValue",
	SmoothingAttribute = "PS1_GaugeSmoothing",
	UseCurrentZeroAttribute = "PS1_GaugeUseCurrentZero",
	ZeroOffsetAttribute = "PS1_GaugeZeroOffset",
	AngularSpeedAttribute = "PS1_GaugeSpeed",
	ServoTorqueAttribute = "PS1_GaugeTorque",
	HingePivotAttachment = "PS1_HingePivot",
}

Tags.Instructions = {
	"Tag the main moving needle part as the role Root. This part becomes the controlled needle root for that gauge.",
	"Tag any additional needle pieces as the role Part. Those pieces are welded to the root so the whole needle assembly moves together.",
	"Place the hinge attachment exactly where the needle should rotate from. The attachment location and axis define the actual pivot behavior.",
	"Use only the PS1 gauge tags for this completed plugin. The gauge role tags are owned here now.",
	"The HUD is still created in script. These tags only apply to the 3D gauge needles in the vehicle model.",
}

return Tags
