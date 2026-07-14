%% build_telemetry.m
% Builds Telemetry.slx for Project Urdhyuth.

scriptDir = fileparts(mfilename('fullpath'));
rootDir = fileparts(scriptDir);
run(fullfile(rootDir, 'Scripts', 'init.m'));

model = 'Telemetry';
modelFile = fullfile(scriptDir, 'Telemetry.slx');
if bdIsLoaded(model)
    set_param(model, 'Dirty', 'off');
    close_system(model, 0);
end
if exist(modelFile, 'file')
    delete(modelFile);
end

new_system(model);
set_param(model, 'SolverType', 'Fixed-step', 'Solver', 'ode4', ...
    'FixedStep', 'Ts_nav', 'StopTime', '60', 'SignalLogging', 'on');

add_block('simulink/Sources/In1', [model '/EstimatedNavBus'], ...
    'Position', [35 60 85 80], 'Port', '1', ...
    'OutDataTypeStr', 'Bus: UrdhyuthNavBus');
add_block('simulink/Sources/In1', [model '/BatteryStatusBus'], ...
    'Position', [35 155 85 175], 'Port', '2', ...
    'OutDataTypeStr', 'Bus: UrdhyuthBatteryBus');
add_block('simulink/Sources/In1', [model '/FlightMode'], ...
    'Position', [35 245 85 265], 'Port', '3');
add_block('simulink/Sources/In1', [model '/MotorRPM'], ...
    'Position', [35 330 85 350], 'Port', '4', 'PortDimensions', '12');

add_block('simulink/Signal Routing/Bus Selector', [model '/Nav Select'], ...
    'Position', [150 35 220 125], ...
    'OutputSignals', 'altitude,airspeed,heading,roll,pitch,yaw,nav_valid');
add_block('simulink/Signal Routing/Bus Selector', [model '/Battery Select'], ...
    'Position', [150 145 220 225], ...
    'OutputSignals', 'soc,pack_voltage,pack_current,power_kw,battery_warning');

add_block('simulink/Sinks/Scope', [model '/Flight Display'], ...
    'Position', [335 45 435 145], 'NumInputPorts', '6');
add_block('simulink/Sinks/Scope', [model '/Power Display'], ...
    'Position', [335 185 435 285], 'NumInputPorts', '4');
add_block('simulink/Sinks/Scope', [model '/Motor RPM Display'], ...
    'Position', [335 325 435 385], 'NumInputPorts', '1');
add_block('simulink/Sinks/Display', [model '/Mode Display'], ...
    'Position', [335 430 405 460]);
add_block('simulink/Sinks/Display', [model '/Warning Display'], ...
    'Position', [520 430 595 460]);

add_line(model, 'EstimatedNavBus/1', 'Nav Select/1', 'autorouting', 'on');
add_line(model, 'BatteryStatusBus/1', 'Battery Select/1', 'autorouting', 'on');
for k = 1:6
    add_line(model, sprintf('Nav Select/%d', k), sprintf('Flight Display/%d', k), 'autorouting', 'on');
end
for k = 1:4
    add_line(model, sprintf('Battery Select/%d', k), sprintf('Power Display/%d', k), 'autorouting', 'on');
end
add_line(model, 'MotorRPM/1', 'Motor RPM Display/1', 'autorouting', 'on');
add_line(model, 'FlightMode/1', 'Mode Display/1', 'autorouting', 'on');
add_line(model, 'Battery Select/5', 'Warning Display/1', 'autorouting', 'on');

save_system(model, modelFile);
disp(['Built ' modelFile]);
