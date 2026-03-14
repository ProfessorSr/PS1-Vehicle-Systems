local runtimeModule = script:FindFirstChild("VehicleSystemsServerRuntime")
if not runtimeModule then
	runtimeModule = script.Parent:WaitForChild("VehicleSystemsServerRuntime")
end
local bootstrapModule = script:FindFirstChild("Bootstrap")
if not bootstrapModule then
	bootstrapModule = script.Parent:WaitForChild("Bootstrap")
end

local bootstrap = require(bootstrapModule)
local runtime = require(runtimeModule)
local config = require(script.Parent:WaitForChild("VehicleSystemsConfig"))
local pluginNames = bootstrap.discoverPluginNames(script, runtimeModule.Name)
local registry = bootstrap.buildRegistry(script, pluginNames, config)
runtime.start(script, registry)
