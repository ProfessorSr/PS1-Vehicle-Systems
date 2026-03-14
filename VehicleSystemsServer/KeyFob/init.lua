local KeyFob = {}
KeyFob.__index = KeyFob

local Players = game:GetService("Players")

local KeyFobConfig = require(script.Parent:WaitForChild("Config"))
local KeyFobTags = require(script.Parent:WaitForChild("Tags"))

local CLIENT_GUI_PREFIX = "PS1_KeyFob_"

function KeyFob.getPluginInfo()
	return {
		Name = KeyFobTags.Name,
		AllowRemoteActions = KeyFobConfig.AllowRemoteActions,
	}
end

function KeyFob.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Remote = context.Remote,
		Config = KeyFobConfig,
		Tags = KeyFobTags,
	}, KeyFob)
end

function KeyFob:getGuiName()
	return CLIENT_GUI_PREFIX .. tostring(self.VehicleModel:GetAttribute("VIN") or self.VehicleModel.Name)
end

function KeyFob:attachClient(player)
	if not player or not player:IsA("Player") then
		return
	end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end

	local existing = playerGui:FindFirstChild(self:getGuiName())
	if existing then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = self:getGuiName()
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 25
	gui.Parent = playerGui

	local cfgClone = script.Parent:WaitForChild("Config"):Clone()
	cfgClone.Name = "KeyFobConfig"
	cfgClone.Parent = gui

	local bridge = Instance.new("Folder")
	bridge.Name = "Bridge"
	bridge.Parent = gui

	local remoteValue = Instance.new("ObjectValue")
	remoteValue.Name = "Remote"
	remoteValue.Value = self.Remote
	remoteValue.Parent = bridge

	local vehicleValue = Instance.new("ObjectValue")
	vehicleValue.Name = "VehicleModel"
	vehicleValue.Value = self.VehicleModel
	vehicleValue.Parent = bridge

	local stateFolderNameValue = Instance.new("StringValue")
	stateFolderNameValue.Name = "StateFolderName"
	stateFolderNameValue.Value = "VehicleSystemsState"
	stateFolderNameValue.Parent = bridge

	local clientScript = script.Parent:WaitForChild("Client"):Clone()
	clientScript.Parent = gui
end

function KeyFob:detachClient(player)
	if not player or not player:IsA("Player") then
		return
	end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	local existing = playerGui:FindFirstChild(self:getGuiName())
	if existing then
		existing:Destroy()
	end
end

function KeyFob:setup()
	for _, player in ipairs(Players:GetPlayers()) do
		task.defer(function()
			self:attachClient(player)
		end)
	end
	self.PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
		task.defer(function()
			local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
			if playerGui then
				self:attachClient(player)
			end
		end)
	end)
	self.PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
		self:detachClient(player)
	end)
end

function KeyFob:applyVisuals()
end

function KeyFob:forceClosed()
end

function KeyFob:update(dt)
end

function KeyFob:handleAction(action, payload)
	return false
end

return KeyFob
