local VehicleProfile = {}
VehicleProfile.__index = VehicleProfile

local VehicleProfileConfig = require(script.Parent:WaitForChild("Config"))
local VehicleProfileTags = require(script.Parent:WaitForChild("Tags"))

function VehicleProfile.getPluginInfo()
	return {
		Name = VehicleProfileTags.Name,
		StateValues = {
			VehicleVIN = {ClassName = "StringValue", Default = ""},
			VehicleMake = {ClassName = "StringValue", Default = ""},
			VehicleModelName = {ClassName = "StringValue", Default = ""},
			VehicleTrim = {ClassName = "StringValue", Default = ""},
			VehicleYear = {ClassName = "StringValue", Default = ""},
		},
	}
end

function VehicleProfile.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Config = VehicleProfileConfig,
		Tags = VehicleProfileTags,
	}, VehicleProfile)
end

function VehicleProfile:setup()
	local names = self.Config.AttributeNames
	self.State.VehicleVIN.Value = tostring(self.VehicleModel:GetAttribute(names.VIN) or "")
	self.State.VehicleMake.Value = tostring(self.VehicleModel:GetAttribute(names.Make) or "")
	self.State.VehicleModelName.Value = tostring(self.VehicleModel:GetAttribute(names.Model) or self.VehicleModel.Name)
	self.State.VehicleTrim.Value = tostring(self.VehicleModel:GetAttribute(names.Trim) or "")
	self.State.VehicleYear.Value = tostring(self.VehicleModel:GetAttribute(names.Year) or "")
end

return VehicleProfile
