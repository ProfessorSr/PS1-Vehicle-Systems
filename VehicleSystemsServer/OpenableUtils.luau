local OpenableUtils = {}
OpenableUtils.__index = OpenableUtils

function OpenableUtils.new(deps)
	return setmetatable({
		CollectionService = deps.CollectionService,
		VehicleModel = deps.VehicleModel,
		Seat = deps.Seat,
		Config = deps.Config,
		TaggedInstances = deps.TaggedInstances,
		ResolveBasePart = deps.ResolveBasePart,
		ResolveRootPart = deps.ResolveRootPart,
		Debug = deps.Debug == true,
	}, OpenableUtils)
end

function OpenableUtils:findHinge(part, roleName)
	local byName = part:FindFirstChild("VS_AutoHinge_" .. roleName)
	if byName and byName:IsA("HingeConstraint") then
		return byName
	end
	return nil
end

function OpenableUtils:isWindowRole(roleName)
	return roleName == "WindowFL" or roleName == "WindowFR" or roleName == "WindowRL" or roleName == "WindowRR"
end

function OpenableUtils:hasAnyWindowTag(part)
	if not (part and part:IsA("BasePart")) then
		return false
	end
	local tags = self.Config.Tags or {}
	local windowTags = {
		tags.WindowFLRoot, tags.WindowFRRoot, tags.WindowRLRoot, tags.WindowRRRoot,
		tags.WindowFLPart, tags.WindowFRPart, tags.WindowRLPart, tags.WindowRRPart,
		tags.WindowFL, tags.WindowFR, tags.WindowRL, tags.WindowRR,
	}
	for _, tagName in ipairs(windowTags) do
		if typeof(tagName) == "string" and tagName ~= "" and self.CollectionService:HasTag(part, tagName) then
			return true
		end
	end
	return false
end

function OpenableUtils:hasAnyDoorTag(part)
	if not (part and part:IsA("BasePart")) then
		return false
	end
	local tags = self.Config.Tags or {}
	local doorTags = {
		tags.DoorFLRoot, tags.DoorFRRoot, tags.DoorRLRoot, tags.DoorRRRoot,
		tags.DoorFLPart, tags.DoorFRPart, tags.DoorRLPart, tags.DoorRRPart,
		tags.DoorFL, tags.DoorFR, tags.DoorRL, tags.DoorRR,
	}
	for _, tagName in ipairs(doorTags) do
		if typeof(tagName) == "string" and tagName ~= "" and self.CollectionService:HasTag(part, tagName) then
			return true
		end
	end
	return false
end

function OpenableUtils:isDoorHingeRoot(part)
	if not (part and part:IsA("BasePart")) then
		return false
	end
	for _, child in ipairs(part:GetChildren()) do
		if child:IsA("HingeConstraint") and string.match(child.Name, "^VS_AutoHinge_Door") then
			return true
		end
	end
	return false
end

function OpenableUtils:isDoorTaggedOrRoot(part)
	return self:hasAnyDoorTag(part) or self:isDoorHingeRoot(part)
end

local function containsPart(partSet, part)
	return partSet[part] == true
end

function OpenableUtils:breakExternalJoints(partSet)
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if inst:IsA("WeldConstraint") then
			local p0, p1 = inst.Part0, inst.Part1
			if p0 and p1 then
				local in0, in1 = containsPart(partSet, p0), containsPart(partSet, p1)
				if in0 ~= in1 then
					inst:Destroy()
				end
			end
		elseif inst:IsA("Weld") or inst:IsA("Motor6D") or inst:IsA("Motor") then
			local p0, p1 = inst.Part0, inst.Part1
			if p0 and p1 then
				local in0, in1 = containsPart(partSet, p0), containsPart(partSet, p1)
				if in0 ~= in1 then
					inst:Destroy()
				end
			end
		end
	end
end

function OpenableUtils:ensureWeldedToRoot(rootPart, parts)
	for _, part in ipairs(parts) do
		if part ~= rootPart then
			local already = false
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("WeldConstraint") and (child.Part0 == rootPart or child.Part1 == rootPart) then
					already = true
					break
				end
			end
			if not already then
				local weld = Instance.new("WeldConstraint")
				weld.Name = "VS_OpenableWeld"
				weld.Part0 = rootPart
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

function OpenableUtils:ensureOpenableHinge(rootPart, roleName)
	if self:hasAnyWindowTag(rootPart) and (not self:isWindowRole(roleName)) and (not string.match(roleName, "^Gauge3D_")) then
		return nil
	end
	local existing = self:findHinge(rootPart, roleName)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild("VS_HingePivot")
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector

	local a0 = Instance.new("Attachment")
	a0.Name = "VS_HingeAnchor_" .. roleName
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis

	local a1 = Instance.new("Attachment")
	a1.Name = "VS_HingeRoot_" .. roleName
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "VS_AutoHinge_" .. roleName
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.Parent = rootPart
	return hinge
end

