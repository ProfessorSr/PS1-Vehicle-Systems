local SeatClientBinder = {}
SeatClientBinder.__index = SeatClientBinder

local function addValueObject(className, parent, name, value)
	local obj = Instance.new(className)
	obj.Name = name
	obj.Value = value
	obj.Parent = parent
	return obj
end

function SeatClientBinder.new(deps)
	return setmetatable({
		Players = deps.Players,
		VehicleModel = deps.VehicleModel,
		Seat = deps.Seat,
		Config = deps.Config,
		ClientTemplate = deps.ClientTemplate,
		ConfigTemplate = deps.ConfigTemplate,
		PluginConfigTemplates = deps.PluginConfigTemplates or {},
		ClientGuiName = deps.ClientGuiName,
		Remote = deps.Remote,
		RequestEnterSeat = deps.RequestEnterSeat,
		PluginKeybinds = deps.PluginKeybinds or {},
		PluginInputBindings = deps.PluginInputBindings or {},
		PluginPowerActions = deps.PluginPowerActions or {},
		PluginSounds = deps.PluginSounds or {},
		PluginClientAudioRules = deps.PluginClientAudioRules or {},
		PluginRoleBySeatName = deps.PluginRoleBySeatName or {},
		PluginDriverRole = deps.PluginDriverRole,
		SeatScopedActionsBySeatName = deps.SeatScopedActionsBySeatName or {},
		EntryActionRoles = deps.EntryActionRoles or {},
		WindowRoleActions = deps.WindowRoleActions or {},
		WindowAllAction = deps.WindowAllAction,
	}, SeatClientBinder)
end

function SeatClientBinder:getOccupantPlayerFromSeat(seatObj)
	if not seatObj then return nil end
	local occ = seatObj.Occupant
	if not occ or not occ.Parent then return nil end
	return self.Players:GetPlayerFromCharacter(occ.Parent)
end

function SeatClientBinder:getDriverPlayer()
	local occ = self.Seat.Occupant
	if not occ or not occ.Parent then return nil end
	return self.Players:GetPlayerFromCharacter(occ.Parent)
end

function SeatClientBinder:isDriver(player)
	return player == self:getDriverPlayer()
end

function SeatClientBinder:buildPluginConfigFolder(gui)
	local pluginConfigsFolder = Instance.new("Folder")
	pluginConfigsFolder.Name = "PluginConfigs"
	pluginConfigsFolder.Parent = gui
	for pluginName, moduleScript in pairs(self.PluginConfigTemplates) do
		if type(pluginName) == "string" and moduleScript and moduleScript:IsA("ModuleScript") then
			local clonedModule = moduleScript:Clone()
			clonedModule.Name = pluginName
			clonedModule.Parent = pluginConfigsFolder
		end
	end
end

function SeatClientBinder:buildKeybindBridge(bridge)
	local pluginKeybindsFolder = Instance.new("Folder")
	pluginKeybindsFolder.Name = "PluginKeybinds"
	pluginKeybindsFolder.Parent = bridge
	for actionName, keyCode in pairs(self.PluginKeybinds) do
		if type(actionName) == "string" and typeof(keyCode) == "EnumItem" then
			addValueObject("StringValue", pluginKeybindsFolder, actionName, keyCode.Name)
		end
	end
end

function SeatClientBinder:buildInputBindingsBridge(bridge)
	local pluginInputBindingsFolder = Instance.new("Folder")
	pluginInputBindingsFolder.Name = "PluginInputBindings"
	pluginInputBindingsFolder.Parent = bridge
	for actionName, binding in pairs(self.PluginInputBindings) do
		if type(actionName) == "string" and type(binding) == "table" and typeof(binding.KeyCode) == "EnumItem" then
			local bindingFolder = Instance.new("Folder")
			bindingFolder.Name = actionName
			bindingFolder.Parent = pluginInputBindingsFolder
			addValueObject("StringValue", bindingFolder, "KeyCode", binding.KeyCode.Name)
			addValueObject("StringValue", bindingFolder, "Mode", tostring(binding.Mode or "Tap"))
			if typeof(binding.AlternateKeyCode) == "EnumItem" then
				addValueObject("StringValue", bindingFolder, "AlternateKeyCode", binding.AlternateKeyCode.Name)
			end
			if type(binding.StopSounds) == "table" and #binding.StopSounds > 0 then
				addValueObject("StringValue", bindingFolder, "StopSounds", table.concat(binding.StopSounds, ","))
			end
		end
	end
