local SlidingDoorControl = {}
SlidingDoorControl.__index = SlidingDoorControl

local ROLES = {"DoorSL", "DoorSR"}

function SlidingDoorControl.new(state, pulseDoorChime, deps)
	return setmetatable({
		State = state,
		PulseDoorChime = pulseDoorChime,
		Utils = deps.Utils,
		Config = deps.Config,
		TweenService = deps.TweenService,
		TaggedInstances = deps.TaggedInstances,
		ResolveBasePart = deps.ResolveBasePart,
		Items = {},
	}, SlidingDoorControl)
end

function SlidingDoorControl:setup()
	for _, roleName in ipairs(ROLES) do
		self.Items[roleName] = self.Utils:mapRole(roleName, true)
	end
end

function SlidingDoorControl:toggle(roleName)
	local v = self.State[roleName]
	if not v then
		return false
	end
	if self.State.DoorLocked and self.State.DoorLocked.Value then
		return true
	end
	v.Value = not v.Value
	if v.Value then
		self.PulseDoorChime()
	end
	return true
end

function SlidingDoorControl:getMotionConfig(roleName)
	local cfg = self.Config.SlidingDoors or {}
	local per = cfg.PerDoor or {}
	local roleCfg = per[roleName] or {}
	local out = {
		OpenDistance = tonumber(roleCfg.OpenDistance),
		OpenAngleDeg = tonumber(roleCfg.OpenAngleDeg),
		OpenAngleAxis = roleCfg.OpenAngleAxis,
		Speed = tonumber(roleCfg.Speed),
		TweenTime = tonumber(roleCfg.TweenTime),
	}
	if out.OpenDistance == nil then out.OpenDistance = tonumber(cfg.OpenDistance) or 1.4 end
	if out.OpenAngleDeg == nil then out.OpenAngleDeg = tonumber(cfg.OpenAngleDeg) or 0 end
	if out.OpenAngleAxis == nil then out.OpenAngleAxis = cfg.OpenAngleAxis or "Y" end
	if out.Speed == nil then out.Speed = tonumber(cfg.Speed) or tonumber(self.Config.OpenableSpeed) or 3 end
	if out.TweenTime == nil then out.TweenTime = tonumber(cfg.TweenTime) end
	return out
end

function SlidingDoorControl:getRoleTags(roleName)
	local tags = self.Config.Tags or {}
	if roleName == "DoorSL" then
		return tags.DoorSLRoot, tags.DoorSLPart
	elseif roleName == "DoorSR" then
		return tags.DoorSRRoot, tags.DoorSRPart
	end
	return nil, nil
end

function SlidingDoorControl:resolveFrameAttachment(part, roleName)
	if not (part and part.Parent) then
		return nil
	end
	local direct = part:FindFirstChild("VS_SlideFrame")
	if direct and direct:IsA("Attachment") then
		return direct
	end
	local rootTag, partTag = self:getRoleTags(roleName)
	local best, bestDist = nil, math.huge
	for _, tagName in ipairs({rootTag, partTag}) do
		if typeof(tagName) == "string" and tagName ~= "" then
			for _, inst in ipairs(self.TaggedInstances(tagName)) do
				local p = self.ResolveBasePart(inst)
				if p then
					local axis = p:FindFirstChild("VS_SlideFrame")
					if axis and axis:IsA("Attachment") then
						local d = (p.Position - part.Position).Magnitude
						if d < bestDist then
							bestDist = d
							best = axis
						end
					end
				end
			end
		end
	end
	return best
end

function SlidingDoorControl:getMotor(item, roleName)
	if not item or not item.Part or not item.Part.Parent then
		return nil
	end
	local motor = item.Part:FindFirstChild("VS_SlidingDoorMotor_" .. roleName)
	if motor and motor:IsA("Motor6D") then
		return motor
	end
	return nil
end

function SlidingDoorControl:ensureMotor(item, roleName)
	local existing = self:getMotor(item, roleName)
	if existing then
		return existing
	end
	local axis = self:resolveFrameAttachment(item.Part, roleName)
	local anchorParent = axis and axis.Parent
	if not (anchorParent and anchorParent:IsA("BasePart")) then
		return nil
	end
	if anchorParent == item.Part then
		return nil
	end
	local motor = Instance.new("Motor6D")
	motor.Name = "VS_SlidingDoorMotor_" .. roleName
	motor.Part0 = anchorParent
	motor.Part1 = item.Part
	motor.C0 = anchorParent.CFrame:ToObjectSpace(item.Part.CFrame)
	motor.C1 = CFrame.new()
	motor.Parent = item.Part
	item.ClosedC0 = motor.C0
	return motor
end

function SlidingDoorControl:tweenRoleItem(item, roleName, isOpen)
	if not (item and item.Part and item.Part.Parent) then
		return
	end
	if item.WindowTween then
		pcall(function() item.WindowTween:Cancel() end)
		item.WindowTween = nil
	end
	local axis = self:resolveFrameAttachment(item.Part, roleName)
	local framePart = axis and axis.Parent
	if not (framePart and framePart:IsA("BasePart")) then
		return
	end
	local motor = self:ensureMotor(item, roleName)
	if not (motor and motor.Parent) then
		return
	end
	if item.ClosedC0 == nil then
		item.ClosedC0 = motor.C0
	end

	local motion = self:getMotionConfig(roleName)
	local axisUnit = axis.WorldAxis
	if axisUnit.Magnitude < 1e-4 then
		axisUnit = framePart.CFrame.RightVector
	end
	axisUnit = axisUnit.Unit
	local axisLocal = framePart.CFrame:VectorToObjectSpace(axisUnit)
	local angleRad = math.rad(motion.OpenAngleDeg)
	local rot = CFrame.new()
	local a = string.upper(tostring(motion.OpenAngleAxis or "Y"))
	if a == "X" then rot = CFrame.Angles(angleRad, 0, 0)
	elseif a == "Z" then rot = CFrame.Angles(0, 0, angleRad)
	else rot = CFrame.Angles(0, angleRad, 0) end
	local openC0 = item.ClosedC0 * CFrame.new(axisLocal * motion.OpenDistance) * rot
	local targetC0 = isOpen and openC0 or item.ClosedC0
	local duration = motion.TweenTime
	if duration == nil then
		duration = math.max(0.08, math.abs(motion.OpenDistance) / math.max(0.05, motion.Speed))
	end
	local tween = self.TweenService:Create(motor, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {C0 = targetC0})
	item.WindowTween = tween
	tween.Completed:Connect(function()
		if item.WindowTween ~= tween then
			return
		end
		item.WindowTween = nil
		if motor and motor.Parent then
			motor.C0 = targetC0
		end
	end)
	tween:Play()
end

function SlidingDoorControl:applyVisuals()
	for _, roleName in ipairs(ROLES) do
		local isOpen = self.State[roleName] and self.State[roleName].Value or false
		for _, item in ipairs(self.Items[roleName] or {}) do
			if item.LastOpenState ~= isOpen then
				self:tweenRoleItem(item, roleName, isOpen)
				item.LastOpenState = isOpen
			end
		end
	end
end

function SlidingDoorControl:forceClosed()
	for _, roleName in ipairs(ROLES) do
		for _, item in ipairs(self.Items[roleName] or {}) do
			self:tweenRoleItem(item, roleName, false)
			item.LastOpenState = false
		end
	end
end

return SlidingDoorControl
