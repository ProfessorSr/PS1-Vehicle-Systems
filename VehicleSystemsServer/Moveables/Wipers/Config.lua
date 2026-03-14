local Config = {}

-- Enables or disables this plugin at load time once plugin-level gating is added.
Config.Enabled = true

-- Plugin-owned keybinds exposed through the generic client bridge.
Config.Keybinds = {
	-- Toggles the paired front windshield wipers.
	ToggleWipers = Enum.KeyCode.J,
	-- Toggles the rear window wiper independently from the front set.
	ToggleRearWiper = Enum.KeyCode.K,
	-- Toggles both headlight wipers together as one group.
	ToggleHeadlightWipers = Enum.KeyCode.L,
}

-- Actions listed here require vehicle power on the client before they are sent to the server.
Config.PowerActions = {
	ToggleWipers = true,
	ToggleRearWiper = true,
	ToggleHeadlightWipers = true,
}

-- Rain-sensing behavior for the paired front windshield wipers.
-- This stays inside the Wipers plugin because it is just an automatic control mode
-- for the existing front-wiper group, not a separate feature domain.
Config.RainSensing = {
	Enabled = true,
	-- Optional state name that a future rain/weather plugin can publish.
	-- When this BoolValue exists and is true, automatic wiping is allowed.
	StateName = "RainDetected",
	-- Optional attribute on the vehicle model used as a fallback signal.
	AttributeName = "RainDetected",
	-- When enabled, rain sensing only affects the main front wipers.
	AutoAction = "ToggleWipers",
}

-- Time in seconds between sweep direction changes while the wipers are on.
Config.StepTime = 0.4

-- Action-to-role groupings. Each action controls the listed wiper roles together.
Config.Actions = {
	ToggleWipers = {"WiperLeft", "WiperRight"},
	ToggleRearWiper = {"RearWiper"},
	ToggleHeadlightWipers = {"HeadlightWiperLeft", "HeadlightWiperRight"},
}

-- State value names created by this plugin. Each one tracks whether that wiper group is on.
Config.StateValues = {
	ToggleWipers = "Wipers",
	ToggleRearWiper = "RearWiper",
	ToggleHeadlightWipers = "HeadlightWipers",
}

-- Per-role hinge settings for each wiper assembly.
Config.Openables = {
	WiperLeft = {
		-- Parked angle, in degrees, for the left wiper.
		MinAngle = 5,
		-- Fully swept angle, in degrees, for the left wiper.
		MaxAngle = -75,
		-- Servo angular speed used for the left wiper hinge.
		OpenSpeed = 8.0,
		-- Maximum servo torque applied to the left wiper hinge.
		OpenTorque = 12000,
	},
	WiperRight = {
		-- Parked angle, in degrees, for the right wiper.
		MinAngle = 5,
		-- Fully swept angle, in degrees, for the right wiper.
		MaxAngle = -75,
		-- Servo angular speed used for the right wiper hinge.
		OpenSpeed = 8.0,
		-- Maximum servo torque applied to the right wiper hinge.
		OpenTorque = 12000,
	},
	RearWiper = {
		-- Parked angle, in degrees, for the rear wiper.
		MinAngle = 0,
		-- Fully swept angle, in degrees, for the rear wiper.
		MaxAngle = 85,
		-- Servo angular speed used for the rear wiper hinge.
		OpenSpeed = 8.0,
		-- Maximum servo torque applied to the rear wiper hinge.
		OpenTorque = 12000,
	},
	HeadlightWiperLeft = {
		-- Parked angle, in degrees, for the left headlight wiper.
		MinAngle = 0,
		-- Fully swept angle, in degrees, for the left headlight wiper.
		MaxAngle = 60,
		-- Servo angular speed used for the left headlight wiper hinge.
		OpenSpeed = 10.0,
		-- Maximum servo torque applied to the left headlight wiper hinge.
		OpenTorque = 9000,
	},
	HeadlightWiperRight = {
		-- Parked angle, in degrees, for the right headlight wiper.
		MinAngle = 0,
		-- Fully swept angle, in degrees, for the right headlight wiper.
		MaxAngle = 60,
		-- Servo angular speed used for the right headlight wiper hinge.
		OpenSpeed = 10.0,
		-- Maximum servo torque applied to the right headlight wiper hinge.
		OpenTorque = 9000,
	},
}

return Config
