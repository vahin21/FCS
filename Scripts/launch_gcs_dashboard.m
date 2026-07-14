function app = launch_gcs_dashboard()
% launch_gcs_dashboard
% Professional MATLAB UI Ground Control Station for Project Urdhyuth.
%
% Usage:
%   cd('C:\Users\Vahin Singh\Desktop\Project Urdyuth\Urdhyuth_Project_Structure')
%   run('Scripts\init.m')
%   app = launch_gcs_dashboard;
%
% The dashboard reads Project Urdhyuth logged workspace variables when they
% exist and otherwise animates a deterministic mission profile for
% engineering review.

app = struct();
app.rootDir = fileparts(fileparts(mfilename('fullpath')));
app.startWallClock = tic;
app.recording = true;
app.telemetryOnline = true;
app.csvExported = false;
app.history.t = [];
app.history.alt = [];
app.history.cmdAlt = [];
app.history.speed = [];
app.history.x = [];
app.history.y = [];
app.history.z = [];

app.fig = uifigure('Name', 'Project Urdhyuth Ground Control Station', ...
    'Color', [0.035 0.043 0.055], ...
    'Position', [40 40 1560 900]);

mainGrid = uigridlayout(app.fig, [3 3]);
mainGrid.RowHeight = {'1x','1.12x',170};
mainGrid.ColumnWidth = {360,'1.55x',400};
mainGrid.Padding = [12 12 12 12];
mainGrid.RowSpacing = 10;
mainGrid.ColumnSpacing = 10;
mainGrid.BackgroundColor = [0.035 0.043 0.055];

app.panels.status = makePanel(mainGrid, 'VEHICLE STATUS');
app.panels.pfd = makePanel(mainGrid, 'PRIMARY FLIGHT DISPLAY');
app.panels.bms = makePanel(mainGrid, 'BATTERY & POWER');
app.panels.nav = makePanel(mainGrid, 'NAVIGATION DISPLAY');
app.panels.state = makePanel(mainGrid, 'AIRCRAFT STATES');
app.panels.motors = makePanel(mainGrid, '12-ROTOR PROPULSION');
app.panels.timeline = makePanel(mainGrid, 'MISSION TIMELINE');
app.panels.faults = makePanel(mainGrid, 'FAULT MONITORING');
app.panels.telemetry = makePanel(mainGrid, 'TELEMETRY / DATA LOGGING');

app.panels.status.Layout.Row = 1; app.panels.status.Layout.Column = 1;
app.panels.pfd.Layout.Row = 1; app.panels.pfd.Layout.Column = 2;
app.panels.bms.Layout.Row = 1; app.panels.bms.Layout.Column = 3;
app.panels.state.Layout.Row = 2; app.panels.state.Layout.Column = 1;
app.panels.nav.Layout.Row = 2; app.panels.nav.Layout.Column = 2;
app.panels.motors.Layout.Row = 2; app.panels.motors.Layout.Column = 3;
app.panels.timeline.Layout.Row = 3; app.panels.timeline.Layout.Column = 1;
app.panels.faults.Layout.Row = 3; app.panels.faults.Layout.Column = 2;
app.panels.telemetry.Layout.Row = 3; app.panels.telemetry.Layout.Column = 3;

app = buildVehicleStatus(app);
app = buildPfd(app);
app = buildBms(app);
app = buildNavigation(app);
app = buildAircraftState(app);
app = buildMotors(app);
app = buildTimeline(app);
app = buildFaults(app);
app = buildTelemetry(app);

app.timer = timer('ExecutionMode', 'fixedSpacing', ...
    'Period', 0.20, ...
    'TimerFcn', @(~,~) updateDashboard(app.fig));
setappdata(app.fig, 'gcsApp', app);
app.fig.CloseRequestFcn = @(src,~) closeDashboard(src);
start(app.timer);

updateDashboard(app.fig);
end

function panel = makePanel(parent, titleText)
panel = uipanel(parent, ...
    'Title', titleText, ...
    'ForegroundColor', [0.50 0.86 1.00], ...
    'BackgroundColor', [0.065 0.080 0.105], ...
    'BorderType', 'line', ...
    'HighlightColor', [0.12 0.36 0.55], ...
    'FontWeight', 'bold', ...
    'FontSize', 13);
end

function app = buildVehicleStatus(app)
g = uigridlayout(app.panels.status, [9 2]);
g.RowHeight = {28,28,28,28,28,28,28,28,'1x'};
g.ColumnWidth = {150,'1x'};
g.Padding = [12 12 12 8];
g.BackgroundColor = app.panels.status.BackgroundColor;

