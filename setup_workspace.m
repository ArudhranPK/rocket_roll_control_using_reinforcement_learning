%% setup_workspace.m
%  ---------------------------------------------------------------
%  PURPOSE : Initialise every variable the Simulink model and the
%            RL toolbox need.  Run this ONCE before either
%            train_agent.m  or  simulate_flight.m.
%  ---------------------------------------------------------------

clc;
disp('=========================================');
disp('       SETUP WORKSPACE                   ');
disp('=========================================');

%% 1. Simulation Parameters
Ts = 0.01;          % Sample time  [s]
Tf = 10;            % Final time   [s]

%% 2. Actuator / Fin Parameters
K_t            = 1.2;              % Torque gain         [N·m/rad]
max_deflection = deg2rad(15);      % Physical fin limit  [rad]

%% 3. Rocket Dynamics
I_xx   = 0.05;     % Roll inertia        [kg·m^2]
C_damp = 0.02;     % Aerodynamic damping [N·m·s/rad]

%% 4. Initial Condition (will be randomised by ResetFcn)
Initial_Angle = 0;  % [rad]  — placeholder, overwritten each episode

%% 5. Load Simulink Model
mdl      = 'rocket_env';
agentBlk = [mdl '/RL Agent'];

if ~bdIsLoaded(mdl)
    load_system(mdl);
end
disp(['Simulink model "' mdl '" loaded.']);

%% 6. Observation & Action Specifications
%  Observations : [roll_error ; roll_rate]   — 2×1 vector
obsInfo      = rlNumericSpec([2 1]);
obsInfo.Name = 'observations';

%  Action : fin deflection command           — scalar
actInfo = rlNumericSpec([1 1], ...
    'LowerLimit', -max_deflection, ...
    'UpperLimit',  max_deflection);
actInfo.Name = 'fin_command';

%% 7. Create RL Environment
env = rlSimulinkEnv(mdl, agentBlk, obsInfo, actInfo);

%  Reset function: randomise initial roll angle each episode
%  Range ≈ ±10 deg  (0.175 rad)
env.ResetFcn = @(in) setVariable(in, ...
    'Initial_Angle', (rand - 0.5) * 0.35);

disp('Environment created. Workspace is ready.');
disp('=========================================');