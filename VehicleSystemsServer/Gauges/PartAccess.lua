local PartAccess = {}
PartAccess.__index = PartAccess

function PartAccess.new(collectionService, vehicleModel, seat)
	return setmetatable({
		CollectionService = collectionService,
		VehicleModel = vehicleModel,
		Seat = seat,
	}, PartAccess)
end

function PartAccess:taggedInstances(tagName)
	local out = {}
	for _, inst in ipairs(self.CollectionService:GetTagged(tagName)) do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and inst:IsDescendantOf(self.VehicleModel) then
			table.insert(out, inst)
		end
	end
	return out
end

function PartAccess.resolveBasePart(inst)
	if inst:IsA("BasePart") then return inst end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

function PartAccess.resolveRootPart(inst)
	if inst:IsA("BasePart") then return inst end
	if not inst:IsA("Model") then return nil end
	local pivot = inst:FindFirstChild("PS1_HingePivot", true)
	if pivot and pivot:IsA("Attachment") and pivot.Parent and pivot.Parent:IsA("BasePart") then
		return pivot.Parent
	end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("PS1_IsHingeRoot") == true then
			return d
		end
	end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") and string.find(string.lower(d.Name), "hinge", 1, true) then
			return d
		end
	end
	return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
end

local function containsPart(partSet, part)
	return partSet[part] == true
end

function PartAccess:breakExternalJoints(partSet)
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if inst:IsA("WeldConstraint") then
			local p0, p1 = inst.Part0, inst.Part1
			if p0 and p1 then
				local in0, in1 = containsPart(partSet, p0), containsPart(partSet, p1)
				if in0 ~= in1 then inst:Destroy() end
			end
		elseif inst:IsA("Weld") or inst:IsA("Motor6D") or inst:IsA("Motor") then
			local p0, p1 = inst.Part0, inst.Part1
			if p0 and p1 then
				local in0, in1 = containsPart(partSet, p0), containsPart(partSet, p1)
				if in0 ~= in1 then inst:Destroy() end
			end
		end
	end
end

function PartAccess:ensureWeldedToRoot(rootPart, parts, weldName)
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
				weld.Name = weldName or "PS1_GaugeWeld"
				weld.Part0 = rootPart
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

function PartAccess:findHinge(part, roleName)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. roleName)
	if byName and byName:IsA("HingeConstraint") then return byName end
	return nil
end

function PartAccess:ensureOpenableHinge(rootPart, roleName)
	local existing = self:findHinge(rootPart, roleName)
	if existing then return existing end
	local pivot = rootPart:FindFirstChild("PS1_HingePivot")
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector
	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. roleName
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis
	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. roleName
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis
	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. roleName
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.Parent = rootPart
	return hinge
end

return PartAccess
