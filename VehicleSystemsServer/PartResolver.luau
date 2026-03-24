local PartResolver = {}
PartResolver.__index = PartResolver

function PartResolver.new(collectionService, vehicleModel)
	return setmetatable({
		CollectionService = collectionService,
		VehicleModel = vehicleModel,
	}, PartResolver)
end

function PartResolver:taggedInstances(tagName)
	local out = {}
	for _, inst in ipairs(self.CollectionService:GetTagged(tagName)) do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and inst:IsDescendantOf(self.VehicleModel) then
			table.insert(out, inst)
		end
	end
	return out
end

function PartResolver.resolveBasePart(inst)
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

function PartResolver.resolveRootPart(inst)
	if inst:IsA("BasePart") then
		return inst
	end
	if not inst:IsA("Model") then
		return nil
	end
	local pivot = inst:FindFirstChild("VS_HingePivot", true)
	if pivot and pivot:IsA("Attachment") and pivot.Parent and pivot.Parent:IsA("BasePart") then
		return pivot.Parent
	end
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("VS_IsHingeRoot") == true then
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

return PartResolver
