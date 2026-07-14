Telemetry module for Project Urdhyuth.

Current deliverable:
- build_telemetry.m generates Telemetry.slx.
- Telemetry.slx consumes EstimatedNavBus, BatteryStatusBus, FlightMode, and MotorRPM.
- Scopes/displays are included for flight state, power state, rotor RPM, mode, and warning status.

Next work:
- Replace simple scopes with Simulink Dashboard blocks for presentation-grade visualization.
Dashboard for altitude, SOC, flight mode, GPS, motor outputs.
