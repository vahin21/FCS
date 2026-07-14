%% setup_urdhyuth_project.m
% Project Urdhyuth path, parameter, and model setup.
%
% Run this before opening or simulating the top-level model.

rootDir = fileparts(mfilename('fullpath'));

addpath(rootDir);
addpath(fullfile(rootDir, 'Scripts'));
addpath(fullfile(rootDir, 'Dynamics'));
addpath(fullfile(rootDir, 'Navigation'));
addpath(fullfile(rootDir, 'StateEstimator'));
addpath(fullfile(rootDir, 'Battery'));
addpath(fullfile(rootDir, 'VehicleManagement'));
addpath(fullfile(rootDir, 'FlightControl'));
addpath(fullfile(rootDir, 'Propulsion'));
addpath(fullfile(rootDir, 'Telemetry'));
addpath(fullfile(rootDir, 'Main'));

run(fullfile(rootDir, 'Scripts', 'init.m'));

disp('Project Urdhyuth setup complete. Paths, parameters, and bus objects are loaded.');
