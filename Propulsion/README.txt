Propulsion and Control Allocation modules for Project Urdhyuth.

Current deliverables:
- build_control_allocation.m generates ControlAllocation.slx.
- build_propulsion.m generates Propulsion.slx.
- ControlAllocation maps [T; L; M; N] into 12 rotor thrust commands.
- Propulsion converts rotor thrust commands into body force/moment, pack current, and motor RPM.

Next work:
- Replace first-pass rotor geometry with final Urdhyuth rotor coordinates.
- Expand each rotor into ESC, BLDC motor, propeller, thrust, torque, and power submodels.
Control allocation from [T Mx My Mz] to 12 motors.
