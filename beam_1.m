
clear; clc; close all;

%% 1. PHYSICS
lambda = 2.004e-3;             % [mm] Wavelength
w0 = 20.0 * tand(8.5);         % [mm] Collimated beam radius (2.989 mm)
zR = pi * w0^2 / lambda;       % Rayleigh range (~14000 mm)
r_outer = 4.5;                 % 9 mm diameter outer border (RED solid)

z_center = 57.17 / 2;          % Pipe center
wz = w0 * sqrt(1 + (z_center/zR)^2);  % Beam radius at center (~2.989 mm)
margin = r_outer - wz;         % 4.5 - 2.989 = 1.511 mm

fprintf('Beam radius: %.4f mm | Margin to 9mm border: %.4f mm\n', wz, margin);

%% 2. GRID
N = 400;
x = linspace(-5, 5, N);        % Grid up to 5 mm to show 9mm border clearly
y = linspace(-5, 5, N);
[X, Y] = meshgrid(x, y);
I = exp(-2 * (X.^2 + Y.^2) / wz^2);  % Normalized Gaussian intensity

%% 3. PLOTTING
fig = figure('Position', [50, 50, 1100, 500], 'Color', 'k');
theta = linspace(0, 2*pi, 200);

circle_outer = r_outer * [cos(theta); sin(theta)];  % 9mm border (RED)
circle_beam  = wz     * [cos(theta); sin(theta)];   % Beam edge (RED dashed)

% --- LEFT: 2D Heatmap ---
subplot(1,2,1);
imagesc(x, y, I); axis equal tight; colormap(hot); caxis([0 1]);
hold on; set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w');

% RED solid = 9mm outer border
plot(circle_outer(1,:), circle_outer(2,:), 'r-', 'LineWidth', 2.5, 'DisplayName', 'Outer Border (9mm)');
% RED dashed = beam 1/e² edge (changed from yellow to red)
plot(circle_beam(1,:), circle_beam(2,:), 'r--', 'LineWidth', 2, 'DisplayName', 'Beam 1/e² Edge');

% White arrow showing the margin between beam edge and outer border
plot([wz, r_outer], [0.2, 0.2], 'w-', 'LineWidth', 1.5);
text((wz + r_outer)/2, 0.6, sprintf('Margin %.3fmm', margin), ...
     'Color', 'w', 'FontSize', 8, 'HorizontalAlignment', 'center');

xlim([-5, 5]); ylim([-5, 5]);
xlabel('x [mm]', 'Color', 'w'); ylabel('y [mm]', 'Color', 'w');
title('2D Intensity Map', 'Color', 'w', 'FontWeight', 'bold');
legend('Location', 'northeast', 'TextColor', 'w', 'Color', 'none');

% --- RIGHT: 3D Surface ---
subplot(1,2,2);
surf(X, Y, I, 'EdgeColor', 'none', 'FaceAlpha', 0.95);
colormap(hot); caxis([0 1]); hold on;
set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'ZColor', 'w');

z_lvl = 0.05;
% Same RED lines on the 3D plot
plot3(circle_outer(1,:), circle_outer(2,:), z_lvl*ones(1,200), 'r-', 'LineWidth', 2.5);
plot3(circle_beam(1,:), circle_beam(2,:), z_lvl*ones(1,200), 'r--', 'LineWidth', 2);

xlim([-5, 5]); ylim([-5, 5]);
xlabel('x [mm]', 'Color', 'w'); ylabel('y [mm]', 'Color', 'w'); zlabel('I/I_0', 'Color', 'w');
title('3D Gaussian Profile', 'Color', 'w', 'FontWeight', 'bold');
view(45, 35); grid on; set(gca, 'GridColor', 'w', 'GridAlpha', 0.2);

% Master title
sgtitle(sprintf('Beam Profile (z = %.1f mm)', z_center), ...
        'Color', 'w', 'FontWeight', 'bold', 'FontSize', 12, 'BackgroundColor', 'k');
