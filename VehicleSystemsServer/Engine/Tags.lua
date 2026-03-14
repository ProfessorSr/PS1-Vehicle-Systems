local Tags = {}

Tags.Name = "Engine"

-- This plugin owns engine sound definitions and shared engine state:
-- Running
-- EngineRPM
-- EngineTemp
-- EngineWear
-- BatteryPercent / BatteryVoltage / BatteryLow / AlternatorOn
-- CoolantLevel / CoolantPressure / CoolantWarning
-- EngineLimpMode / CheckEngine / EngineRPMMaxOverride
-- MaintenanceMilesRemaining / MaintenanceDue
-- OilPressure / OilPressureWarning
-- TPMSWarning / TirePressureFL / TirePressureFR / TirePressureRL / TirePressureRR
--
-- It also owns the client/server action:
-- SetRPMHint
--
-- Optional exhaust motion tags:
--   PS1_Exhaust_Root
--     Tag the main part of the exhaust tip/pipe assembly with this. The plugin creates a
--     Motor6D on this root and shakes it based on current EngineRPM.
--   PS1_Exhaust_Part
--     Tag any additional parts that should move with the same exhaust root. These parts are
--     welded to the root so the whole exhaust assembly moves together.
--
-- Optional attachment:
--   PS1_MotorPivot
--     Place this attachment on the exhaust root if you want to define the exact pivot point
--     for the exhaust shake. If omitted, the root part pivot is used.
--
-- Optional attributes on the exhaust root:
--   PS1_ShakeAxis
--   PS1_ShakeRotateAxis
--   PS1_ShakeAmplitudeStuds
--   PS1_ShakeAmplitudeDegrees
--   PS1_ShakeFreqIdle
--   PS1_ShakeFreqRedline

Tags.Roles = {
	Exhaust = {
		Root = "PS1_Exhaust_Root",
		Part = "PS1_Exhaust_Part",
	},
}

Tags.Optional = {
	MotorPivot = "PS1_MotorPivot",
	ShakeAxis = "PS1_ShakeAxis",
	ShakeRotateAxis = "PS1_ShakeRotateAxis",
	ShakeAmplitudeStuds = "PS1_ShakeAmplitudeStuds",
	ShakeAmplitudeDegrees = "PS1_ShakeAmplitudeDegrees",
	ShakeFreqIdle = "PS1_ShakeFreqIdle",
	ShakeFreqRedline = "PS1_ShakeFreqRedline",
}

return Tags
