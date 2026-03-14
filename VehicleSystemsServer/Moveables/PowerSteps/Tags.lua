local Tags = {}

Tags.Name = "PowerSteps"

Tags.Roles = {
	Left = {
		Root = "PS1_PowerSteps_Left_Root",
		Part = "PS1_PowerSteps_Left_Part",
	},
	Right = {
		Root = "PS1_PowerSteps_Right_Root",
		Part = "PS1_PowerSteps_Right_Part",
	},
}

Tags.Optional = {
	MotorPivot = "PS1_MotorPivot",
	DeployDistance = "PS1_DeployDistance",
	DeployAngle = "PS1_DeployAngleDeg",
	DeployAxis = "PS1_DeployAxis",
}

return Tags
