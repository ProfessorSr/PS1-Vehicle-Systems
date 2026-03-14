# VehicleSystems Contract Summary

This document lists all runtime state values created by `VehicleSystemsStandalone`.
State values are created under the vehicle model in the folder named by `Config.StateFolderName`
(default: `PS1_State`). See [General.lua](/Users/professorsr/Documents/GitHub/Open-Asphalt/ReplicatedStorage/Docs/Plugins/VehicleSystemsStandalone/VehicleSystemsConfig/General.lua).

## Core Runtime State

These are created by the runtime before plugin values are added:

- `Brake` (BoolValue)
- `Reverse` (BoolValue)
- `Speed` (NumberValue)
- `Gear` (NumberValue)

## Plugin State Values

| Plugin | State Values |
| --- | --- |
| Aerodynamics | none |
| Engine | `Running`, `EngineRPM`, `EngineRPMMaxOverride`, `EngineTemp`, `EngineWear`, `BatteryPercent`, `BatteryVoltage`, `BatteryLow`, `AlternatorOn`, `CoolantLevel`, `CoolantPressure`, `CoolantWarning`, `EngineLimpMode`, `CheckEngine`, `MaintenanceMilesRemaining`, `MaintenanceDue`, `OilPressure`, `OilPressureWarning`, `TPMSWarning`, `TirePressureFL`, `TirePressureFR`, `TirePressureRL`, `TirePressureRR` |
| Fuel | `FuelLevel`, `FuelGallons`, `FuelCapacityGallons`, `FuelEmpty`, `FuelLimpMode` |
| Gauges (Odometer) | `OdometerMiles`, `TripMiles` |
| Ignition | `AccessoryOn`, `IgnitionStarting`, `EngineOn`, `EngineStartPulse` |
| KeyFob | none |
| Lighting | `IndicatorPulse`, `EmergencySirenType` |
| Moveables (aggregate) | Union of child plugin state values |
| Doors | `DoorLocked`, `DoorFL`, `DoorFR`, `DoorRL`, `DoorRR`, `DoorSL`, `DoorSR`, `GasDoor` |
| Hood | `Hood` |
| Trunk | `Trunk`, `TrunkPulse` |
| Popups | `Popups` |
| Wipers | `Wipers`, `RearWiper`, `HeadlightWipers` |
| Mirror | `MirrorSide`, `MirrorLeftYaw`, `MirrorLeftPitch`, `MirrorRightYaw`, `MirrorRightPitch`, `TowMirrorsExtended` |
| ConvertibleTop | `ConvertibleTop` |
| Sunroof | `Sunroof` |
| Spoiler | `Spoiler` |
| TonneauCover | `TonneauCover` |
| PowerSteps | none |
| RunningBoards | none |
| Antenna | none |
| SavedSettings | none |
| Seatbelt | `DriverSeatbelt`, `FrontPassengerSeatbelt`, `SeatbeltChime` |
| Switches (aggregate) | Union of child plugin state values |
| TurnSignals | `TurnSignalState`, `SignalLeft`, `SignalRight`, `Hazard`, `IndicatorPulse` |
| LightSwitches | `HeadlightMode`, `HighBeamFlash`, `Fog`, `EmergencyOn` |
| AmbientLightingSwitches | `AmbientLightingOn` |
| HVAC | `HVACOn`, `ACOn`, `RecirculationOn`, `HVACFanLevel`, `HVACTemperatureLevel`, `HVACVentMode` |
| TurboControl | `TurboMode`, `TurboOverboost` |
| Horn | `Horn` |
| TowHitch | `TowHitch` |
| TransmissionHealth | `TransmissionWear`, `TransmissionTemp`, `TransmissionWarning` |
| VehicleAlarm | `AlarmArmed`, `AlarmTriggered`, `ValetMode`, `RemoteStartActive` |
| VehicleDamage | `VehicleDamage`, `TireWear` |
| VehicleProfile | `VehicleVIN`, `VehicleMake`, `VehicleModelName`, `VehicleTrim`, `VehicleYear` |
| Windows (aggregate) | Union of child plugin state values |
| Windows | `WindowFL`, `WindowFR`, `WindowRL`, `WindowRR`, `RearWindowLeft`, `RearWindowRight` |
| RearHatchGlass | `RearHatchGlass` |

Notes:
- `IndicatorPulse` is owned by Lighting, and TurnSignals only sets signal state.
- Aggregates are listed for completeness, but only child plugins define state values.
