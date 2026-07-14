Vehicle Management System module for Project Urdhyuth.

Current deliverable:
- build_vms.m generates VMS.slx.
- VMS consumes EstimatedNavBus, BatteryStatusBus, and Fault.
- Outputs FlightMode, AltitudeCommand, and EmergencyActive.
- Flight modes are encoded as:
  1 Preflight, 2 Hover, 3 Climb, 4 Transition, 5 Cruise, 6 Landing, 7 Emergency.
Preflight, Hover, Climb, Cruise, Landing, Emergency.
