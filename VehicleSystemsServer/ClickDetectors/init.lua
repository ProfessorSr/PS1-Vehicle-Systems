local ClickDetectors = {}
ClickDetectors.__index = ClickDetectors

local ClickConfig = require(script.Parent:WaitForChild("Config"))
local ClickTags = require(script.Parent:WaitForChild("Tags"))

local function taggedInstances(collectionService, vehicleModel, tagName)
	local out = {}
	for _, inst in ipairs(collectionService:GetTagged(tagName)) do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and inst:IsDescendantOf(vehicleModel) then
			table.insert(out, inst)
		end
	end
	return out
end

local function resolveBasePart(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

function ClickDetectors.new(deps)
	return setmetatable({
		Config = deps.Config or ClickConfig,
		Tags = deps.Tags or ClickTags,
		CollectionService = deps.CollectionService,
		VehicleModel = deps.VehicleModel,
		ToggleOpenableByRole = deps.ToggleOpenableByRole,
		HandlePluginInteraction = deps.HandlePluginInteraction,
		PluginInteractions = deps.PluginInteractions or {},
	}, ClickDetectors)
end

function ClickDetectors:attach()
	local clickCfg = self.Config or {}
	if clickCfg.Enabled == false then
		return
	end
	local maxDist = tonumber(clickCfg.MaxActivationDistance) or 12
	local forceCanQuery = clickCfg.ForceCanQuery ~= false
	local promptDistance = tonumber(clickCfg.PromptActivationDistance) or 10
	local promptHold = tonumber(clickCfg.PromptHoldDuration) or 0
	local promptKey = clickCfg.PromptKey
	local promptLOS = clickCfg.PromptRequiresLineOfSight ~= false
	local rolePromptKey = clickCfg.RolePromptKey
	local debugVisible = clickCfg.VisibleDebug ~= false

	local function resolveMode(roleName)
		local roleModes = clickCfg.RoleInteractionMode
		local mode = nil
		if type(roleModes) == "table" then
			mode = roleModes[roleName]
		end
		if mode == nil then
			mode = clickCfg.InteractionMode
		end
		if type(mode) ~= "number" then
			mode = 0
		end
		local numeric = math.floor(mode + 0.5)
		if numeric == 0 then
			return false, false
		elseif numeric == 1 then
			return true, false
		elseif numeric == 2 then
			return false, true
		elseif numeric == 3 then
			return true, true
		end
		return false, false
	end

	local function handleInteract(player, item)
		local roleName = item.Role
		if type(item.Action) == "string" and self.HandlePluginInteraction then
			self.HandlePluginInteraction(player, item.Action, item.Payload)
			return
		end
		self.ToggleOpenableByRole(roleName)
	end

	local function resolvePartsForTag(primaryTag, fallbackTag)
		local out = {}
		local seen = {}
		local function addPart(part)
			if part and part:IsA("BasePart") and not seen[part] then
				seen[part] = true
				table.insert(out, part)
			end
		end
		local function addTagged(tagName)
			if typeof(tagName) ~= "string" or tagName == "" then
				return
			end
			for _, inst in ipairs(taggedInstances(self.CollectionService, self.VehicleModel, tagName)) do
				if inst:IsA("BasePart") then
					addPart(inst)
				elseif inst:IsA("Model") then
					-- If a model is tagged, expose interaction on all its physical parts
					-- instead of an arbitrary first descendant.
					local primary = inst.PrimaryPart
					if primary then
						addPart(primary)
					end
					for _, d in ipairs(inst:GetDescendants()) do
						if d:IsA("BasePart") then
							addPart(d)
						end
					end
				else
					local part = resolveBasePart(inst)
					addPart(part)
				end
			end
		end
		addTagged(primaryTag)
		if #out == 0 and (clickCfg.UseDoorRootAsFallback ~= false) then
			addTagged(fallbackTag)
		end
		return out
	end

	local byTag = {
	}
	for _, pluginItem in ipairs(self.PluginInteractions) do
		table.insert(byTag, pluginItem)
	end

	for _, item in ipairs(byTag) do
		if (clickCfg.DisableDoorInteractions == true) and string.sub(item.Role, 1, 4) == "Door" then
			continue
		end
		local parts = resolvePartsForTag(item.Tag, item.FallbackTag)
		local createClick, createPrompt = resolveMode(item.Role)
		for _, part in ipairs(parts) do
			if part then
				if forceCanQuery and part.CanQuery == false then
					part.CanQuery = true
				end
				local clickName = "PS1_Click_" .. item.Role
				local promptName = "PS1_Prompt_" .. item.Role
				local visualName = "PS1_Visual_" .. item.Role
				if debugVisible then
					local viz = part:FindFirstChild(visualName)
					if viz and not viz:IsA("SelectionBox") then
						viz:Destroy()
						viz = nil
					end
					if not viz then
						viz = Instance.new("SelectionBox")
						viz.Name = visualName
						viz.Adornee = part
						viz.LineThickness = 0.03
						viz.SurfaceTransparency = 0.9
						viz.Color3 = Color3.fromRGB(70, 170, 255)
						viz.Parent = part
					end
				end
				if createClick then
					local detector = part:FindFirstChild(clickName)
					if detector then
						detector:Destroy()
					end
					detector = Instance.new("ClickDetector")
					detector.Name = clickName
					detector.Parent = part
					detector.MaxActivationDistance = maxDist
					detector.MouseClick:Connect(function(player)
						handleInteract(player, item)
					end)
				else
					local existingDetector = part:FindFirstChild(clickName)
					if existingDetector and existingDetector:IsA("ClickDetector") then
						existingDetector:Destroy()
					end
				end

				if createPrompt then
					local prompt = part:FindFirstChild(promptName)
					if prompt then
						prompt:Destroy()
					end
					prompt = Instance.new("ProximityPrompt")
					prompt.Name = promptName
					prompt.Parent = part
					prompt.ActionText = "Toggle"
					prompt.ObjectText = item.Role
					prompt.MaxActivationDistance = promptDistance
					prompt.HoldDuration = promptHold
					prompt.RequiresLineOfSight = promptLOS
					local thisPromptKey = (type(rolePromptKey) == "table") and rolePromptKey[item.Role] or nil
					if typeof(thisPromptKey) == "EnumItem" then
						prompt.KeyboardKeyCode = thisPromptKey
					elseif typeof(promptKey) == "EnumItem" then
						prompt.KeyboardKeyCode = promptKey
					end
					prompt.Triggered:Connect(function(player)
						handleInteract(player, item)
					end)
				else
					local existingPrompt = part:FindFirstChild(promptName)
					if existingPrompt and existingPrompt:IsA("ProximityPrompt") then
						existingPrompt:Destroy()
					end
				end
			end
		end
	end
end

return ClickDetectors