end

function SeatClientBinder:buildBoolMapFolder(parent, folderName, values)
	local folder = Instance.new("Folder")
	folder.Name = folderName
	folder.Parent = parent
	for itemName, enabled in pairs(values) do
		if type(itemName) == "string" and type(enabled) == "boolean" then
			addValueObject("BoolValue", folder, itemName, enabled)
		end
	end
	return folder
end

function SeatClientBinder:buildSeatAccessBridge(bridge)
	local pluginSeatAccessFolder = Instance.new("Folder")
	pluginSeatAccessFolder.Name = "PluginSeatAccess"
	pluginSeatAccessFolder.Parent = bridge

	if type(self.PluginDriverRole) == "string" and self.PluginDriverRole ~= "" then
		addValueObject("StringValue", pluginSeatAccessFolder, "DriverRole", self.PluginDriverRole)
	end

	local roleBySeatFolder = Instance.new("Folder")
	roleBySeatFolder.Name = "RoleBySeatName"
	roleBySeatFolder.Parent = pluginSeatAccessFolder
	for seatName, roleName in pairs(self.PluginRoleBySeatName) do
		if type(seatName) == "string" and seatName ~= "" and type(roleName) == "string" and roleName ~= "" then
			addValueObject("StringValue", roleBySeatFolder, seatName, roleName)
		end
	end
end

function SeatClientBinder:buildSeatScopedActionsBridge(bridge)
	local seatScopedActionsFolder = Instance.new("Folder")
	seatScopedActionsFolder.Name = "SeatScopedActions"
	seatScopedActionsFolder.Parent = bridge
	for seatName, actions in pairs(self.SeatScopedActionsBySeatName) do
		if type(seatName) == "string" and seatName ~= "" and type(actions) == "table" then
			local seatFolder = Instance.new("Folder")
			seatFolder.Name = seatName
			seatFolder.Parent = seatScopedActionsFolder
			for actionName, enabled in pairs(actions) do
				if type(actionName) == "string" and actionName ~= "" and enabled == true then
					addValueObject("BoolValue", seatFolder, actionName, true)
				end
			end
		end
	end
end

function SeatClientBinder:buildEntryActionRolesBridge(bridge)
	local entryActionRolesFolder = Instance.new("Folder")
	entryActionRolesFolder.Name = "EntryActionRoles"
	entryActionRolesFolder.Parent = bridge
	for actionName, roleName in pairs(self.EntryActionRoles) do
		if type(actionName) == "string" and actionName ~= "" and type(roleName) == "string" and roleName ~= "" then
			addValueObject("StringValue", entryActionRolesFolder, actionName, roleName)
		end
	end
end

function SeatClientBinder:buildWindowActionsBridge(bridge)
	local windowActionsFolder = Instance.new("Folder")
	windowActionsFolder.Name = "WindowActions"
	windowActionsFolder.Parent = bridge
	for roleName, actionName in pairs(self.WindowRoleActions) do
		if type(roleName) == "string" and roleName ~= "" and type(actionName) == "string" and actionName ~= "" then
			addValueObject("StringValue", windowActionsFolder, roleName, actionName)
		end
	end
	if type(self.WindowAllAction) == "string" and self.WindowAllAction ~= "" then
		addValueObject("StringValue", windowActionsFolder, "All", self.WindowAllAction)
	end
end

function SeatClientBinder:buildPluginSoundsBridge(bridge)
	local pluginSoundsFolder = Instance.new("Folder")
	pluginSoundsFolder.Name = "PluginSounds"
	pluginSoundsFolder.Parent = bridge
	for soundName, spec in pairs(self.PluginSounds) do
		if type(soundName) == "string" and type(spec) == "table" then
			local soundFolder = Instance.new("Folder")
			soundFolder.Name = soundName
			soundFolder.Parent = pluginSoundsFolder
			for fieldName, fieldValue in pairs(spec) do
				if type(fieldName) == "string" then
					if type(fieldValue) == "string" then
						addValueObject("StringValue", soundFolder, fieldName, fieldValue)
					elseif type(fieldValue) == "number" then
						addValueObject("NumberValue", soundFolder, fieldName, fieldValue)
					elseif type(fieldValue) == "boolean" then
						addValueObject("BoolValue", soundFolder, fieldName, fieldValue)
					end
				end
			end
		end
	end
