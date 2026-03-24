local Config = {}

local function mergeInto(target, source)
	for k, v in pairs(source) do
		target[k] = v
	end
end

local pages = script:FindFirstChild("ConfigPages") or script

mergeInto(Config, require(pages:WaitForChild("General")))
mergeInto(Config, require(pages:WaitForChild("Lights")))
mergeInto(Config, require(pages:WaitForChild("Emergency")))
mergeInto(Config, require(pages:WaitForChild("Tags")))
mergeInto(Config, require(pages:WaitForChild("Openables")))
mergeInto(Config, require(pages:WaitForChild("Gauges")))
mergeInto(Config, require(pages:WaitForChild("VehicleStats")))
mergeInto(Config, require(pages:WaitForChild("Aerodynamics")))
mergeInto(Config, require(pages:WaitForChild("Sounds")))
mergeInto(Config, require(pages:WaitForChild("Debug")))

return Config
