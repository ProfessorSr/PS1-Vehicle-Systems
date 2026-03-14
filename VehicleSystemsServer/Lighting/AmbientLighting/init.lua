local AmbientLighting = {}
AmbientLighting.__index = AmbientLighting

local AmbientLightingConfig = require(script.Parent:WaitForChild("Config"))
local AmbientLightingTags = require(script.Parent:WaitForChild("Tags"))

local function resolveColor(part, profile)
	local r = part:GetAttribute(AmbientLightingTags.Optional.ColorR)
	local g = part:GetAttribute(AmbientLightingTags.Optional.ColorG)
	local b = part:GetAttribute(AmbientLightingTags.Optional.ColorB)
	if typeof(r) == "number" and typeof(g) == "number" and typeof(b) == "number" then
		return Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
	end
	return profile.Color
end

local function ensurePointLight(part, profile)
	local attachment = part:FindFirstChild(AmbientLightingTags.Optional.InteriorLightAttachment)
	if not attachment or not attachment:IsA("Attachment") then
		attachment = Instance.new("Attachment")
		attachment.Name = AmbientLightingTags.Optional.InteriorLightAttachment
		attachment.Parent = part
	end
	local point = attachment:FindFirstChild(AmbientLightingTags.Optional.PointLightName)
	if not point or not point:IsA("PointLight") then
		if point then point:Destroy() end
		point = Instance.new("PointLight")
		point.Name = AmbientLightingTags.Optional.PointLightName
		point.Parent = attachment
	end
	point.Brightness = tonumber(part:GetAttribute(AmbientLightingTags.Optional.BrightnessAttribute)) or profile.Brightness
	point.Range = tonumber(part:GetAttribute(AmbientLightingTags.Optional.RangeAttribute)) or profile.Range
	point.Color = resolveColor(part, profile)
	point.Enabled = false
	point.Shadows = false
	return point
end

function AmbientLighting.getPluginInfo()
	return {
		Name = AmbientLightingTags.Name,
	}
end

function AmbientLighting.create(context)
	local self = setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		Config = AmbientLightingConfig,
		Tags = AmbientLightingTags,
		Items = {},
	}, AmbientLighting)
	return self
end

function AmbientLighting:setup()
	self.Items = {}
	local profile = self.Config.Profile or {}
	for _, inst in ipairs(self.TaggedInstances(self.Tags.Required.Ambient)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local point = ensurePointLight(part, profile)
			table.insert(self.Items, {
				Point = point,
				Part = part,
				Profile = profile,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
			})
		end
	end
	self:applyVisuals()
end

function AmbientLighting:applyVisuals()
	local requirePower = self.Config.RequirePower ~= false
	local hasPower = (self.State.AccessoryOn and self.State.AccessoryOn.Value) or (self.State.EngineOn and self.State.EngineOn.Value)
	local enabled = (self.State.AmbientLightingOn and self.State.AmbientLightingOn.Value) and ((not requirePower) or hasPower)
	for _, entry in ipairs(self.Items) do
		local point = entry.Point
		local part = entry.Part
		if point and point.Parent then
			point.Enabled = enabled
			point.Color = resolveColor(part, entry.Profile)
		end
		if part and part.Parent then
			local glowOn = part:GetAttribute(self.Tags.Optional.GlowEnabled)
			if glowOn == nil then glowOn = true end
			if enabled and glowOn then
				part.Material = Enum.Material.Neon
				part.Color = resolveColor(part, entry.Profile)
			else
				part.Material = entry.OrigMaterial
				part.Color = entry.OrigColor
			end
		end
	end
end

function AmbientLighting:forceClosed()
	if self.State.AmbientLightingOn then
		self.State.AmbientLightingOn.Value = false
	end
	self:applyVisuals()
end

function AmbientLighting:update(dt)
	return
end

function AmbientLighting:handleAction(action, payload)
	return false
end

return AmbientLighting
