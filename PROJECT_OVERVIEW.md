Project Urdhyuth Overview

Current Architecture

The source-side Simulink architecture is now set up as a modular avionics stack:


AircraftDynamics
  -> Navigation
  -> StateEstimator
  -> VehicleManagement
  -> FlightControl
  -> ControlAllocation
  -> Propulsion
  -> AircraftDynamics

BatteryManagement feeds VehicleManagement, Propulsion, and Telemetry.
Telemetry receives navigation state, battery state, flight mode, and motor RPM.

Project Setup

Before opening or simulating the top-level model, run:

	cd('C:\Users\User\Folder\Project Urdyuth\Urdhyuth_Project_Structure')
	run('setup_urdhyuth_project.m')
	open_system('Main\Urdhyuth.slx')

This loads the MATLAB path, project parameters, and Simulink bus objects required by the referenced subsystem models.

Builder Scripts Added

- `Dynamics/build_aircraft_dynamics.m`
- `Navigation/build_navigation.m`
- `StateEstimator/build_state_estimator.m`
- `Battery/build_bms.m`
- `VehicleManagement/build_vms.m`
- `FlightControl/build_fcs.m`
- `Propulsion/build_control_allocation.m`
- `Propulsion/build_propulsion.m`
- `Telemetry/build_telemetry.m`
- `Main/build_main.m`
- `setup_urdhyuth_project.m`
- `Scripts/build_all_models.m`
- `Scripts/validate_all_models.m`
- `Scripts/run_mission_analysis.m`
- `Scripts/launch_gcs_dashboard.m`
- `Scripts/launch_gcs_dashboard_static.m`

Models Already Generated Before MATLAB Startup Issue

- `Navigation/Navigation.slx`
- `StateEstimator/StateEstimator.slx`
- `Main/Urdhyuth.slx` from the earlier integration harness

Pending Regeneration

MATLAB currently fails at startup with:

text
System Error: File system inconsistency


Project-generated Simulink caches (`slprj` and `.slxc`) were cleared, but MATLAB still fails before any project script runs. Once MATLAB starts cleanly again, run:

	cd('C:\Users\Username\Folder\Location')
	run('Scripts\build_all_models.m')
	run('Scripts\validate_all_models.m')
	run('Scripts\run_mission_analysis.m')

That will regenerate every subsystem `.slx`, regenerate the final top-level `Main/Urdhyuth.slx`, run update-diagram checks, simulate the model, and plot key mission outputs.

For the Ground Control Station dashboard, run:

	run('Scripts\launch_gcs_dashboard_static.m')

The static GCS dashboard displays the mission profile, primary flight display, navigation map, BMS, propulsion, faults, aircraft states, and telemetry/data logging status without relying on MATLAB's web-based `uifigure` infrastructure.

If MATLAB UI infrastructure is working normally, the animated live dashboard can still be launched with:

	run('Scripts\launch_gcs_dashboard.m')

	
