local Moveables = {}
Moveables.__index = Moveables

local MoveablesConfig = require(script.Parent:WaitForChild("Config"))
local MoveablesTags = require(script.Parent:WaitForChild("Tags"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))

local CHILD_PACKAGES = {
	require(script.Parent:WaitForChild("Doors"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Hood"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Trunk"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Popups"):WaitForChild("init")),
	require(script.Parent:WaitForChild("PowerSteps"):WaitForChild("init")),
	require(script.Parent:WaitForChild("TonneauCover"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Wipers"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Mirror"):WaitForChild("init")),
	require(script.Parent:WaitForChild("ConvertibleTop"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Sunroof"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Spoiler"):WaitForChild("init")),
	require(script.Parent:WaitForChild("RunningBoards"):WaitForChild("init")),
	require(script.Parent:WaitForChild("Antenna"):WaitForChild("init")),
}

function Moveables.getPluginInfo()
	local info = {
		Name = MoveablesTags.Name,
		Actions = {},
		Keybinds = {},
		InputBindings = {},
		StateValues = {},
		PowerActions = {},
		ClickInteractions = {},
		Sounds = {},
		ClientAudioRules = {},
		SeatScopedActionsBySeatName = {},
		EntryActionRoles = {},
		ConfigTags = {},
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
		for soundName, soundSpec in pairs(childInfo.Sounds or {}) do
			info.Sounds[soundName] = soundSpec
		end
		for _, rule in ipairs(childInfo.ClientAudioRules or {}) do
			table.insert(info.ClientAudioRules, rule)
		end
		for seatName, actions in pairs(childInfo.SeatScopedActionsBySeatName or {}) do
			info.SeatScopedActionsBySeatName[seatName] = actions
		end
		for actionName, roleName in pairs(childInfo.EntryActionRoles or {}) do
			info.EntryActionRoles[actionName] = roleName
		end
		for tagName, tagValue in pairs(childInfo.ConfigTags or {}) do
			info.ConfigTags[tagName] = tagValue
		end
	end
	return info
end

function Moveables.create(context)
	local self = setmetatable({
		Config = MoveablesConfig,
		Tags = MoveablesTags,
		Children = {},
	}, Moveables)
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

function Moveables:setup()
	for _, child in ipairs(self.Children) do
		if child.setup then child:setup() end
	end
end

function Moveables:applyVisuals()
	for _, child in ipairs(self.Children) do
		if child.applyVisuals then child:applyVisuals() end
	end
end

function Moveables:forceClosed()
	for _, child in ipairs(self.Children) do
		if child.forceClosed then child:forceClosed() end
	end
end

function Moveables:update(dt)
	for _, child in ipairs(self.Children) do
		if child.update then child:update(dt) end
	end
end

function Moveables:handleAction(action, payload)
	for _, child in ipairs(self.Children) do
		if child.handleAction and child:handleAction(action, payload) then
			return true
		end
	end
	return false
end

return Moveables
