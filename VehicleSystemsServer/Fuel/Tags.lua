local Tags = {}

Tags.Name = "Fuel"

-- This plugin owns tank state, fuel consumption, and refueling actions.
-- Fuel gauge needle tags live in Gauges/Tags.lua.
-- Fuel door tags live in Doors/Tags.lua.
--
-- Optional click interaction tags owned here:
-- PS1_Click_FuelPumpRefill
--   Fills the tank to MaxGallons when fuel workflow requirements are met.
-- PS1_Click_FuelPumpAdd
--   Adds Config.RefuelGallonsPerUse gallons.
--
-- If RequireGasDoorOpen is true, the Doors plugin state "GasDoor" must already be open.
-- If RequireFuelCapRemoved is true, a separate FuelCap plugin should expose a shared
-- state named FuelCap whose true/open value allows refueling.

Tags.Click = {
	PumpRefill = "PS1_Click_FuelPumpRefill",
	PumpAdd = "PS1_Click_FuelPumpAdd",
}

return Tags
