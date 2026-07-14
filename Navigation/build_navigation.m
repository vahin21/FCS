cd('C:\Users\Vahin Singh\Desktop\Project Urdyuth\Urdhyuth_Project_Structure')%% build_navigation.m
% Builds Navigation.slx for Project Urdhyuth.
%
% Navigation owns the aircraft sensor models and publishes a typed
% UrdhyuthSensorBus. State estimation is intentionally kept in
% StateEstimator.slx.

scriptDir = fileparts(mfilename('fullpath'));
rootDir = fileparts(scriptDir);
run(fullfile(rootDir, 'Scripts', 'init.m')); 

model = 'Navigation';
modelFile = fullfile(scriptDir, 'Navigation.slx');

if bdIsLoaded(model)
    set_param(model, 'Dirty', 'off');
    close_system(model, 0);
end
if exist(modelFile, 'file')
    delete(modelFile);
end

new_system(model);
set_param(model, ...
    'SolverType', 'Fixed-step', ...
    'Solver', 'ode4', ...
    'FixedStep', 'Ts_nav', ...
    'StopTime', '60', ...
    'SignalLogging', 'on', ...
    'StrictBusMsg', 'ErrorLevel1');

addTopInport(model, 'TrueAccelBody', 1, [30 45 70 65], '3');
addTopInport(model, 'TrueGyroBody', 2, [30 105 70 125], '3');
addTopInport(model, 'TruePositionNED', 3, [30 190 70 210], '3');
addTopInport(model, 'TrueVelocityNED', 4, [30 250 70 270], '3');
addTopInport(model, 'TrueMagFieldBody', 5, [30 335 70 355], '3');
addTopInport(model, 'SimTime', 6, [30 430 70 450], '1');

add_block('simulink/Ports & Subsystems/Subsystem', [model '/IMU'], ...
    'Position', [150 35 340 145]);
buildImuSubsystem([model '/IMU']);

add_block('simulink/Ports & Subsystems/Subsystem', [model '/GPS'], ...
    'Position', [150 180 340 285]);
buildGpsSubsystem([model '/GPS']);

add_block('simulink/Ports & Subsystems/Subsystem', [model '/Barometer'], ...
    'Position', [150 300 340 365]);
buildBarometerSubsystem([model '/Barometer']);

add_block('simulink/Ports & Subsystems/Subsystem', [model '/Magnetometer'], ...
    'Position', [150 390 340 475]);
buildMagnetometerSubsystem([model '/Magnetometer']);

add_block('simulink/Signal Routing/Bus Creator', [model '/Sensor Bus'], ...
    'Position', [465 55 505 465], ...
    'Inputs', '22', ...
    'OutDataTypeStr', 'Bus: UrdhyuthSensorBus');

add_block('simulink/Sinks/Out1', [model '/SensorBus'], ...
    'Position', [620 245 665 265], ...
    'OutDataTypeStr', 'Bus: UrdhyuthSensorBus');
add_block('simulink/Sinks/Scope', [model '/IMU Scope'], ...
    'Position', [615 55 680 120], 'NumInputPorts', '2');
add_block('simulink/Sinks/Scope', [model '/GPS Baro Mag Scope'], ...
    'Position', [615 335 700 430], 'NumInputPorts', '3');

add_line(model, 'TrueAccelBody/1', 'IMU/1', 'autorouting', 'on');
add_line(model, 'TrueGyroBody/1', 'IMU/2', 'autorouting', 'on');
add_line(model, 'TruePositionNED/1', 'GPS/1', 'autorouting', 'on');
add_line(model, 'TrueVelocityNED/1', 'GPS/2', 'autorouting', 'on');
add_line(model, 'TruePositionNED/1', 'Barometer/1', 'autorouting', 'on');
add_line(model, 'TrueMagFieldBody/1', 'Magnetometer/1', 'autorouting', 'on');
addNamedLine(model, 'SimTime/1', 'Sensor Bus/22', sensorElementName(22));

for k = 1:7
    addNamedLine(model, sprintf('IMU/%d', k), sprintf('Sensor Bus/%d', k), sensorElementName(k));
