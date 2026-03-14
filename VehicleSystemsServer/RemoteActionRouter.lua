local RemoteActionRouter = {}
RemoteActionRouter.__index = RemoteActionRouter

function RemoteActionRouter.new(deps)
	return setmetatable({
		State = deps.State,
		Config = deps.Config,
		Remote = deps.Remote,
		VehicleModel = deps.VehicleModel,
		IsDriver = deps.IsDriver,
		ToggleOpenableByRole = deps.ToggleOpenableByRole,
		SetReverseHint = deps.SetReverseHint,
		SetGearHint = deps.SetGearHint,
		SetSpeedHint = deps.SetSpeedHint,
		SetBrakeHint = deps.SetBrakeHint,
		HandlePluginAction = deps.HandlePluginAction,
		CanUseEntryAction = deps.CanUseEntryAction,
		TryEnterVehicle = deps.TryEnterVehicle,
		TryExitVehicle = deps.TryExitVehicle,
		EntryActionRoles = deps.EntryActionRoles or {},
		SeatScopedActionsBySeatName = deps.SeatScopedActionsBySeatName or {},
		AllowAnySeatedActions = deps.AllowAnySeatedActions or {},
		AllowRemoteActions = deps.AllowRemoteActions or {},
		DebugReverse = deps.DebugReverse == true,
	}, RemoteActionRouter)
end

function RemoteActionRouter:getPlayerSeat(player)
	local playerSeat = nil
	do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		if seatPart and seatPart:IsDescendantOf(self.VehicleModel) and (seatPart:IsA("Seat") or seatPart:IsA("VehicleSeat")) then
			playerSeat = seatPart
		end
	end
	return playerSeat
end

function RemoteActionRouter:authorize(player, action)
	local playerSeat = self:getPlayerSeat(player)
	if self.EntryActionRoles[action] ~= nil then
		return self.CanUseEntryAction and self.CanUseEntryAction(player, action) or false
	end
	if self.AllowRemoteActions[action] == true then
		return true
	end
	local playerIsDriver = self.IsDriver(player)
	if playerIsDriver then
		return true
	end
	local seatName = playerSeat and playerSeat.Name or nil
	if playerSeat and self.AllowAnySeatedActions[action] == true then
		return true
	end
	if action == "TryEnterVehicle" then
		return true
	end
	if action == "TryExitVehicle" and playerSeat ~= nil then
		return true
	end
	local allowedActions = seatName and self.SeatScopedActionsBySeatName[seatName] or nil
	return allowedActions and allowedActions[action] == true or false
end

function RemoteActionRouter:handleCoreAction(player, action, payload)
	local state = self.State
	if action == "SetReverse" then
		if type(payload) == "boolean" then
			self.SetReverseHint(payload)
			state.Reverse.Value = payload
			if self.DebugReverse then
				print(string.format("[VehicleSystemsServer][ReverseTrace] got client SetReverse=%s from %s", tostring(payload), player.Name))
			end
		end
	elseif action == "SetGear" then
		if type(payload) == "number" then
			self.SetGearHint(payload)
			state.Gear.Value = payload
		end
	elseif action == "SetSpeedHint" then
		if type(payload) == "number" then
			self.SetSpeedHint(payload)
		end
	elseif action == "SetBrakeHint" then
		if type(payload) == "boolean" then
			self.SetBrakeHint(payload)
		end
	elseif action == "TryEnterVehicle" then
		if self.TryEnterVehicle then
			self.TryEnterVehicle(player)
		end
	elseif action == "TryExitVehicle" then
		if self.TryExitVehicle then
			self.TryExitVehicle(player)
		end
	end
end

function RemoteActionRouter:handle(player, action, payload)
	if type(action) ~= "string" then
		return
	end
	if not self:authorize(player, action) then
		return
	end
	if self.HandlePluginAction and self.HandlePluginAction(player, action, payload) then
		return
	end
	self:handleCoreAction(player, action, payload)
end

return RemoteActionRouter
