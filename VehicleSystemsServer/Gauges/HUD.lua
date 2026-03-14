local HUD = {}

local GaugeConfig = require(script.Parent:WaitForChild("Config"))

function HUD.getConfig()
	return GaugeConfig
end

return HUD
