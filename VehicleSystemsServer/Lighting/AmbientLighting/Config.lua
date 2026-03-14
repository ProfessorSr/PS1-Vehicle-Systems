local Config = {}

-- Enables or disables ambient-lighting output under the lighting domain.
Config.Enabled = true

-- Ambient lighting can require accessory/engine power before it illuminates.
Config.RequirePower = true

-- Default value for the shared AmbientLightingOn state.
Config.DefaultOn = true

-- PointLight and glow profile applied to tagged ambient-light parts.
Config.Profile = {
	Brightness = 0.55,
	Range = 8,
	Color = Color3.fromRGB(80, 150, 255),
}

return Config
