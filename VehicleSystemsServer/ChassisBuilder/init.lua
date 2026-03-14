local ChassisBuilder = {}
ChassisBuilder.__index = ChassisBuilder

local CollectionService = game:GetService("CollectionService")

local BuilderConfig = require(script:WaitForChild("Config"))
local BuilderTags = require(script:WaitForChild("Tags"))
local SuspensionBuilder = require(script:WaitForChild("SuspensionBuilder"))
local SuspensionBuilderAdvanced = require(script:WaitForChild("SuspensionBuilderAdvanced"))

local CORNERS = {"FL", "FR", "RL", "RR"}

local function findFirstTaggedDescendant(model, tag)
	if not tag then
		return nil
	end
	for _, instance in ipairs(CollectionService:GetTagged(tag)) do
		if instance:IsDescendantOf(model) then
			return instance
		end
	end
	return nil
end

local function resolveTaggedPart(model, primaryTag)
	return findFirstTaggedDescendant(model, primaryTag)
end

local function findTaggedDescendants(model, tag)
	local results = {}
	if not tag then
		return results
	end
	for _, instance in ipairs(CollectionService:GetTagged(tag)) do
		if instance:IsDescendantOf(model) then
			table.insert(results, instance)
		end
	end
	return results
end

local function createCustomHub(corner, tire, wheelRoot, chassisPart, parentFolder)
	local hubLength = (tire and tire.Size and tire.Size.X or 1) * 0.5
	local hubThickness = 0.3
	local axis = (chassisPart and chassisPart.CFrame.RightVector) or Vector3.new(1, 0, 0)
	local up = (chassisPart and chassisPart.CFrame.UpVector) or Vector3.new(0, 1, 0)
	local look = (chassisPart and chassisPart.CFrame.LookVector) or Vector3.new(0, 0, -1)

	local isLeft = string.find(corner, "L") ~= nil
	local inward = isLeft and axis or -axis
	local hubCenter = tire.Position + (inward * (hubLength * 0.5))

	local hub = Instance.new("Part")
	hub.Name = "PS1_HubGenerated-" .. corner
	hub.Shape = Enum.PartType.Cylinder
	hub.Size = Vector3.new(hubLength, hubThickness, hubThickness)
	hub.CFrame = CFrame.fromMatrix(hubCenter, axis, up, -look)
	hub.Material = Enum.Material.Metal
	hub.Color = Color3.fromRGB(80, 80, 80)
	hub.Massless = false
	hub.Transparency = 0
	hub.CastShadow = true
	hub.Anchored = true
	hub.Parent = parentFolder

	if wheelRoot and wheelRoot:IsA("BasePart") then
		local weld = Instance.new("WeldConstraint")
		weld.Name = "PS1_HubGeneratedWeld-" .. corner
		weld.Part0 = hub
		weld.Part1 = wheelRoot
		weld.Parent = hub
	end

	hub.Anchored = false
	return hub
end

function ChassisBuilder.getPluginInfo()
	return {
		Name = "ChassisBuilder",
	}
end

function ChassisBuilder.create(context)
	return setmetatable({
		Config = BuilderConfig,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
	}, ChassisBuilder)
end

