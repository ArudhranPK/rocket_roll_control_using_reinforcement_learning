function torq_actuator = calcFinTorque(delta, K_t, max_deflection)
% calcFinTorque  Compute actuator torque from a fin deflection command.
%
%   torq_actuator = calcFinTorque(delta, K_t, max_deflection)
%
%   INPUTS
%     delta          – Commanded fin deflection  [rad]
%     K_t            – Torque gain               [N·m / rad]
%     max_deflection – Physical deflection limit  [rad]
%
%   OUTPUT
%     torq_actuator  – Resulting aerodynamic torque [N·m]

    % 1. Enforce physical limits (saturate)
    if delta > max_deflection
        delta = max_deflection;
    elseif delta < -max_deflection
        delta = -max_deflection;
    end

    % 2. Calculate aerodynamic torque
    torq_actuator = K_t * delta;
end
