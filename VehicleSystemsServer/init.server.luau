local runtimeModule = script:FindFirstChild("VehicleSystemsServerRuntime")
if not runtimeModule then
	runtimeModule = script.Parent:WaitForChild("VehicleSystemsServerRuntime")
end

local runtime = require(runtimeModule)
runtime.start(script)
