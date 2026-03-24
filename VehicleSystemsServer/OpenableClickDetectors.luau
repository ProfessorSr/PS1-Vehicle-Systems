local OpenableClickDetectors = {}
OpenableClickDetectors.__index = OpenableClickDetectors

function OpenableClickDetectors.new(deps)
	return setmetatable({
		Config = deps.Config,
		TaggedInstances = deps.TaggedInstances,
		ResolveBasePart = deps.ResolveBasePart,
		ToggleOpenableByRole = deps.ToggleOpenableByRole,
		HandleDoorInteract = deps.HandleDoorInteract,
	}, OpenableClickDetectors)
end

function OpenableClickDetectors:attach()
	local config = self.Config
	local clickCfg = config.ClickDetectors or {}
	if clickCfg.Enabled == false then
		return
	end
	if math.floor((tonumber(clickCfg.InteractionMode) or 0) + 0.5) == 0 then
		-- Numeric/keybind-only mode: no click/prompt interactions.
		return
	end
	local maxDist = tonumber(clickCfg.MaxActivationDistance) or 12
	local forceCanQuery = clickCfg.ForceCanQuery ~= false
	local promptDistance = tonumber(clickCfg.PromptActivationDistance) or 10
	local promptHold = tonumber(clickCfg.PromptHoldDuration) or 0
	local promptKey = clickCfg.PromptKey
	local promptLOS = clickCfg.PromptRequiresLineOfSight ~= false
	local rolePromptKey = clickCfg.RolePromptKey
	local useProxy = clickCfg.UseProxyHitbox == true
	local usePartDimensions = clickCfg.UsePartDimensions ~= false
	local proxySizeMultiplier = (typeof(clickCfg.ProxySizeMultiplier) == "Vector3") and clickCfg.ProxySizeMultiplier or Vector3.new(1.05, 1.05, 1.05)
	local fallbackProxySize = (typeof(clickCfg.ProxySize) == "Vector3") and clickCfg.ProxySize or Vector3.new(1.5, 1.5, 1.5)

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

	local function handleInteract(player, roleName)
		if string.sub(roleName, 1, 4) == "Door" and self.HandleDoorInteract then
			self.HandleDoorInteract(player, roleName)
			return
		end
		self.ToggleOpenableByRole(roleName)
	end

	local function ensureClickHost(part)
		if not useProxy then
			return part
		end
		local proxySize = fallbackProxySize
		if usePartDimensions then
			proxySize = part.Size
		end
		local proxy = part:FindFirstChild("VS_ClickProxy")
		if proxy and not proxy:IsA("Part") then
			proxy:Destroy()
			proxy = nil
		end
		if not proxy then
			proxy = Instance.new("Part")
			proxy.Name = "VS_ClickProxy"
			proxy.Parent = part
			proxy.Anchored = false
			proxy.CanCollide = false
			proxy.CanTouch = false
			proxy.CanQuery = true
			proxy.Massless = true
			proxy.Transparency = 1
			proxy.CastShadow = false
			proxy.Size = proxySize
			proxy.CFrame = part.CFrame
			local weld = Instance.new("WeldConstraint")
			weld.Name = "VS_ClickProxyWeld"
			weld.Part0 = part
			weld.Part1 = proxy
			weld.Parent = proxy
		else
			proxy.Size = proxySize
			proxy.CanQuery = true
			proxy.CanCollide = false
			proxy.CanTouch = false
			proxy.Transparency = 1
		end
		return proxy
	end

	local tags = config.Tags or {}
	local function resolvePartsForTag(primaryTag, fallbackTag)
		local out = {}
		local seen = {}
		local function addTagged(tagName)
			if typeof(tagName) ~= "string" or tagName == "" then
				return
			end
			for _, inst in ipairs(self.TaggedInstances(tagName)) do
				local part = self.ResolveBasePart(inst)
				if part and not seen[part] then
					seen[part] = true
					table.insert(out, part)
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
		{Tag = tags.ClickDoorFL, FallbackTag = tags.DoorFLRoot, Role = "DoorFL"},
		{Tag = tags.ClickDoorFR, FallbackTag = tags.DoorFRRoot, Role = "DoorFR"},
		{Tag = tags.ClickDoorRL, FallbackTag = tags.DoorRLRoot, Role = "DoorRL"},
		{Tag = tags.ClickDoorRR, FallbackTag = tags.DoorRRRoot, Role = "DoorRR"},
		{Tag = tags.ClickDoorSL, FallbackTag = tags.DoorSLRoot, Role = "DoorSL"},
		{Tag = tags.ClickDoorSR, FallbackTag = tags.DoorSRRoot, Role = "DoorSR"},
		{Tag = tags.ClickWindowFL, Role = "WindowFL"},
		{Tag = tags.ClickWindowFR, Role = "WindowFR"},
		{Tag = tags.ClickWindowRL, Role = "WindowRL"},
		{Tag = tags.ClickWindowRR, Role = "WindowRR"},
		{Tag = tags.ClickWindowsAll, Role = "WindowsAll"},
		{Tag = tags.ClickHood, Role = "Hood"},
		{Tag = tags.ClickTrunk, Role = "Trunk"},
		{Tag = tags.ClickPopups, Role = "Popups"},
		{Tag = tags.ClickWipers, Role = "Wipers"},
	}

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
				local clickHost = ensureClickHost(part)
				if createClick then
					local detector = clickHost:FindFirstChild("VS_OpenableClick")
					if detector then
						detector:Destroy()
					end
					detector = Instance.new("ClickDetector")
					detector.Name = "VS_OpenableClick"
					detector.Parent = clickHost
					detector.MaxActivationDistance = maxDist
					detector.MouseClick:Connect(function(player)
						handleInteract(player, item.Role)
					end)
				else
					local existingDetector = clickHost:FindFirstChild("VS_OpenableClick")
					if existingDetector and existingDetector:IsA("ClickDetector") then
						existingDetector:Destroy()
					end
				end

				if createPrompt then
					local prompt = clickHost:FindFirstChild("VS_OpenablePrompt")
					if prompt then
						prompt:Destroy()
					end
					prompt = Instance.new("ProximityPrompt")
					prompt.Name = "VS_OpenablePrompt"
					prompt.Parent = clickHost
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
						handleInteract(player, item.Role)
					end)
				else
					local existingPrompt = clickHost:FindFirstChild("VS_OpenablePrompt")
					if existingPrompt and existingPrompt:IsA("ProximityPrompt") then
						existingPrompt:Destroy()
					end
				end
			end
		end
	end
end

return OpenableClickDetectors
