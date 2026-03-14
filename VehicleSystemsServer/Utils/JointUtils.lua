local JointUtils = {}

local function containsPart(partSet, part)
	return partSet[part] == true
end

function JointUtils.breakExternalJoints(vehicleModel, partSet)
	if not (vehicleModel and partSet) then
		return
	end
	for _, inst in ipairs(vehicleModel:GetDescendants()) do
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

return JointUtils
