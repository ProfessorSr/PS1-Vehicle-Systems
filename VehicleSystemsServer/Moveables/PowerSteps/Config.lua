local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Power steps deploy with the corresponding side doors and retract when those doors close.
Config.Sides = {
	Left = {
		DeployDistance = -1.5,
		DeployAngle = 0,
		DeployAxis = "Y",
		TweenTime = 0.22,
	},
	Right = {
		DeployDistance = -1.5,
		DeployAngle = 0,
		DeployAxis = "Y",
		TweenTime = 0.22,
	},
}

return Config
