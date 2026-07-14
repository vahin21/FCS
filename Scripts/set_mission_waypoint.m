function set_mission_waypoint(x_m, y_m, z_m)
% set_mission_waypoint Set Project Urdhyuth mission waypoint.
%
% Usage:
%   set_mission_waypoint(600, 35, -120)
%
% Coordinates are local NED-style mission coordinates:
%   x_m: North / forward position in metres
%   y_m: East / lateral position in metres
%   z_m: Down position in metres. Use negative altitude, e.g. -120.

if nargin < 1 || isempty(x_m)
    x_m = 600;
end
if nargin < 2 || isempty(y_m)
    y_m = 35;
end
if nargin < 3 || isempty(z_m)
    z_m = -120;
end

waypoint = [double(x_m), double(y_m), double(z_m)];
assignin('base', 'urdhyuth_mission_waypoint', waypoint);

fprintf('Project Urdhyuth mission waypoint set to [X %.1f m, Y %.1f m, Z %.1f m].\n', waypoint(1), waypoint(2), waypoint(3));
end