function OpenableUtils:cleanupWindowHinges()
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if inst:IsA("BasePart") and self:hasAnyWindowTag(inst) then
			for _, child in ipairs(inst:GetChildren()) do
				if child:IsA("HingeConstraint") and string.match(child.Name, "^VS_AutoHinge_") then
					child:Destroy()
				end
			end
		end
	end
end

function OpenableUtils:getOpenableTagConfig(roleName)
	local tags = self.Config.Tags or {}
	local byRole = {
		DoorFL = {Root = tags.DoorFLRoot, Part = tags.DoorFLPart},
		DoorFR = {Root = tags.DoorFRRoot, Part = tags.DoorFRPart},
		DoorRL = {Root = tags.DoorRLRoot, Part = tags.DoorRLPart},
		DoorRR = {Root = tags.DoorRRRoot, Part = tags.DoorRRPart},
		DoorSL = {Root = tags.DoorSLRoot, Part = tags.DoorSLPart},
		DoorSR = {Root = tags.DoorSRRoot, Part = tags.DoorSRPart},
		WindowFL = {Root = tags.WindowFLRoot, Part = tags.WindowFLPart},
		WindowFR = {Root = tags.WindowFRRoot, Part = tags.WindowFRPart},
		WindowRL = {Root = tags.WindowRLRoot, Part = tags.WindowRLPart},
		WindowRR = {Root = tags.WindowRRRoot, Part = tags.WindowRRPart},
		Hood = {Root = tags.HoodRoot, Part = tags.HoodPart},
		Trunk = {Root = tags.TrunkRoot, Part = tags.TrunkPart},
		PopupLeft = {Root = tags.PopupLeftRoot, Part = tags.PopupLeftPart},
		PopupRight = {Root = tags.PopupRightRoot, Part = tags.PopupRightPart},
		WiperLeft = {Root = tags.WiperLeftRoot, Part = tags.WiperLeftPart},
		WiperRight = {Root = tags.WiperRightRoot, Part = tags.WiperRightPart},
	}
	return byRole[roleName]
end

function OpenableUtils:mapRole(roleName, asWindow)
	local items = {}
	local isWindow = asWindow == true
	local tagCfg = self:getOpenableTagConfig(roleName)
	local roots = {}
	if tagCfg and tagCfg.Root then
		for _, inst in ipairs(self.TaggedInstances(tagCfg.Root)) do
			local p = isWindow and self.ResolveBasePart(inst) or self.ResolveRootPart(inst)
			if p then
				if p == self.Seat then continue end
				if self:hasAnyWindowTag(p) and not isWindow then continue end
				if isWindow and self:isDoorTaggedOrRoot(p) then continue end
				table.insert(roots, p)
			end
		end
	end
	local partInstances = {}
	if tagCfg and tagCfg.Part then
		for _, inst in ipairs(self.TaggedInstances(tagCfg.Part)) do
			local p = self.ResolveBasePart(inst)
			if p then
				if p == self.Seat then continue end
				if not isWindow and self:hasAnyWindowTag(p) then continue end
				if isWindow and self:isDoorTaggedOrRoot(p) then continue end
				table.insert(partInstances, p)
			end
		end
	end
	if isWindow and #roots == 0 then
		roots = {}
		for _, p in ipairs(partInstances) do
			if p and p.Parent and p ~= self.Seat and not self:isDoorTaggedOrRoot(p) then
				table.insert(roots, p)
			end
		end
	end

	for _, rootPart in ipairs(roots) do
		if rootPart == self.Seat then continue end
		if isWindow and self:isDoorTaggedOrRoot(rootPart) then
			for _, candidate in ipairs(partInstances) do
				if candidate and candidate.Parent and candidate ~= self.Seat and not self:isDoorTaggedOrRoot(candidate) then
					rootPart = candidate
					break
				end
			end
		end
		local closedCFrame = rootPart.CFrame
		local partSet = {[rootPart] = true}
		local allParts = {rootPart}
		rootPart.Anchored = true
		for _, p in ipairs(partInstances) do
			if p ~= rootPart then
				partSet[p] = true
				table.insert(allParts, p)
			end
		end
		local relativeOffsets = {}
		for _, p in ipairs(allParts) do
			if p:IsA("BasePart") then
				relativeOffsets[p] = rootPart.CFrame:ToObjectSpace(p.CFrame)
			end
		end
		self:breakExternalJoints(partSet)
		self:ensureWeldedToRoot(rootPart, allParts)
		if isWindow then
			local oldMotor = rootPart:FindFirstChild("VS_WindowMotor_" .. roleName)
			if oldMotor and oldMotor:IsA("Motor6D") then oldMotor:Destroy() end
			local oldWindowHinge = rootPart:FindFirstChild("VS_AutoHinge_" .. roleName)
			if oldWindowHinge and oldWindowHinge:IsA("HingeConstraint") then oldWindowHinge:Destroy() end
			for _, child in ipairs(rootPart:GetChildren()) do
				if child:IsA("HingeConstraint") and string.match(child.Name, "^VS_AutoHinge_Window") then
					child:Destroy()
				end
			end
			local oldSlide = rootPart:FindFirstChild("VS_AutoSlide_" .. roleName)
			if oldSlide and oldSlide:IsA("PrismaticConstraint") then oldSlide:Destroy() end
			local oldA1 = rootPart:FindFirstChild("VS_SlideRoot_" .. roleName)
			if oldA1 and oldA1:IsA("Attachment") then oldA1:Destroy() end
			local oldA0Name = "VS_SlideAnchor_" .. roleName
			for _, desc in ipairs(self.VehicleModel:GetDescendants()) do
				if desc:IsA("Attachment") and desc.Name == oldA0Name then
					desc:Destroy()
				end
			end
		end

		local hinge = isWindow and nil or self:ensureOpenableHinge(rootPart, roleName)
		if isWindow or hinge then
			if not isWindow then
				local isWiper = (roleName == "WiperLeft" or roleName == "WiperRight")
				local wiperCfg = self.Config.Wipers or {}
				hinge.ActuatorType = Enum.ActuatorType.Servo
				hinge.AngularSpeed = tonumber(rootPart:GetAttribute("VS_OpenSpeed")) or (isWiper and tonumber(wiperCfg.SweepSpeed)) or self.Config.OpenableSpeed
				hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute("VS_OpenTorque")) or (isWiper and tonumber(wiperCfg.SweepTorque)) or self.Config.OpenableTorque
				hinge.TargetAngle = 0
			end
			rootPart.CFrame = closedCFrame
			for _, p in ipairs(allParts) do
				if p ~= rootPart and p:IsA("BasePart") and relativeOffsets[p] then
					p.CFrame = rootPart.CFrame * relativeOffsets[p]
				end
			end
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.AssemblyAngularVelocity = Vector3.zero
			rootPart.Anchored = false
			if isWindow then
				local baseTransparency = {}
				for _, p in ipairs(allParts) do
					if p and p:IsA("BasePart") then baseTransparency[p] = p.Transparency end
				end
				table.insert(items, {Part = rootPart, Members = allParts, BaseTransparency = baseTransparency, LastOpenState = false})
			else
				table.insert(items, {Part = rootPart, Hinge = hinge})
			end
		else
			rootPart.Anchored = false
		end
	end

	return items