end
for k = 1:8
    addNamedLine(model, sprintf('GPS/%d', k), sprintf('Sensor Bus/%d', k + 7), sensorElementName(k + 7));
end
addNamedLine(model, 'Barometer/1', 'Sensor Bus/16', sensorElementName(16));
addNamedLine(model, 'Barometer/2', 'Sensor Bus/17', sensorElementName(17));
for k = 1:4
    addNamedLine(model, sprintf('Magnetometer/%d', k), sprintf('Sensor Bus/%d', k + 17), sensorElementName(k + 17));
end

add_line(model, 'Sensor Bus/1', 'SensorBus/1', 'autorouting', 'on');
add_line(model, 'IMU/1', 'IMU Scope/1', 'autorouting', 'on');
add_line(model, 'IMU/4', 'IMU Scope/2', 'autorouting', 'on');
add_line(model, 'GPS/3', 'GPS Baro Mag Scope/1', 'autorouting', 'on');
add_line(model, 'Barometer/1', 'GPS Baro Mag Scope/2', 'autorouting', 'on');
add_line(model, 'Magnetometer/3', 'GPS Baro Mag Scope/3', 'autorouting', 'on');

save_system(model, modelFile);
disp(['Built ' modelFile]);

function addTopInport(model, name, port, pos, dims)
add_block('simulink/Sources/In1', [model '/' name], ...
    'Position', pos, ...
    'Port', num2str(port), ...
    'PortDimensions', dims);
end

function addNamedLine(model, src, dst, signalName)
lineHandle = add_line(model, src, dst, 'autorouting', 'on');
set_param(lineHandle, 'Name', signalName);
end

function name = sensorElementName(index)
names = { ...
    'imu_ax','imu_ay','imu_az','imu_p','imu_q','imu_r','imu_valid', ...
    'gps_pN','gps_pE','gps_pD','gps_vN','gps_vE','gps_vD','gps_fixType','gps_valid', ...
    'baro_alt','baro_valid', ...
    'mag_x','mag_y','mag_z','mag_valid', ...
    'sensor_time'};
name = names{index};
end

function buildImuSubsystem(ss)
deleteDefaultSubsystemContents(ss);
add_block('simulink/Sources/In1', [ss '/specific_force_body_mps2'], 'Position', [25 35 55 55], 'Port', '1');
add_block('simulink/Sources/In1', [ss '/body_rates_rps'], 'Position', [25 105 55 125], 'Port', '2');
add_block('simulink/Math Operations/Bias', [ss '/Accel Bias'], ...
    'Position', [105 25 155 65], 'Bias', 'P.nav.accel_bias');
add_block('simulink/Discontinuities/Saturation', [ss '/Accel Saturation'], ...
    'Position', [190 25 250 65], 'UpperLimit', '160', 'LowerLimit', '-160');
add_block('simulink/Signal Routing/Demux', [ss '/Accel Demux'], ...
    'Position', [285 15 315 80], 'Outputs', '3');
add_block('simulink/Math Operations/Bias', [ss '/Gyro Bias'], ...
    'Position', [105 100 155 140], 'Bias', 'P.nav.gyro_bias');
add_block('simulink/Discontinuities/Saturation', [ss '/Gyro Saturation'], ...
    'Position', [190 100 250 140], 'UpperLimit', '12', 'LowerLimit', '-12');
add_block('simulink/Signal Routing/Demux', [ss '/Gyro Demux'], ...
    'Position', [285 92 315 157], 'Outputs', '3');
add_block('simulink/Sources/Constant', [ss '/Valid'], ...
    'Position', [285 185 320 210], 'Value', 'true', 'OutDataTypeStr', 'boolean');
outNames = {'imu_ax','imu_ay','imu_az','imu_p','imu_q','imu_r'};
for k = 1:3
    add_block('simulink/Sinks/Out1', [ss '/' outNames{k}], ...
        'Position', [375 5 + 32*k 415 25 + 32*k], 'Port', num2str(k));
    add_line(ss, sprintf('Accel Demux/%d', k), sprintf('%s/1', outNames{k}), 'autorouting', 'on');
