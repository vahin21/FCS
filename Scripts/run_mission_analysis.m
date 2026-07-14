%% run_mission_analysis.m
% Build, validate, simulate, and plot key Project Urdhyuth outputs.
%
% Use this for integrated mission analysis runs.

rootDir = fileparts(fileparts(mfilename('fullpath')));
cd(rootDir);

run(fullfile(rootDir, 'Scripts', 'build_all_models.m'));
run(fullfile(rootDir, 'Scripts', 'validate_all_models.m'));

open_system(fullfile(rootDir, 'Main', 'Urdhyuth.slx'));
simOut = sim('Urdhyuth', 'StopTime', '60');

assignin('base', 'urdhyuth_simOut', simOut);

if evalin('base', 'exist(''urdhyuth_pack_current'', ''var'')')
    packCurrent = evalin('base', 'urdhyuth_pack_current');
    flightMode = evalin('base', 'urdhyuth_flight_mode');
    forceMoment = evalin('base', 'urdhyuth_force_moment');
    motorRpm = evalin('base', 'urdhyuth_motor_rpm');
    altitude = evalin('base', 'urdhyuth_altitude');
    altitudeCmd = evalin('base', 'urdhyuth_altitude_cmd');
    airspeed = evalin('base', 'urdhyuth_airspeed');
    totalThrust = evalin('base', 'urdhyuth_total_thrust');
    powerKw = evalin('base', 'urdhyuth_power_kw');
    soc = evalin('base', 'urdhyuth_soc');
    positionNed = evalin('base', 'urdhyuth_position_ned');

    figure('Name', 'Project Urdhyuth Mission Profile Outputs');

    subplot(3,2,1);
    plot(altitude.time, altitude.signals.values, 'b', 'LineWidth', 1.4);
    hold on;
    plot(altitudeCmd.time, altitudeCmd.signals.values, '--k', 'LineWidth', 1.2);
    grid on;
    xlabel('Time (s)');
    ylabel('Altitude (m)');
    title('Altitude Tracking');
    legend({'Estimated altitude','Commanded altitude'}, 'Location', 'best');

    subplot(3,2,2);
    stairs(flightMode.time, flightMode.signals.values, 'm', 'LineWidth', 1.5);
    grid on;
    xlabel('Time (s)');
    ylabel('Mode');
    title('Mission Phase');
    yticks(1:7);
    yticklabels({'Preflight','Hover','Climb','Transition','Cruise','Landing','Emergency'});

    subplot(3,2,3);
    plot(totalThrust.time, totalThrust.signals.values, 'LineWidth', 1.3);
    grid on;
    xlabel('Time (s)');
    ylabel('Thrust (N)');
    title('Total Thrust Command');

    subplot(3,2,4);
    plot(powerKw.time, powerKw.signals.values, 'r', 'LineWidth', 1.3);
    hold on;
    plot(packCurrent.time, packCurrent.signals.values, 'c', 'LineWidth', 1.1);
    grid on;
    xlabel('Time (s)');
    ylabel('Power / Current');
    title('Power Usage');
    legend({'Power (kW)','Pack current (A)'}, 'Location', 'best');

    subplot(3,2,5);
    plot(airspeed.time, airspeed.signals.values, 'g', 'LineWidth', 1.2);
    grid on;
    xlabel('Time (s)');
    ylabel('Airspeed (m/s)');
    title('Airspeed / Transition Indicator');

    subplot(3,2,6);
    plot(motorRpm.time, motorRpm.signals.values, 'LineWidth', 1.0);
    hold on;
    plot(soc.time, 100 * soc.signals.values, 'k', 'LineWidth', 1.4);
    grid on;
    xlabel('Time (s)');
    ylabel('RPM / SOC (%)');
    title('Rotor RPM and Battery SOC');
    legend({'Rotor 1','Rotor 2','Rotor 3','Rotor 4','Rotor 5','Rotor 6','Rotor 7','Rotor 8','Rotor 9','Rotor 10','Rotor 11','Rotor 12','SOC (%)'}, 'Location', 'best');

    waypoint = evalin('base', 'urdhyuth_mission_waypoint');
    figure('Name', 'Project Urdhyuth Waypoint Navigation');
    plot(positionNed.signals.values(:,1), positionNed.signals.values(:,2), 'c', 'LineWidth', 1.6);
    hold on;
    plot(waypoint(1), waypoint(2), 'p', 'MarkerSize', 14, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'k');
    grid on;
    axis equal;
    xlabel('X / North (m)');
    ylabel('Y / East (m)');
    title(sprintf('Waypoint Navigation to [%.0f, %.0f, %.0f] m', waypoint(1), waypoint(2), waypoint(3)));
    legend({'Estimated flight path','Waypoint'}, 'Location', 'best');
end

disp('Mission analysis complete. Key outputs are in the base workspace:');
disp('  urdhyuth_simOut');
disp('  urdhyuth_force_moment');
disp('  urdhyuth_pack_current');
disp('  urdhyuth_flight_mode');
disp('  urdhyuth_motor_rpm');
disp('  urdhyuth_altitude');
disp('  urdhyuth_altitude_cmd');
disp('  urdhyuth_airspeed');
disp('  urdhyuth_total_thrust');
disp('  urdhyuth_power_kw');
disp('  urdhyuth_soc');
disp('  urdhyuth_position_ned');

disp('Launching Project Urdhyuth static GCS dashboard...');
launch_gcs_dashboard_static;
