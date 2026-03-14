local Config = {}

local function mergeInto(target, source)
	for k, v in pairs(source) do
		target[k] = v
	end
end

local pages = script:FindFirstChild("ConfigPages") or script

mergeInto(Config, require(pages:WaitForChild("General")))

return Config
