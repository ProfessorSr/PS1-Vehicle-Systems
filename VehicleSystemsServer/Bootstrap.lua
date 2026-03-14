local Bootstrap = {}

function Bootstrap.requireServerModule(serverScript, moduleName)
	local moduleScript = serverScript:FindFirstChild(moduleName)
	if moduleScript and not moduleScript:IsA("ModuleScript") then
		moduleScript = moduleScript:FindFirstChild("init")
	end
	if not moduleScript then
		local legacyFolder = serverScript.Parent:FindFirstChild("ServerModules")
		if legacyFolder then
			moduleScript = legacyFolder:FindFirstChild(moduleName)
			if moduleScript and not moduleScript:IsA("ModuleScript") then
				moduleScript = moduleScript:FindFirstChild("init")
			end
		end
	end
	if not moduleScript then
		moduleScript = serverScript:WaitForChild(moduleName)
		if not moduleScript:IsA("ModuleScript") then
			moduleScript = moduleScript:WaitForChild("init")
		end
	end
	return require(moduleScript)
end

function Bootstrap.discoverPluginNames(container, runtimeName)
	local pluginNames = {}
	for _, child in ipairs(container:GetChildren()) do
		if child.Name ~= runtimeName and (child:IsA("Folder") or child:IsA("Model")) then
			local initModule = child:FindFirstChild("init")
			if initModule and initModule:IsA("ModuleScript") then
				table.insert(pluginNames, child.Name)
			end
		end
	end
	table.sort(pluginNames)
	return pluginNames
end

