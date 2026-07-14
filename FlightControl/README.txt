Flight Control System module for Project Urdhyuth.

Current deliverable:
- build_fcs.m generates FCS.slx.
- FCS consumes EstimatedNavBus, AltitudeCommand, and FlightMode.
- Outputs ForceMomentCommand: [total thrust; roll moment; pitch moment; yaw moment].
- Current controller is an altitude PID plus attitude damping loop.
Consumes NavBus and Flight Mode. Outputs T, Mx, My, Mz.
