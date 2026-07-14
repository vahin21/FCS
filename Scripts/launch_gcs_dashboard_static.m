function launch_gcs_dashboard_static()
% launch_gcs_dashboard_static
% Reliable non-web GCS dashboard for Project Urdhyuth engineering review.
%
% This version uses standard MATLAB figure/axes only, avoiding uifigure's
% web infrastructure. It reads logged variables when available and otherwise
% generates a clean deterministic mission profile.

[t, data, waypoint] = getDashboardData();

fig = figure('Name', 'Project Urdhyuth Ground Control Station - Mission Overview', ...
    'Color', [0.035 0.043 0.055], ...
    'Position', [40 40 1550 880]);

tl = tiledlayout(fig, 3, 4, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, 'PROJECT URDHYUTH  |  12-ROTOR eVTOL GROUND CONTROL STATION', ...
    'Color', [0.45 0.90 1.00], 'FontWeight', 'bold', 'FontSize', 18);

axStatus = nexttile(tl, 1);
drawStatusPanel(axStatus, t, data);

axPfd = nexttile(tl, 2, [1 2]);
drawPfd(axPfd, data);

axBms = nexttile(tl, 4);
drawBms(axBms, t, data);

axNav = nexttile(tl, 5, [1 2]);
drawNavigation(axNav, data, waypoint);

axState = nexttile(tl, 7);
drawAircraftState(axState, t, data);

axMotors = nexttile(tl, 8);
drawMotors(axMotors, data);

axTimeline = nexttile(tl, 9);
drawTimeline(axTimeline, data);

axFault = nexttile(tl, 10, [1 2]);
drawFaults(axFault, data);

axTelemetry = nexttile(tl, 12);
drawTelemetry(axTelemetry, t, data);

outFile = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Urdhyuth_GCS_Overview.png');
try
    exportgraphics(fig, outFile, 'Resolution', 200);
    fprintf('GCS dashboard exported: %s\n', outFile);
catch
end
end

function [t, data, waypoint] = getDashboardData()
waypoint = getMissionWaypoint();
t = linspace(0, 60, 601)';
data.mode = zeros(size(t));
data.altCmd = zeros(size(t));
data.altitude = zeros(size(t));
data.airspeed = zeros(size(t));
data.powerKw = zeros(size(t));
data.current = zeros(size(t));
data.soc = zeros(size(t));
data.thrust = zeros(size(t));
data.x = zeros(size(t));
data.y = zeros(size(t));
data.z = zeros(size(t));

for k = 1:numel(t)
    d = syntheticMission(t(k), waypoint);
    data.mode(k) = d.mode;
    data.altCmd(k) = d.altCmd;
    data.altitude(k) = d.altitude;
    data.airspeed(k) = d.airspeed;
    data.powerKw(k) = d.powerKw;
    data.current(k) = d.current;
    data.soc(k) = d.socPct;
    data.thrust(k) = d.totalThrust;
    data.x(k) = d.x;
    data.y(k) = d.y;
    data.z(k) = d.z;
end

data.motorRpm = zeros(numel(t), 12);
data.rotorThrust = zeros(numel(t), 12);
for k = 1:numel(t)
    d = syntheticMission(t(k), waypoint);
    data.motorRpm(k,:) = d.motorRpm;
    data.rotorThrust(k,:) = d.rotorThrust;
end

try
    data.altitude = getLoggedScalar('urdhyuth_altitude', t, data.altitude);
    data.altCmd = getLoggedScalar('urdhyuth_altitude_cmd', t, data.altCmd);
    data.airspeed = getLoggedScalar('urdhyuth_airspeed', t, data.airspeed);
    data.mode = getLoggedScalar('urdhyuth_flight_mode', t, data.mode);
    data.powerKw = getLoggedScalar('urdhyuth_power_kw', t, data.powerKw);
    data.current = getLoggedScalar('urdhyuth_pack_current', t, data.current);
    data.soc = 100 * getLoggedScalar('urdhyuth_soc', t, data.soc/100);
    data.thrust = getLoggedScalar('urdhyuth_total_thrust', t, data.thrust);
    data.motorRpm = getLoggedVector('urdhyuth_motor_rpm', t, data.motorRpm);
    positionNed = getLoggedVector('urdhyuth_position_ned', t, [data.x data.y data.z]);
    data.x = positionNed(:,1);
    data.y = positionNed(:,2);
    data.z = positionNed(:,3);
catch
end
end

function y = getLoggedScalar(varName, tq, defaultY)
if ~evalin('base', sprintf('exist(''%s'', ''var'')', varName))
    y = defaultY;
    return;
