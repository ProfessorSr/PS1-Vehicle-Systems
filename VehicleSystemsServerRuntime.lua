local Runtime = {}

function Runtime.start(serverScript, registry)
	local script = serverScript
	local CollectionService = game:GetService("CollectionService")
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")

	local vehicleFolder = script.Parent
	local vehicleModel = vehicleFolder.Parent
	local config = require(vehicleFolder:WaitForChild("VehicleSystemsConfig"))

	registry = type(registry) == "table" and registry or {}
	local requireServerModule = registry.RequireServerModule
	if type(requireServerModule) ~= "function" then
		error("[VehicleSystems] Missing bootstrap module loader")
	end

	local ClickDetectorsModule = requireServerModule("ClickDetectors")
	local RemoteActionRouterModule = requireServerModule("RemoteActionRouter")
	local discoveredPluginNames = registry.PluginNames or {}
	local discoveredPluginModules = registry.PluginModules or {}
	local discoveredPluginInfos = registry.PluginInfos or {}
	local pluginStateValues = registry.StateValues or {}
	local pluginInteractions = registry.Interactions or {}
	local pluginAllowRemoteActions = registry.AllowRemoteActions or {}

	local postReadyDelay = tonumber(vehicleModel:GetAttribute("PS1_PostReadyDelay")) or config.PostReadyDelay or 0
	if postReadyDelay > 0 then
		task.wait(postReadyDelay)
	end

	local postReadyFrames = math.max(0, math.floor(tonumber(vehicleModel:GetAttribute("PS1_PostReadyFrames")) or config.PostReadyFrames or 0))
	for _ = 1, postReadyFrames do
		RunService.Heartbeat:Wait()
	end

	local seat = vehicleModel:WaitForChild(config.SeatName)
	if not seat:IsA("VehicleSeat") then
		error("[VehicleSystems] Seat is not a VehicleSeat: " .. seat:GetFullName())
	end

	vehicleModel:SetAttribute("PS1_PluginEnabled", true)

	local remote = vehicleModel:FindFirstChild(config.RemoteName)
	if remote and not remote:IsA("RemoteEvent") then
		remote:Destroy()
		remote = nil
	end
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = config.RemoteName
		remote.Parent = vehicleModel
	end

	local stateFolder = vehicleModel:FindFirstChild(config.StateFolderName)
	if stateFolder and not stateFolder:IsA("Folder") then
		stateFolder:Destroy()
		stateFolder = nil
	end
	if not stateFolder then
		stateFolder = Instance.new("Folder")
		stateFolder.Name = config.StateFolderName
		stateFolder.Parent = vehicleModel
	end

	local function ensureValue(className, name, defaultValue)
		local v = stateFolder:FindFirstChild(name)
		local created = false
		if v and v.ClassName ~= className then
			v:Destroy()
			v = nil
		end
		if not v then
			v = Instance.new(className)
			v.Name = name
			v.Parent = stateFolder
			created = true
		end
		if defaultValue ~= nil and (created or v.Value == nil) then
			v.Value = defaultValue
		end
		return v
	end

	local state = {
		Brake = ensureValue("BoolValue", "Brake", false),
		Reverse = ensureValue("BoolValue", "Reverse", false),
		Speed = ensureValue("NumberValue", "Speed", 0),
		Gear = ensureValue("NumberValue", "Gear", 0),
	}
	for stateName, spec in pairs(pluginStateValues) do
		state[stateName] = ensureValue(spec.ClassName, stateName, spec.Default)
	end

	local featurePlugins = {}
	local actionPlugins = {}

	for _, pluginName in ipairs(discoveredPluginNames or {}) do
		local pluginModule = discoveredPluginModules[pluginName]
		local pluginInfo = discoveredPluginInfos[pluginName]
		if type(pluginModule.create) == "function" and type(pluginInfo) == "table" then
			local plugin = pluginModule.create({
				State = state,
				StateFolder = stateFolder,
				EnsureValue = ensureValue,
				Config = config,
				VehicleModel = vehicleModel,
				Players = Players,
				Remote = remote,
				Seat = seat,
				CollectionService = CollectionService,
			})
			table.insert(featurePlugins, plugin)
			local actions = pluginInfo.Actions
			if type(actions) == "table" then
				for _, actionName in ipairs(actions) do
					if type(actionName) == "string" and actionName ~= "" then
						actionPlugins[actionName] = plugin
					end
				end
			end
		end
	end

	for _, plugin in ipairs(featurePlugins) do
		if plugin.setup then
			plugin:setup()
		end
	end

	local function applyStateVisuals()
		for _, plugin in ipairs(featurePlugins) do
			if plugin.applyVisuals then
				plugin:applyVisuals()
			end
		end
	end

	for _, value in pairs(state) do
		if value and value.Changed then
			value.Changed:Connect(applyStateVisuals)
		end
	end

	local function getDriverPlayer()
		local occ = seat.Occupant
		if not occ or not occ.Parent then
			return nil
		end
		return Players:GetPlayerFromCharacter(occ.Parent)
	end

	local function isDriver(player)
		return player == getDriverPlayer()
	end

	local function handlePluginAction(player, action, payload)
		local plugin = actionPlugins[action]
		if plugin and plugin.handleAction then
			plugin:handleAction(action, payload, player)
			return true
		end
		return false
	end

	local reverseHint = false
	local gearHint = 0
	local speedHint = 0
	local brakeHint = false

	local remoteActionRouter = RemoteActionRouterModule.new({
		State = state,
		Config = config,
		Remote = remote,
		VehicleModel = vehicleModel,
		IsDriver = isDriver,
		HandlePluginAction = handlePluginAction,
		AllowRemoteActions = pluginAllowRemoteActions,
		SetReverseHint = function(value) reverseHint = value end,
		SetGearHint = function(value) gearHint = value end,
		SetSpeedHint = function(value) speedHint = value end,
		SetBrakeHint = function(value) brakeHint = value end,
	})

	remote.OnServerEvent:Connect(function(player, action, payload)
		remoteActionRouter:handle(player, action, payload)
	end)

	if #pluginInteractions > 0 then
		local clickDetectors = ClickDetectorsModule.new({
			CollectionService = CollectionService,
			VehicleModel = vehicleModel,
			PluginInteractions = pluginInteractions,
			HandlePluginInteraction = handlePluginAction,
			ToggleOpenableByRole = function(roleName, player)
				if type(roleName) ~= "string" or roleName == "" then
					return
				end
				handlePluginAction(player, "Toggle" .. roleName, nil)
			end,
		})
		clickDetectors:attach()
	end

	RunService.Heartbeat:Connect(function(dt)
		for _, plugin in ipairs(featurePlugins) do
			if plugin.update then
				plugin:update(dt)
			end
		end
	end)
end

return Runtime