app.lbl.mode = valueLabel(g, 'Flight Phase', 'PREFLIGHT');
app.lbl.timer = valueLabel(g, 'Mission Timer', '00:00.0');
app.lbl.system = valueLabel(g, 'System Status', 'NOMINAL');
app.lbl.ekf = valueLabel(g, 'EKF Status', 'VALID');
app.lbl.gps = valueLabel(g, 'GPS Status', '3D FIX');
app.lbl.sensor = valueLabel(g, 'Sensor Health', 'NOMINAL');
app.lbl.link = valueLabel(g, 'Telemetry Link', 'ONLINE');
app.lbl.message = valueLabel(g, 'Annunciation', 'ALL SYSTEMS NOMINAL');
end

function app = buildPfd(app)
g = uigridlayout(app.panels.pfd, [2 3]);
g.RowHeight = {'1x',92};
g.ColumnWidth = {95,'1x',95};
g.Padding = [10 8 10 8];
g.BackgroundColor = app.panels.pfd.BackgroundColor;

app.ax.airspeed = uiaxes(g);
styleAxis(app.ax.airspeed, 'Airspeed', 'm/s');
app.ax.airspeed.Layout.Row = 1; app.ax.airspeed.Layout.Column = 1;

app.ax.horizon = uiaxes(g);
app.ax.horizon.Layout.Row = 1; app.ax.horizon.Layout.Column = 2;
styleAxis(app.ax.horizon, 'Artificial Horizon', '');
axis(app.ax.horizon, [-1 1 -1 1]);
app.h.horizonSky = patch(app.ax.horizon, [-2 2 2 -2], [0 0 2 2], [0.05 0.25 0.42], 'EdgeColor', 'none');
hold(app.ax.horizon, 'on');
app.h.horizonGround = patch(app.ax.horizon, [-2 2 2 -2], [-2 -2 0 0], [0.33 0.22 0.12], 'EdgeColor', 'none');
app.h.horizonLine = plot(app.ax.horizon, [-1 1], [0 0], 'w', 'LineWidth', 2);
app.h.fpv = plot(app.ax.horizon, 0, 0, 'go', 'MarkerSize', 10, 'LineWidth', 2);
plot(app.ax.horizon, [-0.18 0.18], [0 0], 'Color', [0 1 0], 'LineWidth', 2);
plot(app.ax.horizon, [0 0], [-0.05 0.05], 'Color', [0 1 0], 'LineWidth', 2);
hold(app.ax.horizon, 'off');

app.ax.altitude = uiaxes(g);
styleAxis(app.ax.altitude, 'Altitude', 'm');
app.ax.altitude.Layout.Row = 1; app.ax.altitude.Layout.Column = 3;

readoutGrid = uigridlayout(g, [2 4]);
readoutGrid.Layout.Row = 2;
readoutGrid.Layout.Column = [1 3];
readoutGrid.ColumnWidth = {'1x','1x','1x','1x'};
readoutGrid.RowHeight = {34,34};
readoutGrid.BackgroundColor = app.panels.pfd.BackgroundColor;
app.lbl.roll = hudReadout(readoutGrid, 'ROLL', '0.0 deg');
app.lbl.pitch = hudReadout(readoutGrid, 'PITCH', '0.0 deg');
app.lbl.heading = hudReadout(readoutGrid, 'HDG', '000 deg');
app.lbl.vs = hudReadout(readoutGrid, 'V/S', '0.0 m/s');
app.lbl.gs = hudReadout(readoutGrid, 'GND SPD', '0.0 m/s');
app.lbl.roc = hudReadout(readoutGrid, 'ROC/D', '0.0 m/s');
app.lbl.aoa = hudReadout(readoutGrid, 'AOA', 'placeholder');
app.lbl.fpv = hudReadout(readoutGrid, 'FPV', 'centered');
end

function app = buildBms(app)
g = uigridlayout(app.panels.bms, [5 2]);
g.RowHeight = {34,34,34,34,'1x'};
g.ColumnWidth = {'1x','1x'};
g.Padding = [12 12 12 8];
g.BackgroundColor = app.panels.bms.BackgroundColor;
app.gauge.soc = uigauge(g, 'semicircular', 'Limits', [0 100], 'MajorTicks', 0:25:100);
app.gauge.soc.Layout.Row = [1 3]; app.gauge.soc.Layout.Column = 1;
app.gauge.soc.FontColor = [0.80 0.95 1.00];
app.lbl.voltage = hudReadout(g, 'PACK VOLTAGE', '410 V');
app.lbl.current = hudReadout(g, 'PACK CURRENT', '0 A');
app.lbl.power = hudReadout(g, 'POWER', '0 kW');
app.lbl.energy = hudReadout(g, 'ENERGY REM', '102 kWh');
app.lbl.timeRemaining = hudReadout(g, 'TIME REM', '-- min');
app.lbl.battTemp = hudReadout(g, 'TEMP', 'placeholder');
app.lbl.powerLimit = hudReadout(g, 'POWER LIMIT', 'CLEAR');
app.lbl.cellHealth = hudReadout(g, 'CELL HEALTH', 'NOMINAL');
end