end

function OpenableUtils:setHingeRoleOpen(items, roleName, isOpen)
	for _, item in ipairs(items or {}) do
		if item.Hinge and item.Hinge.Parent then
			local openAngle = tonumber(item.Part:GetAttribute("VS_OpenAngle")) or (self.Config.OpenableDefaults and self.Config.OpenableDefaults[roleName]) or 50
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function OpenableUtils:mapGaugeNeedles(roleName, rootTagName, partTagName)
	local out = {}
	local cfg = self.Config.GaugeNeedles3D or {}
	if cfg.Enabled == false then
		return out
	end
	local roots = {}
	if typeof(rootTagName) == "string" and rootTagName ~= "" then
		for _, inst in ipairs(self.TaggedInstances(rootTagName)) do
			local p = self.ResolveRootPart(inst)
			if p then table.insert(roots, p) end
		end
	end
	local partInstances = {}
	if typeof(partTagName) == "string" and partTagName ~= "" then
		for _, inst in ipairs(self.TaggedInstances(partTagName)) do
			local p = self.ResolveBasePart(inst)
			if p then table.insert(partInstances, p) end
		end
	end
	for _, rootPart in ipairs(roots) do
		local closedCFrame = rootPart.CFrame
		local partSet = {[rootPart] = true}
		local allParts = {rootPart}
		rootPart.Anchored = true
		for _, p in ipairs(partInstances) do
			if p ~= rootPart then
				partSet[p] = true
				table.insert(allParts, p)
			end
		end
		local relativeOffsets = {}
		for _, p in ipairs(allParts) do
			if p:IsA("BasePart") then
				relativeOffsets[p] = rootPart.CFrame:ToObjectSpace(p.CFrame)
			end
		end
		self:breakExternalJoints(partSet)
		self:ensureWeldedToRoot(rootPart, allParts)
		local hinge = self:ensureOpenableHinge(rootPart, "Gauge3D_" .. roleName)
		if hinge then
			hinge.ActuatorType = Enum.ActuatorType.Servo
			hinge.AngularSpeed = tonumber(rootPart:GetAttribute("VS_GaugeSpeed")) or tonumber(cfg.AngularSpeed) or 20
			hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute("VS_GaugeTorque")) or tonumber(cfg.ServoMaxTorque) or 12000
			hinge.TargetAngle = 0
			rootPart.CFrame = closedCFrame
			for _, p in ipairs(allParts) do
				if p ~= rootPart and p:IsA("BasePart") and relativeOffsets[p] then
					p.CFrame = rootPart.CFrame * relativeOffsets[p]
				end
			end
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.AssemblyAngularVelocity = Vector3.zero
			rootPart.Anchored = false
			table.insert(out, {Part = rootPart, Hinge = hinge, CurrentAngle = nil})
		else
			rootPart.Anchored = false
		end
	end
	return out
end

return OpenableUtils