function Bootstrap.buildRegistry(serverScript, discoveredPluginNames, config)
	local registry = {
		RequireServerModule = function(moduleName)
			return Bootstrap.requireServerModule(serverScript, moduleName)
		end,
		PluginNames = discoveredPluginNames or {},
		PluginModules = {},
		PluginInfos = {},
		StateValues = {},
		Interactions = {},
		Keybinds = {},
		InputBindings = {},
		PowerActions = {},
		Sounds = {},
		ClientAudioRules = {},
		SeatAccess = nil,
		ActionRoles = {},
		EntryActionRoles = {},
		AllowRemoteActions = {},
		OpenStateRoles = {},
		SeatScopedActionsBySeatName = {},
		WindowRoleActions = {},
		WindowAllAction = nil,
	}

	for _, pluginName in ipairs(registry.PluginNames) do
		local pluginModule = registry.RequireServerModule(pluginName)
		registry.PluginModules[pluginName] = pluginModule
		local pluginInfo = (type(pluginModule.getPluginInfo) == "function") and pluginModule.getPluginInfo() or nil
		if type(pluginInfo) == "table" then
			registry.PluginInfos[pluginName] = pluginInfo

			local stateValueItems = pluginInfo.StateValues
			if type(stateValueItems) == "table" then
				for stateName, spec in pairs(stateValueItems) do
					if type(stateName) == "string" and type(spec) == "table" then
						registry.StateValues[stateName] = {
							ClassName = tostring(spec.ClassName or spec.Class or "BoolValue"),
							Default = spec.Default,
						}
					end
				end
			end

			local configTagItems = pluginInfo.ConfigTags
			if type(configTagItems) == "table" then
				config.Tags = config.Tags or {}
				for tagKey, tagValue in pairs(configTagItems) do
					if type(tagKey) == "string" and type(tagValue) == "string" then
						config.Tags[tagKey] = tagValue
					end
				end
			end

			local clickItems = pluginInfo.ClickInteractions
			if type(clickItems) == "table" then
				for _, item in ipairs(clickItems) do
					if type(item) == "table" and type(item.Role) == "string" and type(item.Tag) == "string" then
						table.insert(registry.Interactions, {
							Tag = item.Tag,
							FallbackTag = item.FallbackTag,
							Role = item.Role,
							Action = item.Action,
							Payload = item.Payload,
						})
					end
				end
			end

			local keybindItems = pluginInfo.Keybinds
			if type(keybindItems) == "table" then
				for actionName, keyCode in pairs(keybindItems) do
					if type(actionName) == "string" and typeof(keyCode) == "EnumItem" then
						registry.Keybinds[actionName] = keyCode
					end
				end
			end

			local inputBindingItems = pluginInfo.InputBindings
			if type(inputBindingItems) == "table" then
				for actionName, binding in pairs(inputBindingItems) do
					if type(actionName) == "string" and type(binding) == "table" and typeof(binding.KeyCode) == "EnumItem" then
						registry.InputBindings[actionName] = {
							KeyCode = binding.KeyCode,
							AlternateKeyCode = (typeof(binding.AlternateKeyCode) == "EnumItem") and binding.AlternateKeyCode or nil,
							Mode = tostring(binding.Mode or "Tap"),
							StopSounds = type(binding.StopSounds) == "table" and binding.StopSounds or nil,
						}
					end
				end
			end

			local powerActionItems = pluginInfo.PowerActions
			if type(powerActionItems) == "table" then
				for actionName, enabled in pairs(powerActionItems) do
					if type(actionName) == "string" and type(enabled) == "boolean" then
						registry.PowerActions[actionName] = enabled
					end
				end
			end

			local soundItems = pluginInfo.Sounds
			if type(soundItems) == "table" then
				for soundName, spec in pairs(soundItems) do
					if type(soundName) == "string" and type(spec) == "table" then
						registry.Sounds[soundName] = spec
					end
				end
			end

			local clientAudioItems = pluginInfo.ClientAudio
			if type(clientAudioItems) == "table" then
				for _, rule in ipairs(clientAudioItems) do
					if type(rule) == "table" then
						table.insert(registry.ClientAudioRules, rule)
					end
				end
			end

			local seatAccessItems = pluginInfo.SeatAccess
			if type(seatAccessItems) == "table" then
				registry.SeatAccess = seatAccessItems
			end

			local seatScopedActionItems = pluginInfo.SeatScopedActionsBySeatName
			if type(seatScopedActionItems) == "table" then
				for seatName, actions in pairs(seatScopedActionItems) do
					if type(seatName) == "string" and seatName ~= "" and type(actions) == "table" then
						registry.SeatScopedActionsBySeatName[seatName] = registry.SeatScopedActionsBySeatName[seatName] or {}
						for actionName, enabled in pairs(actions) do
							if type(actionName) == "string" and enabled == true then
								registry.SeatScopedActionsBySeatName[seatName][actionName] = true
							end
						end
					end
				end
			end

			local actionRoleItems = pluginInfo.ActionRoles
			if type(actionRoleItems) == "table" then
				for actionName, roleName in pairs(actionRoleItems) do
					if type(actionName) == "string" and type(roleName) == "string" then
						registry.ActionRoles[actionName] = roleName
					end
				end
			end

			local entryActionRoleItems = pluginInfo.EntryActionRoles
			if type(entryActionRoleItems) == "table" then
				for actionName, roleName in pairs(entryActionRoleItems) do
					if type(actionName) == "string" and type(roleName) == "string" then
						registry.EntryActionRoles[actionName] = roleName
					end
				end
			end

			local allowRemoteActionItems = pluginInfo.AllowRemoteActions
			if type(allowRemoteActionItems) == "table" then
				for actionName, enabled in pairs(allowRemoteActionItems) do
					if type(actionName) == "string" and enabled == true then
						registry.AllowRemoteActions[actionName] = true
					end
				end
			end

			local openStateRoleItems = pluginInfo.OpenStateRoles
			if type(openStateRoleItems) == "table" then
				registry.OpenStateRoles = {}
				for _, roleName in ipairs(openStateRoleItems) do
					if type(roleName) == "string" then
						table.insert(registry.OpenStateRoles, roleName)
					end
				end
			end

			local windowRoleActionItems = pluginInfo.WindowRoleActions
			if type(windowRoleActionItems) == "table" then
				registry.WindowRoleActions = {}
				for roleName, actionName in pairs(windowRoleActionItems) do
					if type(roleName) == "string" and type(actionName) == "string" then
						registry.WindowRoleActions[roleName] = actionName
					end
				end
			end

			if type(pluginInfo.WindowAllAction) == "string" and pluginInfo.WindowAllAction ~= "" then
				registry.WindowAllAction = pluginInfo.WindowAllAction
			end
		end
	end

	return registry
end

return Bootstrap
