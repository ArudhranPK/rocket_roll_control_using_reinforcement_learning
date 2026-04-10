%% simulate_flight.m
%  ---------------------------------------------------------------
%  PURPOSE : Run a single closed-loop episode with the trained
%            agent and plot roll error, roll rate, and fin command.
%  PRE-REQ : Run  setup_workspace.m  first.
%  ---------------------------------------------------------------

%% 0. Guard
if ~exist('env', 'var')
    error('simulate_flight:noEnv', ...
        'Variable "env" not found. Run setup_workspace.m first.');
end

disp('=========================================');
disp('       SIMULATE FLIGHT                   ');
disp('=========================================');

%% 1. Load or use existing agent
choice = questdlg('Where is the trained agent?', ...
    'Agent Source', ...
    'Load from file', 'Use workspace', 'Use workspace');

switch choice
    case 'Load from file'
        [file, path] = uigetfile('*.mat', 'Select Agent .mat file');
        if isequal(file, 0)
            error('simulate_flight:noFile', 'No file selected.');
        end
        loaded = load(fullfile(path, file));
        if isfield(loaded, 'agent')
            agent = loaded.agent;
            fprintf('Loaded agent from: %s\n', fullfile(path, file));
        elseif isfield(loaded, 'policy')
            % If user selected a Policy file, wrap it back
            agent = loaded.policy;
            fprintf('Loaded policy from: %s\n', fullfile(path, file));
        else
            error('simulate_flight:badFile', ...
                'Selected file does not contain "agent" or "policy".');
        end

    case 'Use workspace'
        if ~exist('agent', 'var')
            error('simulate_flight:noAgent', ...
                'No "agent" variable in workspace. Train first or load a file.');
        end
        disp('Using agent from workspace.');

    otherwise
        disp('Cancelled.');
        return;
end

%% 2. Run Simulation
simOpts = rlSimulationOptions( ...
    'MaxSteps',    ceil(Tf / Ts), ...
    'StopOnError', 'on');

disp('Simulating …');
exp = sim(env, agent, simOpts);
disp('Simulation complete.');

%% 3. Extract Data
%  Observations : [roll_error ; roll_rate]
obsData = exp.Observation.observations.Data;   % 2×1×T
obsTime = exp.Observation.observations.Time;

roll_error_rad = squeeze(obsData(1, 1, :));
roll_rate_rad  = squeeze(obsData(2, 1, :));

roll_error_deg = rad2deg(roll_error_rad);
roll_rate_dps  = rad2deg(roll_rate_rad);

%  Action : fin_command
actData = exp.Action.fin_command.Data;
actTime = exp.Action.fin_command.Time;
act_deg = rad2deg(squeeze(actData));

%% 4. Plot Results
fig = figure('Name', 'Flight Simulation Results', ...
    'Color', 'w', 'Position', [100 100 800 600]);

% --- Roll Error ---
subplot(3, 1, 1)
plot(obsTime, roll_error_deg, 'b', 'LineWidth', 1.5)
hold on
yline(0, '--k', 'LineWidth', 1)
hold off
title('Roll Error')
ylabel('Degrees')
grid on
legend('Error', 'Target', 'Location', 'best')

% --- Roll Rate ---
subplot(3, 1, 2)
plot(obsTime, roll_rate_dps, 'r', 'LineWidth', 1.5)
title('Roll Rate')
ylabel('deg/s')
grid on

% --- Fin Command ---
subplot(3, 1, 3)
plot(actTime, act_deg, 'm', 'LineWidth', 1.5)
hold on
yline( rad2deg(max_deflection), '--r', 'LineWidth', 1)
yline(-rad2deg(max_deflection), '--r', 'LineWidth', 1)
hold off
title('Fin Deflection Command')
xlabel('Time (s)')
ylabel('Degrees')
grid on
legend('Command', '±Limit', 'Location', 'best')

sgtitle('Closed-Loop Flight Simulation', 'FontWeight', 'bold')

disp('=========================================');