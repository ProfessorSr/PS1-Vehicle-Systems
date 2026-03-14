local Tags = {}

Tags.Name = "ChassisBuilder"

Tags.Required = {
	Chassis = "PS1-Chassis",
}

Tags.Corners = {"FL", "FR", "RL", "RR"}

Tags.Roles = {
	TireRoot = "PS1-TireRoot-<corner>",
	TirePart = "PS1-TirePart-<corner>",
	WheelRoot = "PS1-WheelRoot-<corner>",
	WheelPart = "PS1-WheelPart-<corner>",
	Hub = "PS1-Hub-<corner>",
	BallJointUpper = "PS1-BallJointUpper-<corner>",
	BallJointLower = "PS1-BallJointLower-<corner>",
	BallJointTieRod = "PS1-BallJointTieRod-<corner>",
	Knuckle = "PS1-Knuckle-<corner>",
	UpperArm = "PS1-UpperArm-<corner>",
	LowerArm = "PS1-LowerArm-<corner>",
	Spring = "PS1-Spring-<corner>",
	BushingUpper = "PS1-BushingUpper-<corner>",
	BushingLower = "PS1-BushingLower-<corner>",
	TieRod = "PS1-TieRod-<corner>",
}

Tags.Expanded = {
	TireRootFL = "PS1-TireRoot-FL",
	TireRootFR = "PS1-TireRoot-FR",
	TireRootRL = "PS1-TireRoot-RL",
	TireRootRR = "PS1-TireRoot-RR",

	TirePartFL = "PS1-TirePart-FL",
	TirePartFR = "PS1-TirePart-FR",
	TirePartRL = "PS1-TirePart-RL",
	TirePartRR = "PS1-TirePart-RR",

	WheelRootFL = "PS1-WheelRoot-FL",
	WheelRootFR = "PS1-WheelRoot-FR",
	WheelRootRL = "PS1-WheelRoot-RL",
	WheelRootRR = "PS1-WheelRoot-RR",

	WheelPartFL = "PS1-WheelPart-FL",
	WheelPartFR = "PS1-WheelPart-FR",
	WheelPartRL = "PS1-WheelPart-RL",
	WheelPartRR = "PS1-WheelPart-RR",

	HubFL = "PS1-Hub-FL",
	HubFR = "PS1-Hub-FR",
	HubRL = "PS1-Hub-RL",
	HubRR = "PS1-Hub-RR",

	BallJointUpperFL = "PS1-BallJointUpper-FL",
	BallJointUpperFR = "PS1-BallJointUpper-FR",
	BallJointUpperRL = "PS1-BallJointUpper-RL",
	BallJointUpperRR = "PS1-BallJointUpper-RR",

	BallJointLowerFL = "PS1-BallJointLower-FL",
	BallJointLowerFR = "PS1-BallJointLower-FR",
	BallJointLowerRL = "PS1-BallJointLower-RL",
	BallJointLowerRR = "PS1-BallJointLower-RR",

	BallJointTieRodFL = "PS1-BallJointTieRod-FL",
	BallJointTieRodFR = "PS1-BallJointTieRod-FR",
	BallJointTieRodRL = "PS1-BallJointTieRod-RL",
	BallJointTieRodRR = "PS1-BallJointTieRod-RR",

	KnuckleFL = "PS1-Knuckle-FL",
	KnuckleFR = "PS1-Knuckle-FR",
	KnuckleRL = "PS1-Knuckle-RL",
	KnuckleRR = "PS1-Knuckle-RR",

	UpperArmFL = "PS1-UpperArm-FL",
	UpperArmFR = "PS1-UpperArm-FR",
	UpperArmRL = "PS1-UpperArm-RL",
	UpperArmRR = "PS1-UpperArm-RR",

	LowerArmFL = "PS1-LowerArm-FL",
	LowerArmFR = "PS1-LowerArm-FR",
	LowerArmRL = "PS1-LowerArm-RL",
	LowerArmRR = "PS1-LowerArm-RR",

	SpringFL = "PS1-Spring-FL",
	SpringFR = "PS1-Spring-FR",
	SpringRL = "PS1-Spring-RL",
	SpringRR = "PS1-Spring-RR",

	BushingUpperFL = "PS1-BushingUpper-FL",
	BushingUpperFR = "PS1-BushingUpper-FR",
	BushingUpperRL = "PS1-BushingUpper-RL",
	BushingUpperRR = "PS1-BushingUpper-RR",

	BushingLowerFL = "PS1-BushingLower-FL",
	BushingLowerFR = "PS1-BushingLower-FR",
	BushingLowerRL = "PS1-BushingLower-RL",
	BushingLowerRR = "PS1-BushingLower-RR",

	TieRodFL = "PS1-TieRod-FL",
	TieRodFR = "PS1-TieRod-FR",
	TieRodRL = "PS1-TieRod-RL",
	TieRodRR = "PS1-TieRod-RR",
}

Tags.Instructions = {
	"Required: tag a chassis part as PS1-Chassis (optional if you want to anchor to the seat instead).",
	"Required per corner: PS1-TireRoot-<corner> and PS1-WheelRoot-<corner>. Corner keys are FL, FR, RL, RR.",
	"Optional per corner: PS1-TirePart-<corner> and PS1-WheelPart-<corner> for extra meshes welded to their roots.",
	"Optional per corner: PS1-Hub-<corner>. If missing, a custom hub is generated from the tire size.",
	"Optional per corner (advanced): PS1-Knuckle-<corner>, PS1-UpperArm-<corner>, PS1-LowerArm-<corner>, PS1-Spring-<corner>, PS1-BushingUpper-<corner>, PS1-BushingLower-<corner>, PS1-TieRod-<corner>.",
	"Optional per corner (advanced): PS1-BallJointUpper-<corner>, PS1-BallJointLower-<corner>, PS1-BallJointTieRod-<corner> define attachment positions.",
	"Spring parts can define attributes: PS1_SpringStiffness, PS1_SpringDamping, PS1_SpringFreeLength.",
	"If no PS1-Chassis exists, the builder will anchor to the DriveSeat instead.",
	"If no PS1-TireRoot exists for a corner but a WheelRoot does, the wheel root is treated as the tire.",
	"BuilderMode: set to Standard to use SuspensionBuilder, or Advanced to use SuspensionBuilderAdvanced.",
}

return Tags
