Navigation module for Project Urdhyuth.

Current deliverable:
- build_navigation.m generates Navigation.slx.
- Navigation.slx contains separate IMU, GPS, Barometer, and Magnetometer sensor subsystems.
- The sensor outputs are collected into a typed UrdhyuthSensorBus.
- Scopes are included for quick inspection of IMU, GPS, barometer, and magnetometer channels.

Architecture note:
Navigation now owns the sensor modelling layer only. EKF prediction/update logic has been separated into StateEstimator.slx so the avionics stack remains modular and maintainable.
