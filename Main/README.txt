Main integration model for Project Urdhyuth.

Current deliverable:
- build_main.m generates Urdhyuth.slx.
- Urdhyuth.slx references AircraftDynamics, Navigation, StateEstimator, BMS, VMS, FCS, ControlAllocation, Propulsion, and Telemetry as separate model blocks.
- The model closes the main avionics loop:
  Dynamics -> Navigation -> StateEstimator -> VMS/FCS -> ControlAllocation -> Propulsion -> Dynamics.
- BMS supervises pack state and feeds VMS/Telemetry.
- Telemetry receives estimated navigation state, battery status, flight mode, and motor RPM.

Next work:
- Generate all referenced subsystem .slx files after MATLAB startup/cache issue is cleared.
- Run Scripts/validate_all_models.m after generation.
- Replace first-pass control and propulsion constants with final Urdhyuth geometry and mass properties.
