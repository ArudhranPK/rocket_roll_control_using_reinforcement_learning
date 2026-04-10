function [reward, isdone] = calcRewardAndIsDone(error, roll_rate, action)
    % 1. Extract values
    err_val  = double(error(1));
    rate_val = double(roll_rate(1));
    act_val  = double(action(1)); % We are now tracking fin movement!

    % 2. Constants for Normalization
    max_err = pi/2;       
    max_rate = pi;        
    max_deflection = 0.2618; % 15 degrees in radians

    % 3. Termination Condition
    if abs(err_val) > max_err
        isdone = true;
        reward = -50.0; 
        return;
    else
        isdone = false;
    end

    % 4. The Penalties
    norm_err_lin  = abs(err_val / max_err);
    norm_rate_lin = abs(rate_val / max_rate); 
    
    % Use a squared penalty for action. Small fin movements are fine (little penalty),
    % but slamming the fins to max deflection gets heavily punished.
    norm_act_sq   = (act_val / max_deflection)^2; 

    % 5. Rebalanced Weights (More Damping, Added Effort Penalty)
    W_error  = 1.0;   % Keep the strong pull toward 0
    W_rate   = 0.50;  % MASSIVE increase to act as a strong brake (Damping)
    W_action = 0.10;  % Tell the agent to stop fluttering the fins

    base_penalty = (W_error * norm_err_lin) + ...
                   (W_rate * norm_rate_lin) + ...
                   (W_action * norm_act_sq);

    % 6. The "Broad Hill" Precision Bonus
    max_bonus_value = 2.0; 
    sharpness = 15.0;  
    
    precision_bonus = max_bonus_value * exp(-sharpness * err_val^2);

    % 7. Final Reward Calculation
    alive_bonus = 1.0;
    
    reward = alive_bonus - base_penalty + precision_bonus;
end