end

function SeatClientBinder:buildClientAudioBridge(bridge)
	local pluginClientAudioFolder = Instance.new("Folder")
	pluginClientAudioFolder.Name = "PluginClientAudio"
	pluginClientAudioFolder.Parent = bridge
	for index, rule in ipairs(self.PluginClientAudioRules) do
		if type(rule) == "table" then
			local ruleFolder = Instance.new("Folder")
			ruleFolder.Name = "Rule" .. tostring(index)
			ruleFolder.Parent = pluginClientAudioFolder
			for fieldName, fieldValue in pairs(rule) do
				if type(fieldName) == "string" then
					if type(fieldValue) == "string" then
						addValueObject("StringValue", ruleFolder, fieldName, fieldValue)
					elseif type(fieldValue) == "number" then
						addValueObject("NumberValue", ruleFolder, fieldName, fieldValue)
					elseif type(fieldValue) == "boolean" then
						addValueObject("BoolValue", ruleFolder, fieldName, fieldValue)
					end
				end
			end
		end
	end
end

function SeatClientBinder:attachClient(player, clientSeat)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local existing = playerGui:FindFirstChild(self.ClientGuiName)
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = self.ClientGuiName
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1000
	gui.Parent = playerGui

	local cfgClone = self.ConfigTemplate:Clone()
	cfgClone.Parent = gui

	self:buildPluginConfigFolder(gui)

	local bridge = Instance.new("Folder")
	bridge.Name = "Bridge"
	bridge.Parent = gui

	addValueObject("ObjectValue", bridge, "Remote", self.Remote)
	addValueObject("ObjectValue", bridge, "Seat", clientSeat or self.Seat)
	addValueObject("StringValue", bridge, "SeatName", (clientSeat and clientSeat.Name) or self.Seat.Name)
	self:buildKeybindBridge(bridge)
	self:buildInputBindingsBridge(bridge)
	self:buildBoolMapFolder(bridge, "PluginPowerActions", self.PluginPowerActions)
	self:buildSeatAccessBridge(bridge)
	self:buildSeatScopedActionsBridge(bridge)
	self:buildEntryActionRolesBridge(bridge)
	self:buildWindowActionsBridge(bridge)
	self:buildPluginSoundsBridge(bridge)
	self:buildClientAudioBridge(bridge)

	local clientClone = self.ClientTemplate:Clone()
	clientClone.Parent = gui
end

function SeatClientBinder:detachClient(player)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local existing = playerGui:FindFirstChild(self.ClientGuiName)
	if existing then existing:Destroy() end
end

