Aircraft Dynamics module for Project Urdhyuth.

Current deliverable:
- build_aircraft_dynamics.m generates AircraftDynamics.slx.
- AircraftDynamics.slx contains a compact 6DOF quaternion rigid-body core.
- Inputs:
  - ForceMomentBody: [Fx; Fy; Fz; L; M; N]
  - Reset
- Outputs:
  - SpecificForceBody
  - BodyRates
  - PositionNED
  - VelocityNED
  - MagFieldBody
  - Quaternion
  - EulerAngles

Next work:
- Replace the first-pass mass/inertia constants with final Urdhyuth aircraft data.
- Connect propulsion/control-allocation outputs to ForceMomentBody.
- Add aerodynamic force and moment models for transition and cruise.
Replace placeholder plant with 6DOF dynamics later.
