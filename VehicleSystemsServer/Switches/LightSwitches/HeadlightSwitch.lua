local HeadlightSwitch = {}

local MODE_OFF = 0
local MODE_PARKING = 1
local MODE_LOW = 2
local MODE_HIGH = 3
local MAX_MODE = MODE_HIGH

function HeadlightSwitch.getPluginInfo(config, tags)
	return {
		Actions = {"CycleHeadlights", "FlashHighBeams"},
		Keybinds = {
			CycleHeadlights = config.Keybinds.CycleHeadlights,
		},
		InputBindings = {
			FlashHighBeams = config.InputBindings.FlashHighBeams,
		},
		StateValues = {
			HeadlightMode = config.StateValues.HeadlightMode,
			HighBeamFlash = config.StateValues.HighBeamFlash,
		},
		PowerActions = {
			CycleHeadlights = true,
			FlashHighBeams = true,
		},
		ClickInteractions = {
			{
				Role = "HeadlightSwitch",
				Tag = tags.Click.Switch,
				Action = "CycleHeadlights",
			},
			{
				Role = "HighBeamFlash",
				Tag = tags.Click.Flash,
				Action = "FlashHighBeams",
				Payload = "Pulse",
			},
		},
	}
end

function HeadlightSwitch.setup(self)
	self.HeadlightSwitchItems = self:setupControlAssembly(
		self.Tags.HeadlightSwitch.Root,
		self.Tags.HeadlightSwitch.Part,
		"PS1_HeadlightSwitchMotor",
		"PS1_HeadlightSwitchWeld",
		self.Tags.Optional.PivotAttachment
	)
	if self.State.HeadlightMode then
		self.State.HeadlightMode.Value = MODE_OFF
	end
	if self.State.HighBeamFlash then
		self.State.HighBeamFlash.Value = false
	end
	self.HeadlightFlashPulseUntil = 0
end

function HeadlightSwitch.apply(self)
	local mode = math.clamp(tonumber((self.State.HeadlightMode and self.State.HeadlightMode.Value) or 0) or 0, MODE_OFF, MAX_MODE)
	local cfg = self.Config.HeadlightSwitch
	local defaultAngle = cfg.OffAngle
	if mode == MODE_PARKING then
		defaultAngle = cfg.ParkingAngle
	elseif mode == MODE_LOW then
		defaultAngle = cfg.LowAngle
	elseif mode == MODE_HIGH then
		defaultAngle = cfg.HighAngle
	end
	self:applyAngleToItems(
		self.HeadlightSwitchItems,
		defaultAngle,
		self.Tags.Optional.HeadlightOffAngleAttribute,
		self.Tags.Optional.HeadlightParkingAngleAttribute,
		self.Tags.Optional.HeadlightLowAngleAttribute,
		self.Tags.Optional.HeadlightHighAngleAttribute,
		self.Tags.Optional.HeadlightAxisAttribute,
		cfg.Axis,
		mode
	)
end

function HeadlightSwitch.forceClosed(self)
	if self.State.HeadlightMode then
		self.State.HeadlightMode.Value = MODE_OFF
	end
	if self.State.HighBeamFlash then
		self.State.HighBeamFlash.Value = false
	end
	self.HeadlightFlashPulseUntil = 0
end

function HeadlightSwitch.update(self)
	if self.HeadlightFlashPulseUntil > 0 and os.clock() >= self.HeadlightFlashPulseUntil then
		self.HeadlightFlashPulseUntil = 0
		if self.State.HighBeamFlash then
			self.State.HighBeamFlash.Value = false
		end
	end
end

function HeadlightSwitch.handleAction(self, action, payload)
	if action == "CycleHeadlights" then
		if self.State.HeadlightMode then
			self.State.HeadlightMode.Value = (self.State.HeadlightMode.Value + 1) % (MAX_MODE + 1)
		end
		return true
	elseif action == "FlashHighBeams" then
		if payload == "Begin" then
			self.HeadlightFlashPulseUntil = 0
			if self.State.HighBeamFlash then
				self.State.HighBeamFlash.Value = true
			end
		elseif payload == "End" then
			self.HeadlightFlashPulseUntil = 0
			if self.State.HighBeamFlash then
				self.State.HighBeamFlash.Value = false
			end
		else
			self.HeadlightFlashPulseUntil = os.clock() + math.max(0.05, tonumber(self.Config.HeadlightSwitch.ButtonFlashDuration) or 0.2)
			if self.State.HighBeamFlash then
				self.State.HighBeamFlash.Value = true
			end
		end
		return true
	end
	return false
end

return HeadlightSwitch
