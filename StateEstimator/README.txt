State Estimator module for Project Urdhyuth.

Current deliverable:
- build_state_estimator.m generates StateEstimator.slx.
- StateEstimator.slx consumes UrdhyuthSensorBus from Navigation.slx.
- The estimator contains a 15-state EKF core:
  position XYZ, velocity XYZ, roll/pitch/yaw, accelerometer bias XYZ, gyroscope bias XYZ.
- GPS, barometer, and magnetometer corrections are represented in the EKF update logic.
- The output is a typed UrdhyuthNavBus for downstream Flight Control and Vehicle Management.

Next work:
- Run longer closed-loop simulations after AircraftDynamics.slx is upgraded from placeholder dynamics.
- Tune EKF Q/R matrices using representative flight profiles.
- Replace deterministic sensor biases with configurable stochastic noise models.
