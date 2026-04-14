% Extract, squeeze, and force into column vectors using (:)
disturbance = squeeze(out.disturbance.signals.values);
disturbance = disturbance(:);

fin_angle = squeeze(out.fin_angle.signals.values);
fin_angle = fin_angle(:);

ang_vel = squeeze(out.angular_velocity.signals.values);
ang_vel = ang_vel(:);

roll_angle = squeeze(out.roll_angle.signals.values);
roll_angle = roll_angle(:);

% Bulletproof Time Extraction
if isfield(out.disturbance, 'time') && ~isempty(out.disturbance.time)
    t = out.disturbance.time(:);
else
    t = out.tout(:);
end

% Ensure the lengths actually match before plotting
min_len = min([length(t), length(disturbance), length(fin_angle), length(ang_vel), length(roll_angle)]);
t = t(1:min_len);
disturbance = disturbance(1:min_len);
fin_angle = fin_angle(1:min_len);
ang_vel = ang_vel(1:min_len);
roll_angle = roll_angle(1:min_len);

% Create a new figure window
figure('Name', 'Rocket Roll Control Results', 'Color', 'w', 'Position', [100, 100, 800, 800]);

% 1. Disturbance (Row 1)
ax1 = subplot(4, 1, 1);
plot(t, disturbance, 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5); % Dark Gray
title('Disturbance', 'Color', 'k');
ylabel('Amplitude', 'Color', 'k');
grid on;
set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', 'GridAlpha', 0.15);

% 2. Fin Angle (Row 2)
ax2 = subplot(4, 1, 2);
plot(t, fin_angle, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.5); % MATLAB Blue
title('Fin Angle Command', 'Color', 'k');
ylabel('Angle', 'Color', 'k'); 
grid on;
set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', 'GridAlpha', 0.15);

% 3. Angular Velocity (Row 3)
ax3 = subplot(4, 1, 3);
plot(t, ang_vel, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.5); % MATLAB Orange
title('Angular Velocity (Roll Rate)', 'Color', 'k');
ylabel('Rate (rad/s)', 'Color', 'k'); 
grid on;
set(ax3, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', 'GridAlpha', 0.15);

% 4. Roll Angle (Row 4)
ax4 = subplot(4, 1, 4);
plot(t, roll_angle, 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 1.5); % MATLAB Green
title('Roll Angle (Error)', 'Color', 'k');
xlabel('Time (s)', 'Color', 'k');
ylabel('Angle', 'Color', 'k'); 
grid on;
set(ax4, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'GridColor', 'k', 'GridAlpha', 0.15);

% Adjust overall title
sgt = sgtitle('Closed-Loop Flight Simulation Outputs', 'FontWeight', 'bold');
sgt.Color = 'k'; % Force main title to be black