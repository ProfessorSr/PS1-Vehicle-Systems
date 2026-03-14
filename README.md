# VehicleSystemsStandalone

Standalone vehicle feature stack for A-Chassis-based vehicles.

This package is organized by subsystem. Use the section pages below instead of one large mixed document.

## Quick Start
1. Put `VehicleSystems` folder under your vehicle model.
2. Ensure `DriveSeat` exists (or change `Config.SeatName`).
3. Tag parts for the subsystems you use.
4. Tune behavior in `VehicleSystemsConfig.lua`.
5. Play-test from driver seat.

## Script Files
- `VehicleSystemsServer.server.lua`: Thin bootstrap launcher.
- `VehicleSystemsServerRuntime.lua`: Main server runtime/orchestration.
- `VehicleSystemsServer.server.lua` children: shared/server modules and in-progress feature modules (`ClickDetectors`, `RemoteActionRouter`, `SeatClientBinder`).
- `VehicleSystemsClient.local.lua`: Input, HUD, sounds, client-to-server hints.
- `VehicleSystemsConfig.lua`: Thin config loader.
- `ConfigPages/*`: One config page per subsystem (`General`, `Lights`, `Emergency`, `Openables`, `Gauges`, `VehicleStats`, `Aerodynamics`, `Sounds`, `Tags`, `Debug`).

## Subsystem Docs
- [Lights](./docs/Lights.md)
- [Openables: Doors](./docs/Openables.md)
- [Windows (Motor6D)](./docs/Windows.md)
- [Emergency Lighting](./docs/Emergency.md)
- [Gauges (HUD + 3D)](./docs/Gauges.md)
- [Sounds](./docs/Sounds.md)
- [Seat/Access/Controls](./docs/Controls.md)

## Configuration Rule
- Use `VehicleSystemsConfig.lua` as the source of truth.
- Prefer config values over per-part attributes for team readability.

## Notes
- Emergency supports theme tags (Police/Ambulance/Firetruck) and positional splits.
- Window motion is Motor6D-based and configured per role (`WindowFL/FR/RL/RR`).
- Dome light can be disabled with `Config.InteriorLights.DomeEnabled = false`.
