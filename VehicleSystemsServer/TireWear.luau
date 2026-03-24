local TireWear = {}
TireWear.__index = TireWear

function TireWear.new(config)
	local wearCfg = (config and config.Wear) or {}
	return setmetatable({
		Enabled = wearCfg.Enabled ~= false,
		Rate = tonumber(wearCfg.TireWearRate) or 0.03,
	}, TireWear)
end

function TireWear:update(state, seat)
	if not self.Enabled then
		return
	end
	local speedNorm = math.clamp((tonumber(state.Speed.Value) or 0) / 100, 0, 1)
	local steerNorm = math.clamp(math.abs(tonumber(seat.SteerFloat) or 0), 0, 1)
	local tireRate = self.Rate * (0.25 + speedNorm * 0.65 + steerNorm * 0.35 + (state.Brake.Value and 0.25 or 0))
	state.TireWear.Value = math.max(0, (tonumber(state.TireWear.Value) or 0) - tireRate)
end

return TireWear
