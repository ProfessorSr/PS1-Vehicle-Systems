local Horn = {}
Horn.__index = Horn

local HornConfig = require(script.Parent:WaitForChild("Config"))
local HornTags = require(script.Parent:WaitForChild("Tags"))

function Horn.getPluginInfo()
	return {
		Name = HornTags.Name,
		Actions = {HornTags.Action},
		StateValues = {
			Horn = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{
				Role = HornTags.Name,
				Tag = HornTags.Optional.ButtonInteraction,
				Action = HornTags.Action,
				Payload = "Pulse",
			},
		},
		InputBindings = HornConfig.InputBindings,
		Sounds = HornConfig.Sounds,
		ClientAudio = HornConfig.ClientAudio,
	}
end

function Horn.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		Seat = context.Seat,
	}, Horn)
	self.State.Horn = self.EnsureValue("BoolValue", HornTags.Name, false)
	return self
end

function Horn:setup()
	self.State.Horn.Value = false
end

function Horn:applyVisuals()
end

function Horn:forceClosed()
	self.State.Horn.Value = false
end

function Horn:update()
	if self.State.Horn.Value and (not self.Seat or self.Seat.Occupant == nil) then
		self.State.Horn.Value = false
	end
end

function Horn:handleAction(action, payload)
	if action ~= HornTags.Action then
		return false
	end
	if payload == "Pulse" then
		self.State.Horn.Value = true
		local pulseDuration = math.max(0.05, tonumber(HornConfig.ButtonPulseDuration) or 0.18)
		task.delay(pulseDuration, function()
			if self.State and self.State.Horn then
				self.State.Horn.Value = false
			end
		end)
		return true
	end
	self.State.Horn.Value = (payload == true)
	return true
end

return Horn