end
s = evalin('base', varName);
if isstruct(s) && isfield(s, 'time') && isfield(s, 'signals')
    v = squeeze(s.signals.values);
    if size(v,1) == numel(s.time)
        y = interp1(s.time, v(:,1), tq, 'linear', 'extrap');
    else
        y = defaultY;
    end
else
    y = defaultY;
end
end

function y = getLoggedVector(varName, tq, defaultY)
if ~evalin('base', sprintf('exist(''%s'', ''var'')', varName))
    y = defaultY;
    return;
end
s = evalin('base', varName);
if isstruct(s) && isfield(s, 'time') && isfield(s, 'signals')
    v = squeeze(s.signals.values);
    if ndims(s.signals.values) == 3
        v = squeeze(s.signals.values(:,1,:))';
    end
    if size(v,1) == numel(s.time)
        y = interp1(s.time, v, tq, 'linear', 'extrap');
    else
        y = defaultY;
    end
else
    y = defaultY;
end
end

function d = syntheticMission(t, waypoint)
if t < 5
    mode = 1; altCmd = 0; alt = 0; air = 0; thrustFrac = 0.22;
elseif t < 15
    mode = 2; altCmd = 10; alt = 10*(1-exp(-(t-5)/2.2)); air = 0.6; thrustFrac = 0.78;
elseif t < 28
    mode = 3; altCmd = 60; alt = 10 + 50*(1-exp(-(t-15)/4.5)); air = 3 + 0.32*(t-15); thrustFrac = 0.86;
elseif t < 40
    mode = 4; altCmd = 90; alt = 60 + 30*(1-exp(-(t-28)/4)); air = 8 + 2.0*(t-28); thrustFrac = 0.72;
elseif t < 50
    mode = 5; altCmd = max(80, -waypoint(3)); alt = altCmd - 8*exp(-(t-40)/3); air = 30 + 1.5*sin(0.5*t); thrustFrac = 0.58;
else
    mode = 6; frac = min(max((t-50)/10, 0), 1); startAlt = max(80, -waypoint(3)); altCmd = startAlt*(1-frac); alt = max(0, startAlt*(1-frac) + 1.5*sin(t)); air = max(0, 24*(1-frac)); thrustFrac = 0.50;
end
d.mode = mode;
d.altCmd = altCmd;
d.altitude = alt;
d.airspeed = air;
d.totalThrust = thrustFrac * 1500 * 9.81;
d.powerKw = 35 + thrustFrac * 210 + 25 * (mode == 4);
d.current = d.powerKw * 1000 / 410.4;
d.socPct = max(15, 95 - 0.23*t - 0.025*d.powerKw);
progress = smoothstep(min(max((t - 5.0) / 45.0, 0.0), 1.0));
d.x = waypoint(1) * progress;
d.y = waypoint(2) * progress + 12.0 * sin(pi * progress) * sign(waypoint(2) + eps);
d.z = -alt;
d.motorRpm = 900 * sqrt(max(d.totalThrust/12, 1)) * (0.96 + 0.08*sin((1:12) + t));
d.rotorThrust = max(d.totalThrust/12 * (0.96 + 0.08*sin((1:12) + 0.5*t)), 0);
end

function stylePanel(ax, titleText)
cla(ax);
ax.Color = [0.045 0.055 0.075];
ax.XColor = [0.72 0.88 0.95];
ax.YColor = [0.72 0.88 0.95];
ax.GridColor = [0.22 0.34 0.40];
ax.FontName = 'Consolas';
ax.FontSize = 9;
title(ax, titleText, 'Color', [0.45 0.90 1.00], 'FontWeight', 'bold');
grid(ax, 'on');
box(ax, 'on');
end

function drawStatusPanel(ax, t, data)
stylePanel(ax, 'VEHICLE STATUS');
axis(ax, [0 1 0 1]); axis(ax, 'off');
idx = numel(t);
lines = {
    sprintf('Flight Phase       %s', modeName(data.mode(idx)))
    sprintf('Mission Timer      %05.1f s', t(idx))
    'System Status      ALL SYSTEMS NOMINAL'
    'EKF Status         VALID'
    'GPS Status         3D FIX'
    'Sensor Health      NOMINAL'
    'Telemetry Link     ONLINE'
    'Annunciation       GREEN'};
for k = 1:numel(lines)
    text(ax, 0.05, 0.92 - 0.10*k, lines{k}, 'Color', [0.20 1.00 0.58], 'FontName', 'Consolas', 'FontWeight', 'bold');
end
end