end
for k = 4:6
    add_block('simulink/Sinks/Out1', [ss '/' outNames{k}], ...
        'Position', [375 5 + 32*k 415 25 + 32*k], 'Port', num2str(k));
    add_line(ss, sprintf('Gyro Demux/%d', k - 3), sprintf('%s/1', outNames{k}), 'autorouting', 'on');
end
add_block('simulink/Sinks/Out1', [ss '/imu_valid'], ...
    'Position', [375 230 415 250], 'Port', '7');
add_line(ss, 'specific_force_body_mps2/1', 'Accel Bias/1', 'autorouting', 'on');
add_line(ss, 'Accel Bias/1', 'Accel Saturation/1', 'autorouting', 'on');
add_line(ss, 'Accel Saturation/1', 'Accel Demux/1', 'autorouting', 'on');
add_line(ss, 'body_rates_rps/1', 'Gyro Bias/1', 'autorouting', 'on');
add_line(ss, 'Gyro Bias/1', 'Gyro Saturation/1', 'autorouting', 'on');
add_line(ss, 'Gyro Saturation/1', 'Gyro Demux/1', 'autorouting', 'on');
add_line(ss, 'Valid/1', 'imu_valid/1', 'autorouting', 'on');
end

function buildGpsSubsystem(ss)
deleteDefaultSubsystemContents(ss);
add_block('simulink/Sources/In1', [ss '/position_NED_m'], 'Position', [25 35 55 55], 'Port', '1');
add_block('simulink/Sources/In1', [ss '/velocity_NED_mps'], 'Position', [25 105 55 125], 'Port', '2');
add_block('simulink/Math Operations/Bias', [ss '/Position Bias'], ...
    'Position', [105 25 155 65], 'Bias', 'P.nav.gps_pos_bias');
add_block('simulink/Signal Routing/Demux', [ss '/Position Demux'], ...
    'Position', [200 15 230 80], 'Outputs', '3');
add_block('simulink/Math Operations/Bias', [ss '/Velocity Bias'], ...
    'Position', [105 100 155 140], 'Bias', 'P.nav.gps_vel_bias');
add_block('simulink/Signal Routing/Demux', [ss '/Velocity Demux'], ...
    'Position', [200 92 230 157], 'Outputs', '3');
add_block('simulink/Sources/Constant', [ss '/Fix Type 3D'], ...
    'Position', [200 190 245 215], 'Value', 'uint8(3)', 'OutDataTypeStr', 'uint8');
add_block('simulink/Sources/Constant', [ss '/Valid'], ...
    'Position', [200 235 245 260], 'Value', 'true', 'OutDataTypeStr', 'boolean');
outNames = {'gps_pN','gps_pE','gps_pD','gps_vN','gps_vE','gps_vD'};
for k = 1:3
    add_block('simulink/Sinks/Out1', [ss '/' outNames{k}], ...
        'Position', [320 5 + 32*k 360 25 + 32*k], 'Port', num2str(k));
    add_line(ss, sprintf('Position Demux/%d', k), sprintf('%s/1', outNames{k}), 'autorouting', 'on');
end
for k = 4:6
    add_block('simulink/Sinks/Out1', [ss '/' outNames{k}], ...
        'Position', [320 5 + 32*k 360 25 + 32*k], 'Port', num2str(k));
    add_line(ss, sprintf('Velocity Demux/%d', k - 3), sprintf('%s/1', outNames{k}), 'autorouting', 'on');
end
add_block('simulink/Sinks/Out1', [ss '/gps_fixType'], ...
    'Position', [320 230 360 250], 'Port', '7');
add_block('simulink/Sinks/Out1', [ss '/gps_valid'], ...
    'Position', [320 270 360 290], 'Port', '8');
add_line(ss, 'position_NED_m/1', 'Position Bias/1', 'autorouting', 'on');
add_line(ss, 'Position Bias/1', 'Position Demux/1', 'autorouting', 'on');
add_line(ss, 'velocity_NED_mps/1', 'Velocity Bias/1', 'autorouting', 'on');
add_line(ss, 'Velocity Bias/1', 'Velocity Demux/1', 'autorouting', 'on');
add_line(ss, 'Fix Type 3D/1', 'gps_fixType/1', 'autorouting', 'on');
add_line(ss, 'Valid/1', 'gps_valid/1', 'autorouting', 'on');
end

