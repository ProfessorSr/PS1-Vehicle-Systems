local VehicleAlarm = {}
VehicleAlarm.__index = VehicleAlarm

local VehicleAlarmConfig = require(script.Parent:WaitForChild("Config"))
local VehicleAlarmTags = require(script.Parent:WaitForChild("Tags"))
local ClientAudio = require(script.Parent:WaitForChild("ClientAudio"))

function VehicleAlarm.getPluginInfo()
	return {
		Name = VehicleAlarmTags.Name,
		Actions = {
			VehicleAlarmConfig.Actions.ToggleAlarmArm,
			VehicleAlarmConfig.Actions.ToggleValetMode,
			VehicleAlarmConfig.Actions.ToggleRemoteStart,
		},
		Keybinds = VehicleAlarmConfig.Keybinds,
		StateValues = {
			AlarmArmed = {ClassName = "BoolValue", Default = false},
			AlarmTriggered = {ClassName = "BoolValue", Default = false},
			ValetMode = {ClassName = "BoolValue", Default = false},
			RemoteStartActive = {ClassName = "BoolValue", Default = false},
		},
		AllowRemoteActions = {
			ToggleAlarmArm = true,
			ToggleRemoteStart = true,
		},
		Sounds = {
			AlarmSiren = {
				SoundId = "rbxassetid://9118823100",
				Volume = 0.8,
				Looped = true,
			},
		},
		ClientAudio = ClientAudio.getRules(),
	}
end

function VehicleAlarm.create(context)
	return setmetatable({
		State = context.State,
		Config = VehicleAlarmConfig,
		Tags = VehicleAlarmTags,
	}, VehicleAlarm)
end

function VehicleAlarm:anyDoorOpen()
	for name, value in pairs(self.State) do
		if type(name) == "string" and string.match(name, "^Door") and value:IsA("BoolValue") and value.Value == true then
			return true
		end
	end
	return false
end

function VehicleAlarm:update(dt)
	if self.State.ValetMode.Value then
		self.State.AlarmTriggered.Value = false
		return
	end
	if self.Config.TriggerOnDoorOpenWhileArmed and self.State.AlarmArmed.Value and self:anyDoorOpen() and not ((self.State.EngineOn and self.State.EngineOn.Value) or false) then
		self.State.AlarmTriggered.Value = true
	end
	if self.State.RemoteStartActive.Value then
		if self.State.AccessoryOn then self.State.AccessoryOn.Value = true end
		if self.State.EngineOn then self.State.EngineOn.Value = true end
	end
end

function VehicleAlarm:handleAction(action)
	if action == self.Config.Actions.ToggleAlarmArm then
		self.State.AlarmArmed.Value = not self.State.AlarmArmed.Value
		if not self.State.AlarmArmed.Value then
			self.State.AlarmTriggered.Value = false
		end
		return true
	elseif action == self.Config.Actions.ToggleValetMode then
		self.State.ValetMode.Value = not self.State.ValetMode.Value
		if self.State.ValetMode.Value then
			self.State.AlarmTriggered.Value = false
		end
		return true
	elseif action == self.Config.Actions.ToggleRemoteStart then
		if self.Config.RemoteStart.Enabled ~= true or self.State.ValetMode.Value then
			return false
		end
		if self.Config.RemoteStart.RequireAlarmDisarmed and self.State.AlarmArmed.Value then
			return false
		end
		self.State.RemoteStartActive.Value = not self.State.RemoteStartActive.Value
		if not self.State.RemoteStartActive.Value then
			if self.State.EngineOn then self.State.EngineOn.Value = false end
			if self.State.AccessoryOn then self.State.AccessoryOn.Value = false end
		end
		return true
	end
	return false
end

return VehicleAlarm