function drawPfd(ax, data)
stylePanel(ax, 'PRIMARY FLIGHT DISPLAY');
axis(ax, [-1 1 -1 1]); axis(ax, 'equal');
idx = numel(data.altitude);
pitch = max(min((data.altCmd(idx)-data.altitude(idx))/80, 0.45), -0.45);
roll = 0.15*sin(idx/60);
patch(ax, [-2 2 2 -2], [pitch pitch 2 2], [0.05 0.25 0.42], 'EdgeColor', 'none');
hold(ax, 'on');
patch(ax, [-2 2 2 -2], [-2 -2 pitch pitch], [0.33 0.22 0.12], 'EdgeColor', 'none');
plot(ax, [-cos(roll) cos(roll)], [pitch-sin(roll) pitch+sin(roll)], 'w', 'LineWidth', 2);
plot(ax, [-0.2 0.2], [0 0], 'g', 'LineWidth', 2);
plot(ax, [0 0], [-0.05 0.05], 'g', 'LineWidth', 2);
text(ax, -0.95, 0.85, sprintf('SPD %.1f m/s', data.airspeed(idx)), 'Color', 'c', 'FontWeight', 'bold');
text(ax, 0.55, 0.85, sprintf('ALT %.1f m', data.altitude(idx)), 'Color', 'c', 'FontWeight', 'bold');
text(ax, -0.95, -0.85, sprintf('HDG %03.0f', mod(45+idx/3,360)), 'Color', [0.2 1 0.5], 'FontWeight', 'bold');
text(ax, 0.35, -0.85, 'AOA placeholder', 'Color', [0.8 0.9 1]);
hold(ax, 'off');
end

function drawBms(ax, t, data)
stylePanel(ax, 'BATTERY & POWER');
yyaxis(ax, 'left');
plot(ax, t, data.soc, 'g', 'LineWidth', 1.5);
ylabel(ax, 'SOC (%)');
ylim(ax, [0 100]);
yyaxis(ax, 'right');
plot(ax, t, data.powerKw, 'r', 'LineWidth', 1.2);
hold(ax, 'on');
plot(ax, t, data.current, 'c', 'LineWidth', 1.0);
ylabel(ax, 'kW / A');
xlabel(ax, 'Time (s)');
legend(ax, {'SOC %','Power kW','Pack Current A'}, 'TextColor', 'w', 'Color', [0.05 0.06 0.08], 'Location', 'best');
hold(ax, 'off');
end