function app = buildNavigation(app)
g = uigridlayout(app.panels.nav, [3 2]);
g.RowHeight = {'1x',28,28};
g.ColumnWidth = {'1x','1x'};
g.Padding = [10 8 10 8];
g.BackgroundColor = app.panels.nav.BackgroundColor;
app.ax.map = uiaxes(g);
app.ax.map.Layout.Row = 1;
app.ax.map.Layout.Column = [1 2];
styleAxis(app.ax.map, 'Flight Path Trace / Estimated Trajectory', 'm');
axis(app.ax.map, [-50 850 -80 220]);
grid(app.ax.map, 'on');
hold(app.ax.map, 'on');
app.h.path = plot(app.ax.map, 0, 0, 'c', 'LineWidth', 1.5);
app.h.pred = plot(app.ax.map, 0, 0, '--', 'Color', [0.3 1 0.3], 'LineWidth', 1.2);
app.h.aircraft = plot(app.ax.map, 0, 0, '^', 'MarkerSize', 9, 'MarkerFaceColor', [0 1 0], 'MarkerEdgeColor', 'w');
app.nav.waypoint = getMissionWaypoint();
app.h.waypoint = plot(app.ax.map, app.nav.waypoint(1), app.nav.waypoint(2), 'p', 'MarkerSize', 12, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'w');
setMapLimits(app.ax.map, app.nav.waypoint, 0, 0);
legend(app.ax.map, {'Flight path','Estimated trajectory','Aircraft','Waypoint'}, 'TextColor', 'w', 'Color', [0.05 0.06 0.08], 'Location', 'best');
hold(app.ax.map, 'off');
app.lbl.position = stripLabel(g, 'Position XYZ: [0, 0, -10] m');
app.lbl.position.Layout.Row = 2; app.lbl.position.Layout.Column = 1;
app.lbl.latlon = stripLabel(g, 'Latitude/Longitude: placeholder local frame');
app.lbl.latlon.Layout.Row = 2; app.lbl.latlon.Layout.Column = 2;
app.lbl.navStatus = stripLabel(g, 'GPS: 3D FIX | EKF: VALID | Sensors: NOMINAL');
app.lbl.navStatus.Layout.Row = 3; app.lbl.navStatus.Layout.Column = 1;
app.lbl.waypoint = stripLabel(g, sprintf('Waypoint XYZ: [%.0f, %.0f, %.0f] m', app.nav.waypoint(1), app.nav.waypoint(2), app.nav.waypoint(3)));
app.lbl.waypoint.Layout.Row = 3; app.lbl.waypoint.Layout.Column = 2;
end

function app = buildAircraftState(app)
g = uigridlayout(app.panels.state, [7 1]);
g.RowHeight = {32,32,32,32,32,32,'1x'};
g.ColumnWidth = {'1x'};
g.Padding = [12 10 12 8];
g.BackgroundColor = app.panels.state.BackgroundColor;
app.lbl.pos = hudReadout(g, 'POSITION XYZ', '[0 0 -10] m');
app.lbl.vel = hudReadout(g, 'VELOCITY UVW', '[0 0 0] m/s');
app.lbl.rates = hudReadout(g, 'RATES PQR', '[0 0 0] deg/s');
app.lbl.euler = hudReadout(g, 'EULER RPY', '[0 0 0] deg');
app.lbl.quat = hudReadout(g, 'QUATERNION', '[1 0 0 0]');
app.lbl.estActual = hudReadout(g, 'EST VS ACTUAL', 'tracking');
app.ax.altTrack = uiaxes(g);
app.ax.altTrack.Layout.Row = 7; app.ax.altTrack.Layout.Column = 1;
styleAxis(app.ax.altTrack, 'Estimated vs Commanded Altitude', 'm');
hold(app.ax.altTrack, 'on');
app.h.alt = plot(app.ax.altTrack, 0, 0, 'c', 'LineWidth', 1.4);
app.h.altCmd = plot(app.ax.altTrack, 0, 0, '--w', 'LineWidth', 1.2);
legend(app.ax.altTrack, {'Estimated altitude','Commanded altitude'}, 'TextColor', 'w', 'Color', [0.05 0.06 0.08], 'Location', 'best');
hold(app.ax.altTrack, 'off');
end

function app = buildMotors(app)
g = uigridlayout(app.panels.motors, [2 1]);
g.RowHeight = {'1x',90};
g.Padding = [10 8 10 8];
g.BackgroundColor = app.panels.motors.BackgroundColor;
app.ax.rotors = uiaxes(g);
styleAxis(app.ax.rotors, 'Rotor Loading Visualization', 'Rotor');
app.h.rotorBars = bar(app.ax.rotors, 1:12, zeros(1,12), 'FaceColor', [0.1 0.8 1.0]);
ylim(app.ax.rotors, [0 2600]);
xlim(app.ax.rotors, [0.3 12.7]);
app.motorTable = uitable(g);
app.motorTable.ColumnName = {'Motor','Command %','RPM','Current A','Health'};
app.motorTable.RowName = {};
app.motorTable.ForegroundColor = [0.88 0.96 1.00];
app.motorTable.BackgroundColor = [0.08 0.10 0.13; 0.06 0.08 0.11];
app.motorTable.Data = defaultMotorTable();
end

