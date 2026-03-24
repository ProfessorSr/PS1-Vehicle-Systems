local Windows = {}
Windows.__index = Windows

function Windows.new(deps)
	return setmetatable({
		Config = deps.Config,
		Seat = deps.Seat,
		TaggedInstances = deps.TaggedInstances,
		ResolveBasePart = deps.ResolveBasePart,
		TweenService = deps.TweenService,
	}, Windows)
end

function Windows:getWindowFrameMotor(item, roleName)
	if not item or not item.Part or not item.Part.Parent then return nil end
	local motorName = "VS_WindowMotor_" .. roleName
	local motor = item.Part:FindFirstChild(motorName)
	if motor and motor:IsA("Motor6D") then return motor end
	return nil
end

function Windows:resolveWindowFrameAttachment(part, roleName)
	if not (part and part.Parent) then return nil end
	local direct = part:FindFirstChild("VS_SlideFrame")
	if direct and direct:IsA("Attachment") then return direct end
	local tags = self.Config.Tags or {}
	local byWindow = {
		WindowFL = {tags.DoorFLRoot, tags.DoorFLPart},
		WindowFR = {tags.DoorFRRoot, tags.DoorFRPart},
		WindowRL = {tags.DoorRLRoot, tags.DoorRLPart},
		WindowRR = {tags.DoorRRRoot, tags.DoorRRPart},
	}
	local best, bestDist = nil, math.huge
	for _, tagName in ipairs(byWindow[roleName] or {}) do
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

function Windows:ensureWindowFrameMotor(item, roleName)
	if not item or not item.Part or not item.Part.Parent then return nil end
	local existing = self:getWindowFrameMotor(item, roleName)
	if existing then return existing end
	local axis = self:resolveWindowFrameAttachment(item.Part, roleName)
	local anchorParent = axis and axis.Parent
	if not (anchorParent and anchorParent:IsA("BasePart")) then return nil end
	if anchorParent == item.Part then return nil end
	item.FrameAttachment = axis
	item.FramePart = anchorParent
	local motor = Instance.new("Motor6D")
	motor.Name = "VS_WindowMotor_" .. roleName
	motor.Part0 = anchorParent
	motor.Part1 = item.Part
	motor.C0 = anchorParent.CFrame:ToObjectSpace(item.Part.CFrame)
	motor.C1 = CFrame.new()
	motor.Parent = item.Part
	item.ClosedC0 = motor.C0
	return motor
end

function Windows:getWindowMotionConfig(roleName)
	local cfg = self.Config.WindowSlide or {}
	local per = cfg.PerWindow or {}
	local roleCfg = per[roleName] or {}
	local out = {
		OpenDistance = tonumber(roleCfg.OpenDistance),
		OpenAngleDeg = tonumber(roleCfg.OpenAngleDeg),
		OpenAngleAxis = roleCfg.OpenAngleAxis,
		Speed = tonumber(roleCfg.Speed),
		TweenTime = tonumber(roleCfg.TweenTime),
	}
	if out.OpenDistance == nil then out.OpenDistance = tonumber(cfg.OpenDistance) or -0.35 end
	if out.OpenAngleDeg == nil then out.OpenAngleDeg = tonumber(cfg.OpenAngleDeg) or 0 end
	if out.OpenAngleAxis == nil then out.OpenAngleAxis = cfg.OpenAngleAxis or "X" end
	if out.Speed == nil then out.Speed = tonumber(cfg.Speed) or tonumber(self.Config.OpenableSpeed) or 3 end
	if out.TweenTime == nil then out.TweenTime = tonumber(cfg.TweenTime) end
	return out
end

function Windows:updateWindowVisibility(item)
	if item.Members and item.BaseTransparency then
		for _, p in ipairs(item.Members) do
			if p and p.Parent and p:IsA("BasePart") then
				local base = item.BaseTransparency[p]
				if type(base) ~= "number" then
					base = p.Transparency
					item.BaseTransparency[p] = base
				end
				p.Transparency = base
			end
		end
	end
end

function Windows:tweenWindowToState(item, roleName, isOpen)
	if not (item and item.Part and item.Part.Parent) then return end
	if item.WindowTween then
		pcall(function() item.WindowTween:Cancel() end)
		item.WindowTween = nil
	end
	local axis = self:resolveWindowFrameAttachment(item.Part, roleName)
	local framePart = axis and axis.Parent
	if not (framePart and framePart:IsA("BasePart")) then return end
	local motor = self:ensureWindowFrameMotor(item, roleName)
	if not (motor and motor.Parent) then return end
	if item.ClosedC0 == nil then item.ClosedC0 = motor.C0 end

	local motion = self:getWindowMotionConfig(roleName)
	local axisUnit = axis.WorldAxis
	if axisUnit.Magnitude < 1e-4 then axisUnit = framePart.CFrame.UpVector end
	axisUnit = axisUnit.Unit
	local axisLocal = framePart.CFrame:VectorToObjectSpace(axisUnit)
	local angleRad = math.rad(motion.OpenAngleDeg)
	local rot = CFrame.new()
	local a = string.upper(tostring(motion.OpenAngleAxis or "X"))
	if a == "Y" then rot = CFrame.Angles(0, angleRad, 0)
	elseif a == "Z" then rot = CFrame.Angles(0, 0, angleRad)
	else rot = CFrame.Angles(angleRad, 0, 0) end
	local openC0 = item.ClosedC0 * CFrame.new(axisLocal * motion.OpenDistance) * rot
	local targetC0 = isOpen and openC0 or item.ClosedC0
	local duration = motion.TweenTime
	if duration == nil then
		duration = math.max(0.08, math.abs(motion.OpenDistance) / math.max(0.05, motion.Speed))
	end
	local tween = self.TweenService:Create(motor, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {C0 = targetC0})
	item.WindowTween = tween
	tween.Completed:Connect(function()
		if item.WindowTween ~= tween then return end
		item.WindowTween = nil
		if motor and motor.Parent then
			motor.C0 = targetC0
		end
		self:updateWindowVisibility(item)
	end)
	tween:Play()
end

return Windows