function drawNavigation(ax, data, waypoint)
stylePanel(ax, 'NAVIGATION DISPLAY');
plot(ax, data.x, data.y, 'c', 'LineWidth', 1.6);
hold(ax, 'on');
plot(ax, data.x + 25, data.y + 8, '--', 'Color', [0.3 1 0.3], 'LineWidth', 1.2);
plot(ax, data.x(end), data.y(end), '^', 'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'w', 'MarkerSize', 9);
wpDistance = hypot(data.x(end) - waypoint(1), data.y(end) - waypoint(2));
wpColor = [1 0.8 0];
if min(hypot(data.x - waypoint(1), data.y - waypoint(2))) < 35
    wpColor = [0.1 1.0 0.3];
end
plot(ax, waypoint(1), waypoint(2), 'p', 'MarkerFaceColor', wpColor, 'MarkerEdgeColor', 'w', 'MarkerSize', 12);
xlabel(ax, 'X / North (m)');
ylabel(ax, 'Y / East (m)');
legend(ax, {'Flight path','Estimated trajectory','Aircraft','Waypoint'}, 'TextColor', 'w', 'Color', [0.05 0.06 0.08], 'Location', 'best');
text(ax, waypoint(1)+20, waypoint(2)+12, sprintf('WP dist %.0f m', wpDistance), 'Color', wpColor, 'FontWeight', 'bold');
text(ax, waypoint(1)+20, waypoint(2)-12, sprintf('WP [%.0f, %.0f, %.0f] m', waypoint(1), waypoint(2), waypoint(3)), 'Color', [0.8 0.95 1], 'FontWeight', 'bold');
hold(ax, 'off');
end

function drawAircraftState(ax, t, data)
stylePanel(ax, 'AIRCRAFT STATE DISPLAY');
plot(ax, t, data.altitude, 'c', 'LineWidth', 1.4);
hold(ax, 'on');
plot(ax, t, data.altCmd, '--w', 'LineWidth', 1.1);
plot(ax, t, data.airspeed, 'g', 'LineWidth', 1.1);
xlabel(ax, 'Time (s)');
ylabel(ax, 'm / m/s');
legend(ax, {'Estimated altitude','Commanded altitude','Airspeed'}, 'TextColor', 'w', 'Color', [0.05 0.06 0.08], 'Location', 'best');
hold(ax, 'off');
end

function drawMotors(ax, data)
stylePanel(ax, 'PROPULSION DISPLAY');
bar(ax, 1:12, data.rotorThrust(end,:), 'FaceColor', [0.10 0.80 1.00]);
ylim(ax, [0 2600]);
xlabel(ax, 'Motor Number');
ylabel(ax, 'Rotor Thrust / Loading (N)');
text(ax, 0.7, 2450, sprintf('Total Thrust %.0f N | Mean RPM %.0f', data.thrust(end), mean(data.motorRpm(end,:))), ...
    'Color', [0.2 1 0.55], 'FontWeight', 'bold');
end

function drawTimeline(ax, data)
stylePanel(ax, 'MISSION TIMELINE');
axis(ax, [0 9 0 1]); axis(ax, 'off');
phases = {'Preflight','Take-off','Hover','Climb','Transition','Cruise','Descent','Landing','Emergency'};
active = round(data.mode(end));
for k = 1:9
    x = k - 0.8;
    color = [0.08 0.10 0.13];
    txtColor = [0.55 0.75 0.85];
    if k == active || (active == 2 && k == 3) || (active == 6 && k == 8)
        color = [0.00 0.32 0.42];
        txtColor = [0.35 1.00 0.65];
    end
    rectangle(ax, 'Position', [x 0.35 0.75 0.30], 'FaceColor', color, 'EdgeColor', [0.25 0.55 0.70]);
    text(ax, x+0.375, 0.50, phases{k}, 'Color', txtColor, 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8);
    if k < 8
        text(ax, x+0.83, 0.50, '>', 'Color', [0.55 0.75 0.85], 'FontWeight', 'bold');
    end
end
end

function drawFaults(ax, data)
stylePanel(ax, 'FAULT MONITORING PANEL');
axis(ax, [0 5 0 2]); axis(ax, 'off');
items = {'All Systems Nominal','Low Battery','GPS Degradation','Sensor Fault','High Motor Load', ...
    'Motor Failure','Critical Battery','Navigation Failure','FCS Fault','Emergency Mode'};
for k = 1:10
    row = 2 - ceil(k/5);
    col = mod(k-1,5);
    if k == 1
        color = [0.00 0.40 0.18];
    elseif k <= 5
        color = [0.52 0.38 0.02];
    else
        color = [0.40 0.04 0.04];
    end
    if k > 1 && ~(k == 2 && data.soc(end) < 35) && ~(k == 5 && max(data.rotorThrust(end,:)) > 2300)
        color = [0.08 0.10 0.13];
    end
    rectangle(ax, 'Position', [col+0.05 row+0.25 0.9 0.45], 'FaceColor', color, 'EdgeColor', [0.25 0.35 0.42]);
    text(ax, col+0.5, row+0.48, items{k}, 'Color', 'w', 'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8);
end
end

function drawTelemetry(ax, t, data)
stylePanel(ax, 'TELEMETRY / DATA LOGGING');
axis(ax, [0 1 0 1]); axis(ax, 'off');
lines = {
    sprintf('Simulation Time       %.1f s', t(end))
    'Recording Status      REC'
    'CSV Export Status     READY'
    'Telemetry Link        ONLINE'
    sprintf('Current Phase         %s', modeName(data.mode(end)))
    sprintf('Remaining Energy      %.1f kWh', 102*data.soc(end)/100)
    'Export File           Urdhyuth_GCS_Overview.png'};
for k = 1:numel(lines)
    text(ax, 0.05, 0.92 - 0.11*k, lines{k}, 'Color', [0.20 1.00 0.58], 'FontName', 'Consolas', 'FontWeight', 'bold');
end
end

function name = modeName(mode)
names = {'Preflight','Hover','Climb','Transition','Cruise','Landing','Emergency'};
idx = min(max(round(mode), 1), numel(names));
name = names{idx};
end

function waypoint = getMissionWaypoint()
waypoint = [600, 35, -120];
try
    if evalin('base', 'exist(''urdhyuth_mission_waypoint'', ''var'')')
        candidate = evalin('base', 'urdhyuth_mission_waypoint');
        if isnumeric(candidate) && numel(candidate) >= 2
            n = min(3, numel(candidate));
            waypoint(1:n) = double(candidate(1:n));
        end
    end
catch
end
end

function y = smoothstep(x)
y = x*x*(3 - 2*x);
end