function ChassisBuilder:setup()
	if self.Config.Enabled == false then
		return
	end

	local tags = BuilderTags.Expanded
	local chassisPart = findFirstTaggedDescendant(self.VehicleModel, BuilderTags.Required.Chassis)
	local anchorPart = (chassisPart and chassisPart:IsA("BasePart")) and chassisPart or nil
	if not anchorPart then
		local anchorName = self.VehicleModel:GetAttribute("PS1_AnchorPartName")
		if type(anchorName) == "string" and anchorName ~= "" then
			local named = self.VehicleModel:FindFirstChild(anchorName, true)
			if named and named:IsA("BasePart") then
				anchorPart = named
			end
		end
	end
	if not anchorPart then
		if self.VehicleModel and self.VehicleModel:IsA("Model") then
			local primary = self.VehicleModel.PrimaryPart
			if primary and primary:IsA("BasePart") then
				anchorPart = primary
			end
		end
	end
	if not anchorPart then
		anchorPart = (self.Seat and self.Seat:IsA("BasePart")) and self.Seat or nil
	end
	if not anchorPart then
		warn("[ChassisBuilder] No PS1-Chassis tag and no VehicleSeat found; build skipped.")
		return
	end

	local function weldAllToSeat(model, seat)
		if not (model and seat and seat:IsA("BasePart")) then
			return
		end
		for _, inst in ipairs(model:GetDescendants()) do
			if inst:IsA("BasePart") and inst ~= seat then
				local already = false
				for _, child in ipairs(inst:GetChildren()) do
					if child:IsA("WeldConstraint") and (child.Part0 == seat or child.Part1 == seat) then
						already = true
						break
					end
				end
				if not already then
					local weld = Instance.new("WeldConstraint")
					weld.Name = "PS1_WeldBootstrap"
					weld.Part0 = seat
					weld.Part1 = inst
					weld.Parent = inst
				end
			end
		end
	end

	local suspensionFolderName = self.Config.SuspensionFolderName or "PS1_Suspension"
	local existing = self.VehicleModel:FindFirstChild(suspensionFolderName)
	if existing then
		existing:Destroy()
	end
	local parentFolder = Instance.new("Folder")
	parentFolder.Name = suspensionFolderName
	parentFolder.Parent = self.VehicleModel

	weldAllToSeat(self.VehicleModel, self.Seat)

	local wheels = {}
	local mode = tostring(self.Config.BuilderMode or "Standard")
	for _, corner in ipairs(CORNERS) do
		local wheelRoot = resolveTaggedPart(self.VehicleModel, tags["WheelRoot" .. corner])
		local tire = resolveTaggedPart(self.VehicleModel, tags["TireRoot" .. corner])
		if not tire and wheelRoot then
			tire = wheelRoot
			tire.Massless = false
		end
		if tire then
			local hub = resolveTaggedPart(self.VehicleModel, tags["Hub" .. corner])
			if not hub then
				hub = createCustomHub(corner, tire, wheelRoot, anchorPart, parentFolder)
			end
			local wheelData = {
				Tire = tire,
				Wheel = wheelRoot,
				Hub = hub,
			}
			if mode == "Advanced" then
				wheelData.Knuckle = resolveTaggedPart(self.VehicleModel, tags["Knuckle" .. corner])
				wheelData.UpperArm = resolveTaggedPart(self.VehicleModel, tags["UpperArm" .. corner])
				wheelData.LowerArm = resolveTaggedPart(self.VehicleModel, tags["LowerArm" .. corner])
				wheelData.Springs = findTaggedDescendants(self.VehicleModel, tags["Spring" .. corner])
				wheelData.BushingUpper = resolveTaggedPart(self.VehicleModel, tags["BushingUpper" .. corner])
				wheelData.BushingLower = resolveTaggedPart(self.VehicleModel, tags["BushingLower" .. corner])
				wheelData.BallJointUpper = resolveTaggedPart(self.VehicleModel, tags["BallJointUpper" .. corner])
				wheelData.BallJointLower = resolveTaggedPart(self.VehicleModel, tags["BallJointLower" .. corner])
				wheelData.TieRod = resolveTaggedPart(self.VehicleModel, tags["TieRod" .. corner])
				wheelData.BallJointTieRod = resolveTaggedPart(self.VehicleModel, tags["BallJointTieRod" .. corner])
			end
			wheels[corner] = wheelData
		end
	end
	if next(wheels) == nil then
		warn("[ChassisBuilder] No wheels found with PS1-TireRoot/PS1-WheelRoot tags; build skipped.")
		return
	end

	if mode == "Advanced" then
		SuspensionBuilderAdvanced.CreateAllSuspension(wheels, anchorPart, self.Seat, self.Config, parentFolder)
	else
		SuspensionBuilder.CreateAllSuspension(wheels, anchorPart, self.Seat, self.Config, parentFolder)
	end
end

return ChassisBuilder
