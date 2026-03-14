local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Running boards extend when either left or right side doors are open and retract when those doors close.
Config.Sides = {
	Left = {
		DeployDistance = -1.25,
		DeployAngle = 0,
		DeployAxis = "Y",
		TweenTime = 0.22,
	},
	Right = {
		DeployDistance = -1.25,
		DeployAngle = 0,
		DeployAxis = "Y",
		TweenTime = 0.22,
	},
}

return Config
