local EmergencyThemes = {}
EmergencyThemes.__index = EmergencyThemes

function EmergencyThemes.new(deps)
	return setmetatable({
		Config = deps.Config,
		Seat = deps.Seat,
		EnsureSpotlight = deps.EnsureSpotlight,
		ResolveBasePart = deps.ResolveBasePart,
		TaggedInstances = deps.TaggedInstances,
		GetRoleDirection = deps.GetRoleDirection,
		SetAttachmentDirection = deps.SetAttachmentDirection,
		Groups = {},
		Count = 0,
	}, EmergencyThemes)
end

function EmergencyThemes:getThemePalette(themeName)
	local cfg = self.Config.EmergencyThemes or {}
	local palette = cfg[themeName]
	if typeof(palette) == "table" and #palette > 0 then return palette end
	if themeName == "Ambulance" then
		return {Color3.fromRGB(255, 30, 30), Color3.fromRGB(255, 255, 255)}
	elseif themeName == "Firetruck" then
		return {Color3.fromRGB(255, 35, 35), Color3.fromRGB(255, 170, 0), Color3.fromRGB(255, 255, 255)}
	end
	return {Color3.fromRGB(255, 30, 30), Color3.fromRGB(40, 130, 255), Color3.fromRGB(255, 255, 255)}
end

function EmergencyThemes:getDirectionRole(zoneName, part)
	if zoneName == "Rear" then return "SignalRear" end
	if zoneName == "SideLeft" then return "SignalSideLeft" end
	if zoneName == "SideRight" then return "SignalSideRight" end
	if zoneName == "Side" then
		local rel = self.Seat.CFrame:PointToObjectSpace(part.Position)
		return (rel.X >= 0) and "SignalSideRight" or "SignalSideLeft"
	end
	return "SignalFront"
end

function EmergencyThemes:map(themeName, zoneName, tagName, append)
	local key = string.format("%s_%s", themeName, zoneName)
	if (not append) or self.Groups[key] == nil then
		self.Groups[key] = {Theme = themeName, Entries = {}, NextOffset = 0}
	end
	local group = self.Groups[key]
	if typeof(tagName) ~= "string" or tagName == "" then return end
	local profile = self.Config.Lights.EmergencyRed or self.Config.Lights.Signal
	local palette = self:getThemePalette(themeName)
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = self.ResolveBasePart(inst)
		if part then
			local spot = self.EnsureSpotlight(part, profile)
			local attachment = spot.Parent
			if attachment and attachment:IsA("Attachment") then
				self.SetAttachmentDirection(attachment, self.GetRoleDirection(self:getDirectionRole(zoneName, part), part))
			end
			local explicitOffset = tonumber(part:GetAttribute("VS_EmergencyOffset"))
			local offset = (typeof(explicitOffset) == "number") and math.floor(explicitOffset) or (group.NextOffset % math.max(1, #palette))
			group.NextOffset += 1
			table.insert(group.Entries, {
				Spot = spot,
				Part = part,
				OrigMaterial = part.Material,
				OrigColor = part.Color,
				Offset = offset,
			})
			self.Count += 1
		end
	end
end

function EmergencyThemes:setEnabled(enabled, step)
	for _, group in pairs(self.Groups) do
		local palette = self:getThemePalette(group.Theme)
		local count = math.max(1, #palette)
		for _, entry in ipairs(group.Entries) do
			local color = palette[((step + (entry.Offset or 0)) % count) + 1]
			if entry.Spot and entry.Spot.Parent then
				entry.Spot.Color = color
				entry.Spot.Enabled = enabled
			end
			if entry.Part and entry.Part.Parent then
				local glowOn = entry.Part:GetAttribute("VS_GlowEnabled")
				if glowOn == nil then glowOn = true end
				if enabled and glowOn then
					entry.Part.Material = Enum.Material.Neon
					entry.Part.Color = color
				else
					entry.Part.Material = entry.OrigMaterial
					entry.Part.Color = entry.OrigColor
				end
			end
		end
	end
end

return EmergencyThemes
