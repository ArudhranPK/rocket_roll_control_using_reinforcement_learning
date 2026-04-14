%% train_agent.m
%  ---------------------------------------------------------------
%  PURPOSE : Build actor/critic, create DDPG agent, train it, and
%            optionally save the result.
%  PRE-REQ : Run  setup_workspace.m  first.
%  ---------------------------------------------------------------

%% 0. Guard — make sure the environment exists
if ~exist('env', 'var')
    error('train_agent:noEnv', ...
        'Variable "env" not found. Run setup_workspace.m first.');
end

disp('=========================================');
disp('       TRAINING AGENT (DDPG)             ');
disp('=========================================');

%% ---------------------------------------------------------------
%  1. ACTOR  NETWORK
%  Input  : observations  [2×1]
%  Output : fin command   [1×1]  scaled to ±max_deflection
%  ---------------------------------------------------------------
actorLayers = [
    featureInputLayer(2, 'Name', 'obs_in')
    fullyConnectedLayer(64, 'Name', 'a_fc1')
    reluLayer('Name', 'a_relu1')
    fullyConnectedLayer(64, 'Name', 'a_fc2')
    reluLayer('Name', 'a_relu2')
    fullyConnectedLayer(1,  'Name', 'a_fc3')
    tanhLayer('Name', 'a_tanh')                         % output ∈ [-1, 1]
    scalingLayer('Name', 'a_scale', 'Scale', max_deflection)  % → ±max_deflection
];

actorNetwork = dlnetwork(layerGraph(actorLayers));
actor = rlContinuousDeterministicActor(actorNetwork, obsInfo, actInfo);

%% ---------------------------------------------------------------
%  2. CRITIC  NETWORK
%  Two-path Q(s,a) architecture
%  ---------------------------------------------------------------

% --- State path ---
statePath = [
    featureInputLayer(2, 'Name', 'obs_in')
    fullyConnectedLayer(64, 'Name', 'c_s_fc1')
    reluLayer('Name', 'c_s_relu1')
    fullyConnectedLayer(64, 'Name', 'c_s_fc2')
];

% --- Action path ---
actionPath = [
    featureInputLayer(1, 'Name', 'act_in')
    fullyConnectedLayer(64, 'Name', 'c_a_fc1')
];

% --- Common (merge) path ---
commonPath = [
    additionLayer(2, 'Name', 'add')
    reluLayer('Name', 'c_m_relu')
    fullyConnectedLayer(1, 'Name', 'c_m_fc_out')
];

% Assemble into a single layer graph
criticGraph = layerGraph(statePath);
criticGraph = addLayers(criticGraph, actionPath);
criticGraph = addLayers(criticGraph, commonPath);

criticGraph = connectLayers(criticGraph, 'c_s_fc2',  'add/in1');
criticGraph = connectLayers(criticGraph, 'c_a_fc1',  'add/in2');

criticNetwork = dlnetwork(criticGraph);

critic = rlQValueFunction(criticNetwork, obsInfo, actInfo, ...
    'ObservationInputNames', 'obs_in', ...
    'ActionInputNames',      'act_in');

%% ---------------------------------------------------------------
%  3. DDPG  AGENT  OPTIONS
%  ---------------------------------------------------------------
agentOpts = rlDDPGAgentOptions( ...
    'SampleTime',          Ts,   ...
    'TargetSmoothFactor',  1e-3, ...
    'DiscountFactor',      0.99, ...
    'MiniBatchSize',       128,  ...
    'ExperienceBufferLength', 1e6);

agentOpts.ActorOptimizerOptions.LearnRate  = 1e-4;
agentOpts.CriticOptimizerOptions.LearnRate = 1e-3;

% Ornstein–Uhlenbeck noise for exploration
agentOpts.NoiseOptions.Variance          = 0.05;
agentOpts.NoiseOptions.VarianceDecayRate = 1e-5;

%% ---------------------------------------------------------------
%  4. CREATE  AGENT
%  ---------------------------------------------------------------
agent = rlDDPGAgent(actor, critic, agentOpts);
disp('DDPG agent created.');

%% ---------------------------------------------------------------
%  5. TRAINING  OPTIONS
%  ---------------------------------------------------------------
trainOpts = rlTrainingOptions( ...
    'MaxEpisodes',                1000,           ...
    'MaxStepsPerEpisode',         ceil(Tf / Ts),  ...
    'ScoreAveragingWindowLength', 50,             ...
    'Verbose',                    true,           ...
    'Plots',                      'training-progress', ...
    'StopTrainingCriteria',       'AverageReward',     ...
    'StopTrainingValue',          2700, ...
    "UseParallel", true);

%% ---------------------------------------------------------------
%  6. TRAIN
%  ---------------------------------------------------------------
disp('Training started …');
trainingStats = train(agent, env, trainOpts);
disp('Training complete.');

%% ---------------------------------------------------------------
%  7. SAVE  OPTION
%     – The agent stays in the workspace regardless of choice.
%     – Choosing "Yes" also writes .mat files to disk.
%  ---------------------------------------------------------------
choice = questdlg('Save trained agent to a .mat file?', ...
    'Save Model', ...
    'Yes', 'No', 'Yes');

if strcmp(choice, 'Yes')
    timestamp = datestr(now, 'yyyymmdd_HHMM'); %#ok<TNOW1,DATST>

    agentFile = ['Agent_'  timestamp '.mat'];
    policyFile = ['Policy_' timestamp '.mat'];

    % Save full agent + training stats
    save(agentFile, 'agent', 'trainingStats');

    % Save lightweight policy (actor only) for deployment
    policy = getActor(agent);
    save(policyFile, 'policy');

    fprintf('Agent  saved → %s\n', agentFile);
    fprintf('Policy saved → %s\n', policyFile);
else
    disp('Agent kept in workspace only (not saved to file).');
end

disp('=========================================');