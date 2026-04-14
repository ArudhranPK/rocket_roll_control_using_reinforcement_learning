%% load_model.m
%  ---------------------------------------------------------------
%  PURPOSE : Load a trained reinforcement learning agent or policy 
%            from a selected .mat file into the workspace.
%  ---------------------------------------------------------------

disp('=========================================');
disp('          LOAD TRAINED AGENT             ');
disp('=========================================');

% Prompt the user to select the file
[file, path] = uigetfile('*.mat', 'Select Agent .mat file');

if isequal(file, 0)
    error('load_model:noFile', 'No file selected.');
end

% Load the selected file
loaded = load(fullfile(path, file));

% Check for 'agent' or 'policy' fields
if isfield(loaded, 'agent')
    agent = loaded.agent;
    fprintf('Loaded agent from: %s\n', fullfile(path, file));
elseif isfield(loaded, 'policy')
    % If user selected a Policy file, wrap it back
    agent = loaded.policy;
    fprintf('Loaded policy from: %s\n', fullfile(path, file));
else
    error('load_model:badFile', ...
        'Selected file does not contain "agent" or "policy".');
end