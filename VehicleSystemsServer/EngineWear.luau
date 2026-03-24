local EngineWear = {}
EngineWear.__index = EngineWear

function EngineWear.new(config)
	local wearCfg = (config and config.Wear) or {}
	return setmetatable({
		Enabled = wearCfg.Enabled ~= false,
		Rate = tonumber(wearCfg.EngineWearRate) or 0.02,
	}, EngineWear)
end

function EngineWear:update(state, seat)
	if not self.Enabled or not state.EngineOn.Value then
		return
	end
	local speedNorm = math.clamp((tonumber(state.Speed.Value) or 0) / 100, 0, 1)
	local throttleNorm = math.clamp(math.abs(tonumber(seat.ThrottleFloat) or 0), 0, 1)
	local engineRate = self.Rate * (0.3 + throttleNorm * 0.5 + speedNorm * 0.7)
	state.EngineWear.Value = math.max(0, (tonumber(state.EngineWear.Value) or 0) - engineRate)
end

return EngineWear
