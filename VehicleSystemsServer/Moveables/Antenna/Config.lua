local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Power antenna raise/lower behavior.
-- The antenna extends whenever the vehicle has accessory power or the engine is on.
-- The antenna retracts when both power states are off.

-- Movement settings:
-- `DeployDistance` moves the antenna root along the chosen axis.
-- Positive values extend in the positive axis direction.
Config.DeployDistance = 1.5

-- `DeployAngle` optionally tilts the antenna while deploying.
-- Leave at 0 if the antenna should only translate.
Config.DeployAngle = 0

-- Axis used for both translation and optional rotation.
-- Valid values: "X", "Y", "Z"
Config.DeployAxis = "Y"

-- Tween duration, in seconds, for extend/retract movement.
Config.TweenTime = 0.35

-- If true, accessory mode alone will raise the antenna.
-- If false, only full engine-on state raises it.
Config.RaiseOnAccessory = true

-- If true, engine-on state raises the antenna regardless of accessory setting.
Config.RaiseOnEngine = true

return Config