function buildBarometerSubsystem(ss)
deleteDefaultSubsystemContents(ss);
add_block('simulink/Sources/In1', [ss '/position_NED_m'], 'Position', [25 45 55 65], 'Port', '1');
add_block('simulink/Signal Routing/Demux', [ss '/Position Demux'], ...
    'Position', [110 25 140 95], 'Outputs', '3');
add_block('simulink/Math Operations/Gain', [ss '/NED Down to Altitude'], ...
    'Position', [185 70 235 100], 'Gain', '-1');
add_block('simulink/Math Operations/Bias', [ss '/Baro Bias'], ...
    'Position', [270 70 320 100], 'Bias', 'P.nav.baro_bias');
add_block('simulink/Sources/Constant', [ss '/Valid'], ...
    'Position', [270 130 305 155], 'Value', 'true', 'OutDataTypeStr', 'boolean');
add_block('simulink/Sinks/Out1', [ss '/baro_alt'], 'Position', [365 35 405 55], 'Port', '1');
add_block('simulink/Sinks/Out1', [ss '/baro_valid'], 'Position', [365 85 405 105], 'Port', '2');
add_line(ss, 'position_NED_m/1', 'Position Demux/1', 'autorouting', 'on');
add_line(ss, 'Position Demux/3', 'NED Down to Altitude/1', 'autorouting', 'on');
add_line(ss, 'NED Down to Altitude/1', 'Baro Bias/1', 'autorouting', 'on');
add_line(ss, 'Baro Bias/1', 'baro_alt/1', 'autorouting', 'on');
add_line(ss, 'Valid/1', 'baro_valid/1', 'autorouting', 'on');
end

function buildMagnetometerSubsystem(ss)
deleteDefaultSubsystemContents(ss);
add_block('simulink/Sources/In1', [ss '/mag_field_body'], 'Position', [25 45 55 65], 'Port', '1');
add_block('simulink/Math Operations/Bias', [ss '/Mag Bias'], ...
    'Position', [115 40 170 70], ...
    'Bias', 'P.nav.mag_bias');
add_block('simulink/Signal Routing/Demux', [ss '/Mag Demux'], ...
    'Position', [215 25 245 95], ...
    'Outputs', '3');
add_block('simulink/Sources/Constant', [ss '/Valid'], ...
    'Position', [215 130 250 155], ...
    'Value', 'true', ...
    'OutDataTypeStr', 'boolean');
outNames = {'mag_x','mag_y','mag_z'};
for k = 1:numel(outNames)
    add_block('simulink/Sinks/Out1', [ss '/' outNames{k}], ...
        'Position', [320 10 + 38*k 360 30 + 38*k], 'Port', num2str(k));
    add_line(ss, sprintf('Mag Demux/%d', k), sprintf('%s/1', outNames{k}), 'autorouting', 'on');
end
add_block('simulink/Sinks/Out1', [ss '/mag_valid'], ...
    'Position', [320 145 360 165], 'Port', '4');
add_line(ss, 'mag_field_body/1', 'Mag Bias/1', 'autorouting', 'on');
add_line(ss, 'Mag Bias/1', 'Mag Demux/1', 'autorouting', 'on');
add_line(ss, 'Valid/1', 'mag_valid/1', 'autorouting', 'on');
end

function setMatlabFunctionScript(blockPath, code)
root = sfroot;
chart = root.find('-isa', 'Stateflow.EMChart', 'Path', blockPath);
if isempty(chart)
    error('Unable to find MATLAB Function chart at %s.', blockPath);
end
chart.Script = char(code);
end

function deleteDefaultSubsystemContents(ss)
try
    delete_line(ss, 'In1/1', 'Out1/1');
catch
end
for blockName = ["In1", "Out1"]
    blockPath = [ss '/' char(blockName)];
    if ~isempty(find_system(ss, 'SearchDepth', 1, 'Name', char(blockName)))
        delete_block(blockPath);
    end
end
end