function app = buildTimeline(app)
g = uigridlayout(app.panels.timeline, [1 9]);
g.ColumnWidth = repmat({'1x'}, 1, 9);
g.Padding = [8 16 8 16];
g.BackgroundColor = app.panels.timeline.BackgroundColor;
phases = {'Preflight','Take-off','Hover','Climb','Transition','Cruise','Descent','Landing','Emergency'};
for k = 1:numel(phases)
    app.phaseLabels(k) = uilabel(g, ...
        'Text', phases{k}, ...
        'HorizontalAlignment', 'center', ...
        'FontWeight', 'bold', ...
        'FontSize', 12, ...
        'FontColor', [0.55 0.75 0.85], ...
        'BackgroundColor', [0.08 0.10 0.13]);
end
end

function app = buildFaults(app)
g = uigridlayout(app.panels.faults, [2 5]);
g.ColumnWidth = repmat({'1x'}, 1, 5);
g.RowHeight = {'1x','1x'};
g.Padding = [10 12 10 12];
g.BackgroundColor = app.panels.faults.BackgroundColor;
names = {'All Systems Nominal','Low Battery','GPS Degradation','Sensor Fault','High Motor Load', ...
    'Motor Failure','Critical Battery','Navigation Failure','FCS Fault','Emergency Mode'};
for k = 1:10
    app.faultLabels(k) = uilabel(g, ...
        'Text', names{k}, ...
        'HorizontalAlignment', 'center', ...
        'FontWeight', 'bold', ...
        'FontSize', 12, ...
        'FontColor', [0.90 0.95 1.00], ...
        'BackgroundColor', [0.08 0.10 0.13]);
end
end

function app = buildTelemetry(app)
g = uigridlayout(app.panels.telemetry, [5 2]);
g.RowHeight = {28,28,28,28,'1x'};
g.ColumnWidth = {145,'1x'};
g.Padding = [12 12 12 8];
g.BackgroundColor = app.panels.telemetry.BackgroundColor;
app.lbl.simTime = valueLabel(g, 'Simulation Time', '0.0 s');
app.lbl.recording = valueLabel(g, 'Recording Status', 'REC');
app.lbl.csv = valueLabel(g, 'CSV Export', 'READY');
app.lbl.telemetry = valueLabel(g, 'Telemetry Link', 'ONLINE');
app.exportButton = uibutton(g, 'Text', 'Export CSV', 'ButtonPushedFcn', @(~,~) exportCsv(g));
app.exportButton.Layout.Row = 5; app.exportButton.Layout.Column = [1 2];
end

