local Switches = {}
Switches.__index = Switches

local SwitchesConfig = require(script.Parent:WaitForChild("Config"))
local SwitchesTags = require(script.Parent:WaitForChild("Tags"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))

local CHILD_PACKAGES = {
	require(script.Parent:WaitForChild("TurnSignals"):WaitForChild("init")),
	require(script.Parent:WaitForChild("LightSwitches"):WaitForChild("init")),
	require(script.Parent:WaitForChild("AmbientLightingSwitches"):WaitForChild("init")),
	require(script.Parent:WaitForChild("HVAC"):WaitForChild("init")),
	require(script.Parent:WaitForChild("TurboControl"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Horn"):WaitForChild("init")),
}

function Switches.getPluginInfo()
	local info = {
		Name = SwitchesTags.Name,
		Actions = {},
		Keybinds = {},
		InputBindings = {},
		StateValues = {},
		PowerActions = {},
		ClickInteractions = {},
	}
	for _, child in ipairs(CHILD_PACKAGES) do
		local childInfo = child.getPluginInfo()
		for _, actionName in ipairs(childInfo.Actions or {}) do
			table.insert(info.Actions, actionName)
		end
		for actionName, keyCode in pairs(childInfo.Keybinds or {}) do
			info.Keybinds[actionName] = keyCode
		end
		for actionName, binding in pairs(childInfo.InputBindings or {}) do
			info.InputBindings[actionName] = binding
		end
		for stateName, spec in pairs(childInfo.StateValues or {}) do
			info.StateValues[stateName] = spec
		end
		for actionName, enabled in pairs(childInfo.PowerActions or {}) do
			info.PowerActions[actionName] = enabled
		end
		for _, interaction in ipairs(childInfo.ClickInteractions or {}) do
			table.insert(info.ClickInteractions, interaction)
		end
	end
	return info
end

function Switches.create(context)
	local self = setmetatable({
		Config = SwitchesConfig,
		Tags = SwitchesTags,
		Children = {},
	}, Switches)
	local partAccess = PartAccess.new(context.CollectionService, context.VehicleModel)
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
	for _, child in ipairs(CHILD_PACKAGES) do
		table.insert(self.Children, child.create(childContext))
	end
	return self
end

function Switches:setup()
	for _, child in ipairs(self.Children) do
		if child.setup then
			child:setup()
		end
	end
end

function Switches:applyVisuals()
	for _, child in ipairs(self.Children) do
		if child.applyVisuals then
			child:applyVisuals()
		end
	end
end

function Switches:forceClosed()
	for _, child in ipairs(self.Children) do
		if child.forceClosed then
			child:forceClosed()
		end
	end
end

function Switches:update(dt)
	for _, child in ipairs(self.Children) do
		if child.update then
			child:update(dt)
		end
	end
end

function Switches:handleAction(action, payload, player)
	for _, child in ipairs(self.Children) do
		if child.handleAction and child:handleAction(action, payload, player) then
			return true
		end
	end
	return false
end

return Switches