function SeatClientBinder:start()
	local seat = self.Seat
	local config = self.Config
	local seatAccess = config.SeatAccess or {}
	local seatClickEnabled = seatAccess.SeatClickEnabled ~= false
	local seatClickDistance = tonumber(seatAccess.SeatClickDistance) or 14
	local seatPromptEnabled = seatAccess.SeatEnterPromptEnabled ~= false
	local seatPromptDistance = tonumber(seatAccess.SeatEnterPromptDistance) or 8
	local seatPromptHold = tonumber(seatAccess.SeatEnterPromptHoldDuration) or 0
	local seatPromptKey = seatAccess.SeatEnterPromptKey or Enum.KeyCode.R
	local seatPromptLOS = seatAccess.SeatEnterPromptRequiresLineOfSight ~= false
	local attachedClientSeat = {}
	local currentDriver = nil
	local function ensureClientAttached(player)
		if not player then
			return
		end
		if attachedClientSeat[player] ~= seat then
			self:attachClient(player, seat)
			attachedClientSeat[player] = seat
		end
	end
	local function ensureSeatClickDetector(seatObj)
		if seatObj:IsA("BasePart") then
			seatObj.CanQuery = true
		end
		local requestEnter = function(player)
			if self.RequestEnterSeat then
				self.RequestEnterSeat(player, seatObj)
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				seatObj:Sit(humanoid)
			end
		end
		if seatClickEnabled then
			local detector = seatObj:FindFirstChild("PS1_SeatClick")
			if detector and not detector:IsA("ClickDetector") then
				detector:Destroy()
				detector = nil
			end
			if not detector then
				detector = Instance.new("ClickDetector")
				detector.Name = "PS1_SeatClick"
				detector.Parent = seatObj
			end
			detector.MaxActivationDistance = seatClickDistance
			detector.MouseClick:Connect(requestEnter)
		end
		if seatPromptEnabled then
			local prompt = seatObj:FindFirstChild("PS1_SeatEnterPrompt")
			if prompt and not prompt:IsA("ProximityPrompt") then
				prompt:Destroy()
				prompt = nil
			end
			if not prompt then
				prompt = Instance.new("ProximityPrompt")
				prompt.Name = "PS1_SeatEnterPrompt"
				prompt.Parent = seatObj
			end
			prompt.ActionText = "Enter Seat"
			prompt.ObjectText = seatObj.Name
			prompt.KeyboardKeyCode = seatPromptKey
			prompt.HoldDuration = seatPromptHold
			prompt.MaxActivationDistance = seatPromptDistance
			prompt.RequiresLineOfSight = seatPromptLOS
			prompt.Enabled = true
			prompt.Triggered:Connect(requestEnter)
		end
	end
	ensureSeatClickDetector(seat)
	for _, player in ipairs(self.Players:GetPlayers()) do
		ensureClientAttached(player)
	end
	self.Players.PlayerAdded:Connect(function(player)
		ensureClientAttached(player)
	end)

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local driver = self:getDriverPlayer()
		if not driver and currentDriver and (config.SeatSafety and config.SeatSafety.PreventHighSpeedEject) then
			local minSpeed = tonumber(config.SeatSafety.MinSpeedMph) or 25
			local gaugesConfig = nil
			local pluginModule = self.PluginConfigTemplates and self.PluginConfigTemplates.Gauges
			if pluginModule and pluginModule:IsA("ModuleScript") then
				local ok, loaded = pcall(require, pluginModule)
				if ok and type(loaded) == "table" then
					gaugesConfig = loaded
				end
			end
			local speedMph = seat.AssemblyLinearVelocity.Magnitude * ((gaugesConfig and gaugesConfig.Gauges and tonumber(gaugesConfig.Gauges.StudsPerSecondToMph)) or 0.681818)
			if speedMph >= minSpeed then
				local char = currentDriver.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					seat:Sit(hum)
					task.wait()
					driver = self:getDriverPlayer()
				end
			end
		end
		if currentDriver and currentDriver ~= driver then
			ensureClientAttached(currentDriver)
		end
		currentDriver = driver
		if driver then
			self:attachClient(driver, seat)
			attachedClientSeat[driver] = seat
		end
	end)

	local passengerSeats = {}
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if (inst:IsA("Seat") or inst:IsA("VehicleSeat")) and type(inst.Name) == "string" and string.match(inst.Name, "PassSeat$") then
			if inst:IsA("VehicleSeat") then
				inst.Disabled = true
				inst.MaxSpeed = 0
				inst.Torque = 0
				inst.TurnSpeed = 0
			end
			ensureSeatClickDetector(inst)
			table.insert(passengerSeats, inst)
		end
	end

	local passengerSeatOccupants = {}
	for _, pSeat in ipairs(passengerSeats) do
		pSeat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local newPlayer = self:getOccupantPlayerFromSeat(pSeat)
			local oldPlayer = passengerSeatOccupants[pSeat]
			if oldPlayer and oldPlayer ~= newPlayer and attachedClientSeat[oldPlayer] == pSeat then
				ensureClientAttached(oldPlayer)
			end
			passengerSeatOccupants[pSeat] = newPlayer
			if newPlayer then
				self:attachClient(newPlayer, pSeat)
				attachedClientSeat[newPlayer] = pSeat
			end
		end)
	end

	self.Players.PlayerRemoving:Connect(function(player)
		self:detachClient(player)
		attachedClientSeat[player] = nil
	end)
end

return SeatClientBinder