function pair = valueLabel(parent, key, value)
uilabel(parent, 'Text', key, 'FontColor', [0.60 0.74 0.82], 'FontSize', 12, 'HorizontalAlignment', 'left');
pair = uilabel(parent, 'Text', value, 'FontColor', [0.15 1.00 0.55], 'FontSize', 14, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
end

function lbl = hudReadout(parent, key, value)
lbl = uilabel(parent, 'Text', sprintf('%s\n%s', key, value), ...
    'FontColor', [0.15 1.00 0.65], ...
    'BackgroundColor', [0.035 0.050 0.065], ...
    'HorizontalAlignment', 'center', ...
    'FontWeight', 'bold', ...
    'FontSize', 12);
end

function lbl = stripLabel(parent, txt)
lbl = uilabel(parent, 'Text', txt, 'FontColor', [0.80 0.94 1.00], 'FontSize', 12, 'FontWeight', 'bold');
end

function styleAxis(ax, ttl, ylbl)
ax.Color = [0.04 0.05 0.065];
ax.XColor = [0.70 0.86 0.95];
ax.YColor = [0.70 0.86 0.95];
ax.GridColor = [0.25 0.36 0.42];
ax.MinorGridColor = [0.16 0.22 0.27];
ax.Title.String = ttl;
ax.Title.Color = [0.55 0.90 1.00];
ax.FontName = 'Consolas';
ax.FontSize = 10;
grid(ax, 'on');
if ~isempty(ylbl)
    ylabel(ax, ylbl);
end
end

function updateDashboard(fig)
if ~isvalid(fig)
    return;
end
app = getappdata(fig, 'gcsApp');
data = readMissionData(app);
app.nav.waypoint = getMissionWaypoint();
set(app.h.waypoint, 'XData', app.nav.waypoint(1), 'YData', app.nav.waypoint(2));
setMapLimits(app.ax.map, app.nav.waypoint, data.x, data.y);
app = updateHistory(app, data);

app.lbl.mode.Text = modeName(data.mode);
app.lbl.timer.Text = secondsToClock(data.t);
app.lbl.system.Text = data.systemStatus;
app.lbl.ekf.Text = data.ekfStatus;
app.lbl.gps.Text = data.gpsStatus;
app.lbl.sensor.Text = data.sensorStatus;
app.lbl.link.Text = 'ONLINE';
app.lbl.message.Text = data.message;

app.lbl.roll.Text = sprintf('ROLL\n%+.1f deg', data.rollDeg);
app.lbl.pitch.Text = sprintf('PITCH\n%+.1f deg', data.pitchDeg);
app.lbl.heading.Text = sprintf('HDG\n%03.0f deg', data.headingDeg);
app.lbl.vs.Text = sprintf('V/S\n%+.1f m/s', data.verticalSpeed);
app.lbl.gs.Text = sprintf('GND SPD\n%.1f m/s', data.groundSpeed);
app.lbl.roc.Text = sprintf('ROC/D\n%+.1f m/s', data.verticalSpeed);
app.lbl.aoa.Text = 'AOA\nplaceholder';
app.lbl.fpv.Text = sprintf('FPV\n%.1f / %.1f', data.fpvX, data.fpvY);

set(app.h.horizonSky, 'YData', [data.pitchNorm data.pitchNorm 2 2]);
set(app.h.horizonGround, 'YData', [-2 -2 data.pitchNorm data.pitchNorm]);
set(app.h.horizonLine, 'XData', [-cosd(data.rollDeg) cosd(data.rollDeg)], ...
    'YData', [data.pitchNorm - data.rollNorm data.pitchNorm + data.rollNorm]);
set(app.h.fpv, 'XData', data.fpvX, 'YData', data.fpvY);
plotTape(app.ax.airspeed, data.airspeed, 0, 80, 'm/s');
plotTape(app.ax.altitude, data.altitude, 0, 140, 'm');

app.gauge.soc.Value = data.socPct;
app.lbl.voltage.Text = sprintf('PACK VOLTAGE\n%.1f V', data.voltage);
app.lbl.current.Text = sprintf('PACK CURRENT\n%.1f A', data.current);
app.lbl.power.Text = sprintf('POWER\n%.1f kW', data.powerKw);
app.lbl.energy.Text = sprintf('ENERGY REM\n%.1f kWh', data.energyKwh);
app.lbl.timeRemaining.Text = sprintf('TIME REM\n%.1f min', data.timeRemainingMin);
app.lbl.battTemp.Text = sprintf('TEMP\n%.1f C placeholder', data.battTemp);
app.lbl.powerLimit.Text = sprintf('POWER LIMIT\n%s', data.powerLimit);
app.lbl.cellHealth.Text = sprintf('CELL HEALTH\n%s', data.cellHealth);

set(app.h.path, 'XData', app.history.x, 'YData', app.history.y);
set(app.h.pred, 'XData', app.history.x + 25, 'YData', app.history.y + 8);
set(app.h.aircraft, 'XData', data.x, 'YData', data.y);
app.lbl.position.Text = sprintf('Position XYZ: [%.1f, %.1f, %.1f] m', data.x, data.y, data.z);
app.lbl.latlon.Text = sprintf('Latitude/Longitude: %.5f, %.5f (local placeholder)', data.lat, data.lon);
app.lbl.navStatus.Text = sprintf('GPS: %s | EKF: %s | Sensors: %s', data.gpsStatus, data.ekfStatus, data.sensorStatus);
wpDistance = hypot(data.x - app.nav.waypoint(1), data.y - app.nav.waypoint(2));
app.lbl.waypoint.Text = sprintf('Waypoint XYZ: [%.0f, %.0f, %.0f] m', app.nav.waypoint(1), app.nav.waypoint(2), app.nav.waypoint(3));
if wpDistance < 35
    app.h.waypoint.MarkerFaceColor = [0.1 1.0 0.3];
    app.lbl.navStatus.Text = sprintf('GPS: %s | EKF: %s | WAYPOINT REACHED', data.gpsStatus, data.ekfStatus);
else
    app.h.waypoint.MarkerFaceColor = [1.0 0.8 0.0];
    app.lbl.navStatus.Text = sprintf('GPS: %s | EKF: %s | WP DIST %.0f m', data.gpsStatus, data.ekfStatus, wpDistance);
end

app.lbl.pos.Text = sprintf('POSITION XYZ\n[%.1f %.1f %.1f] m', data.x, data.y, data.z);
app.lbl.vel.Text = sprintf('VELOCITY UVW\n[%.1f %.1f %.1f] m/s', data.u, data.v, data.w);
app.lbl.rates.Text = sprintf('RATES PQR\n[%.1f %.1f %.1f] deg/s', data.pDeg, data.qDeg, data.rDeg);
app.lbl.euler.Text = sprintf('EULER RPY\n[%.1f %.1f %.1f] deg', data.rollDeg, data.pitchDeg, data.headingDeg);
app.lbl.quat.Text = sprintf('QUATERNION\n[%.2f %.2f %.2f %.2f]', data.q0, data.q1, data.q2, data.q3);
app.lbl.estActual.Text = sprintf('EST VS ACTUAL\nalt err %.1f m', data.altCmd - data.altitude);
set(app.h.alt, 'XData', app.history.t, 'YData', app.history.alt);
set(app.h.altCmd, 'XData', app.history.t, 'YData', app.history.cmdAlt);

app.h.rotorBars.YData = data.rotorThrust;
app.motorTable.Data = motorTable(data);

for k = 1:numel(app.phaseLabels)
    app.phaseLabels(k).BackgroundColor = [0.08 0.10 0.13];
    app.phaseLabels(k).FontColor = [0.55 0.75 0.85];
end
phaseIndex = min(max(round(data.mode), 1), 9);
app.phaseLabels(phaseIndex).BackgroundColor = [0.00 0.32 0.42];
app.phaseLabels(phaseIndex).FontColor = [0.40 1.00 0.70];

updateFaultPanel(app, data);

app.lbl.simTime.Text = sprintf('%.1f s', data.t);
app.lbl.recording.Text = ternary(app.recording, 'REC', 'STOPPED');
app.lbl.csv.Text = ternary(app.csvExported, 'EXPORTED', 'READY');
app.lbl.telemetry.Text = ternary(app.telemetryOnline, 'ONLINE', 'LOST');

setappdata(fig, 'gcsApp', app);
drawnow limitrate;
end

function app = updateHistory(app, data)
app.history.t(end+1) = data.t;
app.history.alt(end+1) = data.altitude;
app.history.cmdAlt(end+1) = data.altCmd;
app.history.speed(end+1) = data.airspeed;
app.history.x(end+1) = data.x;
app.history.y(end+1) = data.y;
app.history.z(end+1) = data.z;
if numel(app.history.t) > 600
    fields = fieldnames(app.history);
    for k = 1:numel(fields)
        app.history.(fields{k}) = app.history.(fields{k})(end-599:end);
    end
end
end

function data = readMissionData(app)
t = mod(toc(app.startWallClock), 60);
data = syntheticMission(t);

try
    if evalin('base', 'exist(''urdhyuth_flight_mode'', ''var'')')
        data.mode = sampleLogged('urdhyuth_flight_mode', t, data.mode);
    end
    if evalin('base', 'exist(''urdhyuth_altitude'', ''var'')')
        data.altitude = sampleLogged('urdhyuth_altitude', t, data.altitude);
    end
    if evalin('base', 'exist(''urdhyuth_altitude_cmd'', ''var'')')
        data.altCmd = sampleLogged('urdhyuth_altitude_cmd', t, data.altCmd);
    end
    if evalin('base', 'exist(''urdhyuth_airspeed'', ''var'')')
        data.airspeed = sampleLogged('urdhyuth_airspeed', t, data.airspeed);
    end
    if evalin('base', 'exist(''urdhyuth_power_kw'', ''var'')')
        data.powerKw = sampleLogged('urdhyuth_power_kw', t, data.powerKw);
    end
    if evalin('base', 'exist(''urdhyuth_pack_current'', ''var'')')
        data.current = sampleLogged('urdhyuth_pack_current', t, data.current);
    end
    if evalin('base', 'exist(''urdhyuth_soc'', ''var'')')
        data.socPct = 100 * sampleLogged('urdhyuth_soc', t, data.socPct/100);
    end
    if evalin('base', 'exist(''urdhyuth_total_thrust'', ''var'')')
        data.totalThrust = sampleLogged('urdhyuth_total_thrust', t, data.totalThrust);
    end
    if evalin('base', 'exist(''urdhyuth_motor_rpm'', ''var'')')
        rpm = sampleLoggedVector('urdhyuth_motor_rpm', t, data.motorRpm);
        data.motorRpm = rpm(:)';
    end
    if evalin('base', 'exist(''urdhyuth_position_ned'', ''var'')')
        positionNed = sampleLoggedVector('urdhyuth_position_ned', t, [data.x data.y data.z]);
        data.x = positionNed(1);
        data.y = positionNed(2);
        data.z = positionNed(3);
    end
catch
end
data = deriveData(data);
end

function value = sampleLogged(varName, t, defaultValue)
s = evalin('base', varName);
if isstruct(s) && isfield(s, 'time') && isfield(s, 'signals')
    values = squeeze(s.signals.values);
    if isempty(values)
        value = defaultValue;
    else
        if size(values, 1) == numel(s.time)
            value = interp1(s.time, values(:,1), min(max(t, min(s.time)), max(s.time)), 'linear', 'extrap');
        else
            value = values(end);
        end
    end
else
    value = defaultValue;
end
end

function value = sampleLoggedVector(varName, t, defaultValue)
s = evalin('base', varName);
if isstruct(s) && isfield(s, 'time') && isfield(s, 'signals')
    values = squeeze(s.signals.values);
    if ndims(s.signals.values) == 3
        values = squeeze(s.signals.values(:,1,:))';
    end
    if size(values, 1) == numel(s.time)
        tq = min(max(t, min(s.time)), max(s.time));
        value = interp1(s.time, values, tq, 'linear', 'extrap');
    else
        value = defaultValue;
    end
else
    value = defaultValue;
end
end

function data = syntheticMission(t)
waypoint = getMissionWaypoint();
if t < 5
    mode = 1; altCmd = 0; alt = 0; air = 0; thrust = 0.2;
elseif t < 15
    mode = 2; altCmd = 10; alt = 10*(1-exp(-(t-5)/2.2)); air = 0.5; thrust = 0.78;
elseif t < 28
    mode = 3; altCmd = 60; alt = 10 + 50*(1-exp(-(t-15)/4.5)); air = 3 + 0.32*(t-15); thrust = 0.86;
elseif t < 40
    mode = 4; altCmd = 90; alt = 60 + 30*(1-exp(-(t-28)/4)); air = 8 + 2.0*(t-28); thrust = 0.72;
elseif t < 50
    mode = 5; altCmd = max(80, -waypoint(3)); alt = altCmd - 8*exp(-(t-40)/3); air = 30 + 1.5*sin(0.5*t); thrust = 0.58;
else
    mode = 6; frac = min(max((t-50)/10, 0), 1); startAlt = max(80, -waypoint(3)); altCmd = startAlt*(1-frac); alt = max(0, startAlt*(1-frac) + 1.5*sin(t)); air = max(0, 24*(1-frac)); thrust = 0.50;
end
data.t = t;
data.mode = mode;
data.altitude = alt;
data.altCmd = altCmd;
data.airspeed = air;
data.totalThrust = thrust * 1500 * 9.81;
data.powerKw = 35 + thrust * 210 + 25 * (mode == 4);
data.current = data.powerKw * 1000 / 410.4;
data.socPct = max(15, 95 - 0.23*t - 0.025*data.powerKw);
data.rollDeg = 4*sin(0.35*t) * (mode >= 4);
data.pitchDeg = 2 + 5*(mode == 3) + 3*(mode == 4) + 1.5*sin(0.22*t);
data.headingDeg = mod(45 + 2.8*t, 360);
progress = smoothstep(min(max((t - 5.0) / 45.0, 0.0), 1.0));
data.x = waypoint(1) * progress;
data.y = waypoint(2) * progress + 12.0 * sin(pi * progress) * sign(waypoint(2) + eps);
data.z = -data.altitude;
data.lat = 12.9716 + data.x * 1e-5;
data.lon = 77.5946 + data.y * 1e-5;
data.verticalSpeed = gradientApprox(t, data.altitude);
data.groundSpeed = max(data.airspeed, 0.5*mode);
data.motorRpm = 900 * sqrt(max(data.totalThrust/12, 1)) * (0.96 + 0.08*sin((1:12) + t));
data.rotorThrust = max(data.totalThrust/12 * (0.96 + 0.08*sin((1:12) + 0.5*t)), 0);
end

function waypoint = getMissionWaypoint()
waypoint = [600, 35, -120];
try
    if evalin('base', 'exist(''urdhyuth_mission_waypoint'', ''var'')')
        candidate = evalin('base', 'urdhyuth_mission_waypoint');
        if isnumeric(candidate) && numel(candidate) >= 2
            waypoint(1:min(3,numel(candidate))) = candidate(1:min(3,numel(candidate)));
        end
    end
catch
end
end

function y = smoothstep(x)
y = x*x*(3 - 2*x);
end

function data = deriveData(data)
data.u = data.airspeed;
data.v = 0.2*sin(data.t);
data.w = -data.verticalSpeed;
data.pDeg = 0.4*cos(0.3*data.t);
data.qDeg = 0.3*sin(0.25*data.t);
data.rDeg = 0.2*cos(0.17*data.t);
data.q0 = cosd(data.headingDeg/2);
data.q1 = sind(data.rollDeg/2);
data.q2 = sind(data.pitchDeg/2);
data.q3 = sind(data.headingDeg/2);
data.voltage = 410.4 * (0.85 + 0.15*data.socPct/100) - data.current*0.05;
data.energyKwh = 102 * data.socPct/100;
data.timeRemainingMin = 60 * data.energyKwh / max(data.powerKw, 1);
data.battTemp = 32 + 0.04*data.powerKw;
data.powerLimit = ternary(data.socPct > 25, 'CLEAR', 'LIMITING');
data.cellHealth = ternary(data.socPct > 20, 'NOMINAL', 'CHECK');
data.systemStatus = ternary(data.socPct > 25, 'NOMINAL', 'CAUTION');
data.ekfStatus = 'VALID';
data.gpsStatus = '3D FIX';
data.sensorStatus = 'NOMINAL';
data.message = ternary(data.socPct > 25, 'ALL SYSTEMS NOMINAL', 'LOW BATTERY');
data.fpvX = max(min(data.airspeed/80, 0.8), -0.8);
data.fpvY = max(min(data.verticalSpeed/20, 0.8), -0.8);
data.pitchNorm = max(min(data.pitchDeg/25, 0.8), -0.8);
data.rollNorm = max(min(sind(data.rollDeg), 0.8), -0.8);
end

function out = gradientApprox(~, alt)
persistent lastAlt lastT
nowT = tic;
if isempty(lastAlt)
    out = 0;
else
    dt = max(toc(lastT), 0.1);
    out = (alt - lastAlt) / dt;
end
lastAlt = alt;
lastT = nowT;
end

function plotTape(ax, value, low, high, units)
cla(ax);
styleAxis(ax, ax.Title.String, units);
ylim(ax, [low high]);
xlim(ax, [0 1]);
hold(ax, 'on');
plot(ax, [0.45 0.75], [value value], 'Color', [0.1 1 0.4], 'LineWidth', 3);
text(ax, 0.1, value, sprintf('%.1f %s', value, units), 'Color', [0.1 1 0.4], 'FontWeight', 'bold');
for tick = low:((high-low)/5):high
    plot(ax, [0.65 0.9], [tick tick], 'Color', [0.75 0.88 0.95]);
    text(ax, 0.08, tick, sprintf('%.0f', tick), 'Color', [0.75 0.88 0.95]);
end
hold(ax, 'off');
end

function tableData = defaultMotorTable()
tableData = cell(12,5);
for k = 1:12
    tableData{k,1} = sprintf('M%02d', k);
    tableData{k,2} = '0';
    tableData{k,3} = '0';
    tableData{k,4} = '0';
    tableData{k,5} = 'NOMINAL';
end
end

function tableData = motorTable(data)
tableData = cell(12,5);
for k = 1:12
    cmdPct = min(max(data.rotorThrust(k)/2600*100, 0), 100);
    tableData{k,1} = sprintf('M%02d', k);
    tableData{k,2} = sprintf('%.0f', cmdPct);
    tableData{k,3} = sprintf('%.0f', data.motorRpm(k));
    tableData{k,4} = sprintf('%.1f', data.current/12);
    tableData{k,5} = ternary(cmdPct < 92, 'NOMINAL', 'HIGH LOAD');
end
end

function updateFaultPanel(app, data)
colors.green = [0.00 0.42 0.20];
colors.yellow = [0.72 0.50 0.00];
colors.red = [0.55 0.05 0.05];
colors.off = [0.08 0.10 0.13];
for k = 1:10
    app.faultLabels(k).BackgroundColor = colors.off;
end
app.faultLabels(1).BackgroundColor = colors.green;
if data.socPct < 35, app.faultLabels(2).BackgroundColor = colors.yellow; app.faultLabels(1).BackgroundColor = colors.off; end
if data.mode == 7, app.faultLabels(10).BackgroundColor = colors.red; app.faultLabels(1).BackgroundColor = colors.off; end
if max(data.rotorThrust) > 2300, app.faultLabels(5).BackgroundColor = colors.yellow; app.faultLabels(1).BackgroundColor = colors.off; end
end

function name = modeName(mode)
names = {'PREFLIGHT','TAKE-OFF','CLIMB','TRANSITION','CRUISE','LANDING','EMERGENCY','DESCENT','HOVER'};
idx = min(max(round(mode), 1), numel(names));
if mode == 2
    name = 'VTOL HOVER';
elseif mode == 6
    name = 'LANDING';
else
    name = names{idx};
end
end

function txt = secondsToClock(t)
m = floor(t/60);
s = t - 60*m;
txt = sprintf('%02d:%04.1f', m, s);
end

function setMapLimits(ax, waypoint, xNow, yNow)
xVals = [0, waypoint(1), xNow];
yVals = [0, waypoint(2), yNow];
xSpan = max(xVals) - min(xVals);
ySpan = max(yVals) - min(yVals);
xPad = max(80, 0.12 * max(1, xSpan));
yPad = max(60, 0.18 * max(1, ySpan));
xlim(ax, [min(xVals)-xPad, max(xVals)+xPad]);
ylim(ax, [min(yVals)-yPad, max(yVals)+yPad]);
end

function out = ternary(cond, a, b)
if cond
    out = a;
else
    out = b;
end
end

function exportCsv(parent)
fig = ancestor(parent, 'figure');
app = getappdata(fig, 'gcsApp');
outFile = fullfile(app.rootDir, 'Urdhyuth_GCS_telemetry_export.csv');
t = app.history.t(:);
alt = app.history.alt(:);
cmd = app.history.cmdAlt(:);
speed = app.history.speed(:);
T = table(t, alt, cmd, speed, 'VariableNames', {'time_s','altitude_m','altitude_command_m','airspeed_mps'});
writetable(T, outFile);
app.csvExported = true;
setappdata(fig, 'gcsApp', app);
end

function closeDashboard(fig)
app = getappdata(fig, 'gcsApp');
try
    stop(app.timer);
    delete(app.timer);
catch
end
delete(fig);
end
