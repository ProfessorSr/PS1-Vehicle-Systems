local SavedSettings = {}
SavedSettings.__index = SavedSettings

local SavedSettingsConfig = require(script.Parent:WaitForChild("Config"))
local SavedSettingsTags = require(script.Parent:WaitForChild("Tags"))

function SavedSettings.getPluginInfo()
	return {
		Name = SavedSettingsTags.Name,
	}
end

function SavedSettings.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Config = SavedSettingsConfig,
		Tags = SavedSettingsTags,
		Connections = {},
	}, SavedSettings)
end

function SavedSettings:setup()
	local prefix = tostring(self.Config.AttributePrefix or "PS1_Saved_")
	for stateName, enabled in pairs(self.Config.Settings or {}) do
		if enabled == true and self.State[stateName] then
			local attrName = prefix .. stateName
			local existing = self.VehicleModel:GetAttribute(attrName)
			if existing ~= nil then
				self.State[stateName].Value = existing
			else
				self.VehicleModel:SetAttribute(attrName, self.State[stateName].Value)
			end
			self.Connections[stateName] = self.State[stateName].Changed:Connect(function()
				self.VehicleModel:SetAttribute(attrName, self.State[stateName].Value)
			end)
		end
	end
end

return SavedSettings
