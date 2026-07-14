%% init.m
% Project Urdhyuth shared parameters and bus definitions.

rootDir = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(rootDir, 'Scripts'));
addpath(fullfile(rootDir, 'Navigation'));
addpath(fullfile(rootDir, 'StateEstimator'));
addpath(fullfile(rootDir, 'Dynamics'));
addpath(fullfile(rootDir, 'Battery'));
addpath(fullfile(rootDir, 'VehicleManagement'));
addpath(fullfile(rootDir, 'FlightControl'));
addpath(fullfile(rootDir, 'Propulsion'));
addpath(fullfile(rootDir, 'Telemetry'));

Ts_nav = 0.01;      % 100 Hz navigation/estimator frame
Ts_imu = 0.0025;    % 400 Hz IMU source frame
Ts_gps = 0.1;       % 10 Hz GPS source frame
Ts_baro = 0.04;     % 25 Hz barometer source frame
Ts_mag = 0.02;      % 50 Hz magnetometer source frame

V_nom = 410.4;
Q_Ah = 250;
R_int = 0.05;
numRotors = 12;
g = 9.81;

P.nav.accel_bias = [0.015; -0.010; 0.020];
P.nav.gyro_bias = deg2rad([0.08; -0.04; 0.05]);
P.nav.gps_pos_bias = [0.35; -0.25; 0.10];
P.nav.gps_vel_bias = [0.02; -0.01; 0.00];
P.nav.baro_bias = 0.20;
P.nav.mag_bias = [0.01; -0.015; 0.005];

P.vehicle.mass_kg = 1500;
P.vehicle.inertia_kgm2 = [1850 0 0; 0 2100 0; 0 0 3200];
P.vehicle.hover_altitude_m = 10;

P.control.kp_alt = 2600;
P.control.ki_alt = 70;
P.control.kd_alt = 1900;
P.control.max_total_thrust_N = 26000;
P.control.min_total_thrust_N = 0;
P.control.max_moment_Nm = 2500;

P.battery.capacity_Ah = 250;
P.battery.nominal_voltage_V = 410.4;
P.battery.internal_resistance_ohm = 0.05;
P.battery.initial_soc = 0.95;
P.battery.min_soc = 0.20;

P.propulsion.num_rotors = 12;
P.propulsion.max_rotor_thrust_N = 2600;
P.propulsion.arm_m = 3.0;
P.propulsion.yaw_coeff_m = 0.08;

P.mission.default_waypoint_ned_m = [600; 35; -120];

P.estimator.Q = diag([ ...
    0.01 * ones(1,3), ...
    0.08 * ones(1,3), ...
    1e-4 * ones(1,3), ...
    1e-6 * ones(1,3), ...
    1e-7 * ones(1,3)]);
P.estimator.R_gps = diag([3.0 3.0 4.0 0.20 0.20 0.30]);
P.estimator.R_baro = 0.35;
P.estimator.R_mag = 0.03;

UrdhyuthSensorBus = Simulink.Bus;
UrdhyuthSensorBus.Description = 'Project Urdhyuth fused raw sensor bus';
sensorNames = { ...
    'imu_ax','imu_ay','imu_az','imu_p','imu_q','imu_r','imu_valid', ...
    'gps_pN','gps_pE','gps_pD','gps_vN','gps_vE','gps_vD','gps_fixType','gps_valid', ...
    'baro_alt','baro_valid', ...
    'mag_x','mag_y','mag_z','mag_valid', ...
    'sensor_time'};
sensorDims = [ones(1,22)];
sensorTypes = repmat({'double'}, 1, 22);
sensorTypes{7} = 'boolean';
sensorTypes{15} = 'boolean';
sensorTypes{17} = 'boolean';
sensorTypes{21} = 'boolean';
sensorTypes{14} = 'uint8';
UrdhyuthSensorBus.Elements = localBusElements(sensorNames, sensorDims, sensorTypes);

UrdhyuthNavBus = Simulink.Bus;
UrdhyuthNavBus.Description = 'Project Urdhyuth estimated navigation-state bus';
navNames = { ...
    'pos_N','pos_E','pos_D', ...
    'vel_N','vel_E','vel_D', ...
    'roll','pitch','yaw', ...
    'p','q','r', ...
    'altitude','heading','airspeed', ...
    'accel_bias_x','accel_bias_y','accel_bias_z', ...
    'gyro_bias_x','gyro_bias_y','gyro_bias_z', ...
    'gps_innovation_norm','baro_innovation','mag_innovation', ...
    'nav_valid'};
navDims = [ones(1,25)];
navTypes = repmat({'double'}, 1, 25);
navTypes{25} = 'boolean';
UrdhyuthNavBus.Elements = localBusElements(navNames, navDims, navTypes);

UrdhyuthBatteryBus = Simulink.Bus;
UrdhyuthBatteryBus.Description = 'Project Urdhyuth battery status bus';
batteryNames = { ...
    'soc','pack_voltage','pack_current','power_kw', ...
    'power_limit','battery_valid','battery_warning'};
batteryDims = [ones(1,7)];
batteryTypes = repmat({'double'}, 1, 7);
batteryTypes{5} = 'boolean';
batteryTypes{6} = 'boolean';
batteryTypes{7} = 'boolean';
UrdhyuthBatteryBus.Elements = localBusElements(batteryNames, batteryDims, batteryTypes);

assignin('base', 'Ts_nav', Ts_nav);
assignin('base', 'Ts_imu', Ts_imu);
assignin('base', 'Ts_gps', Ts_gps);
assignin('base', 'Ts_baro', Ts_baro);
assignin('base', 'Ts_mag', Ts_mag);
assignin('base', 'V_nom', V_nom);
assignin('base', 'Q_Ah', Q_Ah);
assignin('base', 'R_int', R_int);
assignin('base', 'numRotors', numRotors);
assignin('base', 'g', g);
assignin('base', 'P', P);
assignin('base', 'UrdhyuthSensorBus', UrdhyuthSensorBus);
assignin('base', 'UrdhyuthNavBus', UrdhyuthNavBus);
assignin('base', 'UrdhyuthBatteryBus', UrdhyuthBatteryBus);
if ~evalin('base', 'exist(''urdhyuth_mission_waypoint'', ''var'')')
    assignin('base', 'urdhyuth_mission_waypoint', P.mission.default_waypoint_ned_m(:)');
end

disp('Urdhyuth initialized: parameters and avionics buses loaded.');

function elements = localBusElements(names, dims, dataTypes)
elements(1, numel(names)) = Simulink.BusElement;
for k = 1:numel(names)
    elements(k) = Simulink.BusElement;
    elements(k).Name = names{k};
    elements(k).Dimensions = dims(k);
    elements(k).DataType = dataTypes{k};
    elements(k).SampleTime = -1;
    elements(k).Complexity = 'real';
end
end
