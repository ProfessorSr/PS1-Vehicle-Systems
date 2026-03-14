local Gauges = {}
Gauges.__index = Gauges

local GaugeConfig = require(script.Parent:WaitForChild("Config"))
local GaugeTags = require(script.Parent:WaitForChild("Tags"))
local Needles3D = require(script.Parent:WaitForChild("Needles3D"))
local Odometer = require(script.Parent:WaitForChild("Odometer"):WaitForChild("init"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))

function Gauges.getPluginInfo()
	local info = {
		Name = GaugeTags.Name,
	}
	local childInfo = Odometer.getPluginInfo()
	for key, value in pairs(childInfo or {}) do
		info[key] = value
	end
	return info
end

function Gauges.create(context)
	local partAccess = PartAccess.new(context.CollectionService, context.VehicleModel, context.Seat)
	local childContext = table.clone(context)
	childContext.TaggedInstances = function(tagName)
		return partAccess:taggedInstances(tagName)
	end
	childContext.ResolveBasePart = function(inst)
		return PartAccess.resolveBasePart(inst)
	end
	childContext.ResolveRootPart = function(inst)
		return PartAccess.resolveRootPart(inst)
	end
	childContext.Mechanics = partAccess
	local self = setmetatable({
		Needles3D = Needles3D.create(childContext),
		Odometer = Odometer.create(childContext),
	}, Gauges)
	return self
end

function Gauges:setup()
	self.Needles3D:setup()
	if self.Odometer and self.Odometer.setup then
		self.Odometer:setup()
	end
end

function Gauges:update(dt)
	self.Needles3D:drive(dt)
	if self.Odometer and self.Odometer.update then
		self.Odometer:update(dt)
	end
end

function Gauges.getConfig()
	return GaugeConfig
end

return Gauges
