%% ============================================================
%  PHOTOACOUSTIC CO2 SENSOR - MOVABLE CONVEX LENS
%  Hahn-Schickard Internship Project
%  VCSEL: Vertilas VL-2004-1 (2004 nm)
%  Lens:  Thorlabs LA5315-E1 (f=20mm, CaF2) - Plano‑convex
%% ============================================================

clear; clc; close all;

%% ==================== USER INPUT: LENS SHIFT ====================
lens_shift = -2;   % <-- CHANGE THIS (mm): + = right, - = left

%% ==================== DESIGN PARAMETERS ====================
lambda      = 2.004e-3;     % Wavelength [mm]
f_lens      = 20.0;         % Focal length [mm]
div_full    = 17;           % Full divergence angle [deg]
div_half    = div_full/2;
lens_D      = 12.7;         % Lens diameter [mm]
lens_R      = 8.7;          % Radius of curvature [mm]
lens_t      = 1.5;          % Lens center thickness [mm]
vcsel_D     = 8.4;          % TO-39 package diameter [mm]
vcsel_h     = 4.5;          % TO-39 package height [mm]

% Resonator geometry (fixed)
pipe_r      = 3.5;          % Pipe radius [mm]
pipe_L      = 57.17;        % Pipe length [mm]
buf_r       = 18.0;         % Buffer radius [mm]
buf_L       = 28.58;        % Buffer length [mm] (lambda/4)
hole_r      = 3.0;          % Optical hole radius [mm]
mems_pos    = pipe_L/2;

% Gas properties
c_sound     = 343;          % [m/s]
rho         = 1.21;         % [kg/m3]
mu          = 1.81e-5;      % [Pa.s]
gamma       = 1.4;
kappa       = 0.026;        % [W/mK]

%% ==================== BEAM PROPAGATION ====================
w_coll = f_lens * tand(div_half);      % Collimated beam radius [mm]
beam_D = 2 * w_coll;
zR = pi * w_coll^2 / lambda;          % Rayleigh range [mm]

fprintf('Collimated beam radius: %.3f mm, diameter: %.3f mm\n', w_coll, beam_D);
fprintf('Pipe radius: %.1f mm, margin: %.2f mm %s\n', pipe_r, pipe_r-w_coll, ...
    iif(pipe_r-w_coll>0,'[OK]','[WARNING]'));

%% ==================== RESONANCE & Q ====================
f_res = c_sound / (2 * pipe_L * 1e-3);      % [Hz]
r_v = sqrt(mu/(pi*f_res*rho))*1000;         % viscous pen. depth [mm]
r_t = sqrt(kappa/(pi*f_res*rho*1005))*1000; % thermal pen. depth [mm]
Q_wall = pipe_r / (r_v + (gamma-1)*r_t);
A_ratio = (buf_r/pipe_r)^2;
R_reflect = ((A_ratio-1)/(A_ratio+1))^2;
Q_rad = pi/(2*(1-R_reflect));
Q_total = 1/(1/Q_wall + 1/Q_rad);
MDL_est = 5 * 9.56 / Q_total;   % estimate

fprintf('f_res = %.1f Hz, Q_total = %.2f, Est. MDL = %.1f ppm\n', f_res, Q_total, MDL_est);

%% ==================== DRAW SYSTEM WITH MOVABLE CONVEX LENS ====================
figure('Position', [50 50 1200 600], 'Color', 'white', 'Name', 'System Layout');
hold on; axis equal; grid on;
title(sprintf('Photoacoustic CO₂ Sensor (Lens shift = %.1f mm)', lens_shift), ...
      'FontWeight','bold','FontSize',12);
xlabel('Position along optical axis [mm]');
ylabel('Radial distance [mm]');

% Fixed resonator boundaries
x_buf1_start  = 0;
x_pipe_start  = buf_L;
x_pipe_end    = buf_L + pipe_L;
x_buf2_end    = 2*buf_L + pipe_L;

% Movable lens (flat side at x_lens, curved side bulging left)
x_lens        = lens_shift-1;
x_vcsel_cx    = x_lens - f_lens;     % VCSEL at focal distance left of lens
x_vcsel_start = x_vcsel_cx - vcsel_h;
x_vcsel_end   = x_vcsel_cx;

% ----- VCSEL -----
fill([x_vcsel_start x_vcsel_end x_vcsel_end x_vcsel_start], ...
     [-vcsel_D/2 -vcsel_D/2 vcsel_D/2 vcsel_D/2], [0.3 0.5 0.8], ...
     'EdgeColor','k','LineWidth',1.5);
text(x_vcsel_cx - vcsel_h/2, vcsel_D/2+2.5, 'VCSEL','HorizontalAlignment','center',...
     'FontSize',8,'FontWeight','bold','Color',[0.1 0.3 0.7]);

% ----- Convex lens (plano-convex, curved side LEFT) -----
% Curved surface: apex at x_apex = x_lens - lens_t, bulging left
% For convex left, centre of curvature is to the RIGHT of apex:
% centre_x = x_apex + lens_R
x_apex = x_lens - lens_t+1;
cx_curv = x_apex + lens_R+3;          % centre of curvature (to the right)
theta_arc = linspace(-asin(lens_D/2/lens_R), asin(lens_D/2/lens_R), 80);
x_curve = -cx_curv + lens_R * cos(theta_arc);   % convex left => x <= x_apex
y_curve = lens_R * sin(theta_arc);

% Flat surface at x = x_lens (vertical line)
lens_px = [x_curve, x_lens, x_lens, x_curve(1)];
lens_py = [y_curve, lens_D/2, -lens_D/2, y_curve(1)];
fill(lens_px, lens_py, [0.5 1 1.0], 'EdgeColor', [0 0.2 0.8], 'LineWidth', 2);
text(x_lens - lens_t/2, lens_D/2+2.5, 'LA5315-E1 (convex)','HorizontalAlignment','center',...
     'FontSize',8,'FontWeight','bold','Color',[0 0.2 0.8]);

% ----- Beam rays (diverging to lens, collimated after) -----
plot([x_vcsel_cx, x_lens], [0, w_coll], 'r-','LineWidth',1.5);
plot([x_vcsel_cx, x_lens], [0, -w_coll], 'r-','LineWidth',1.5);
plot([x_vcsel_cx, x_buf2_end+10], [0,0], 'r--','LineWidth',1,'Color',[0.8 0 0]);
x_coll = [x_lens, x_buf2_end+10];
plot(x_coll, [w_coll, w_coll], 'r-','LineWidth',1.5);
plot(x_coll, [-w_coll, -w_coll], 'r-','LineWidth',1.5);

% ----- Left buffer (starts at x=0) -----
fill([x_buf1_start x_pipe_start x_pipe_start x_buf1_start], ...
     [pipe_r pipe_r buf_r buf_r], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
fill([x_buf1_start x_pipe_start x_pipe_start x_buf1_start], ...
     [-pipe_r -pipe_r -buf_r -buf_r], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
plot([x_buf1_start x_buf1_start], [hole_r buf_r], 'k-','LineWidth',2);
plot([x_buf1_start x_buf1_start], [-hole_r -buf_r], 'k-','LineWidth',2);
plot([x_buf1_start x_pipe_start], [buf_r buf_r], 'k-','LineWidth',2);
plot([x_buf1_start x_pipe_start], [-buf_r -buf_r], 'k-','LineWidth',2);
plot([x_pipe_start x_pipe_start], [pipe_r buf_r], 'k-','LineWidth',2);
plot([x_pipe_start x_pipe_start], [-pipe_r -buf_r], 'k-','LineWidth',2);

% ----- Pipe -----
fill([x_pipe_start x_pipe_end x_pipe_end x_pipe_start], ...
     [pipe_r pipe_r pipe_r+2 pipe_r+2], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
fill([x_pipe_start x_pipe_end x_pipe_end x_pipe_start], ...
     [-pipe_r -pipe_r -pipe_r-2 -pipe_r-2], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
plot([x_pipe_start x_pipe_end], [pipe_r pipe_r], 'k-','LineWidth',2);
plot([x_pipe_start x_pipe_end], [-pipe_r -pipe_r], 'k-','LineWidth',2);

% ----- MEMS -----
x_mems = x_pipe_start + mems_pos;
fill([x_mems-1.5 x_mems+1.5 x_mems+1.5 x_mems-1.5], ...
     [pipe_r pipe_r pipe_r+5 pipe_r+5], [1 0.8 0], 'EdgeColor','k','LineWidth',1.5);
text(x_mems, pipe_r+7, 'MEMS','HorizontalAlignment','center','FontSize',8,...
     'FontWeight','bold','Color',[0.7 0.5 0]);

% ----- Right buffer -----
fill([x_pipe_end x_buf2_end x_buf2_end x_pipe_end], ...
     [pipe_r pipe_r buf_r buf_r], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
fill([x_pipe_end x_buf2_end x_buf2_end x_pipe_end], ...
     [-pipe_r -pipe_r -buf_r -buf_r], [0.75 0.75 0.75], 'EdgeColor','k','LineWidth',1.5);
plot([x_pipe_end x_pipe_end], [pipe_r buf_r], 'k-','LineWidth',2);
plot([x_pipe_end x_pipe_end], [-pipe_r -buf_r], 'k-','LineWidth',2);
plot([x_buf2_end x_buf2_end], [hole_r buf_r], 'k-','LineWidth',2);
plot([x_buf2_end x_buf2_end], [-hole_r -buf_r], 'k-','LineWidth',2);
plot([x_pipe_end x_buf2_end], [buf_r buf_r], 'k-','LineWidth',2);
plot([x_pipe_end x_buf2_end], [-buf_r -buf_r], 'k-','LineWidth',2);

% ----- Gas ports -----
x_gas1 = x_buf1_start + buf_L/2;
x_gas2 = x_pipe_end + buf_L/2;
for xg = [x_gas1 x_gas2]
    plot([xg xg], [-buf_r -buf_r-5], 'b-','LineWidth',2);
    plot([xg-1.5 xg+1.5], [-buf_r-5 -buf_r-5], 'b-','LineWidth',2);
end
text(x_gas1, -buf_r-8, 'Gas IN','HorizontalAlignment','center','FontSize',7,'Color','b');
text(x_gas2, -buf_r-8, 'Gas OUT','HorizontalAlignment','center','FontSize',7,'Color','b');

% ----- Dimension lines -----
y_dim = buf_r + 12;
annotate_dim(gca, x_pipe_start, x_pipe_end, y_dim, sprintf('Pipe %.1fmm', pipe_L));
annotate_dim(gca, x_buf1_start, x_pipe_start, y_dim+7, sprintf('Buf %.1fmm', buf_L));
annotate_dim(gca, x_pipe_end, x_buf2_end, y_dim+7, sprintf('Buf %.1fmm', buf_L));
annotate_dim(gca, x_lens, x_vcsel_cx, -buf_r-14, sprintf('f=%.0fmm', f_lens));

% Beam width marker
plot([x_pipe_start+5 x_pipe_start+5], [0 w_coll], 'm-','LineWidth',1.5);
text(x_pipe_start+7, w_coll/2, sprintf('w=%.1fmm', w_coll), 'FontSize',7,'Color','m');

% Labels
text(x_buf1_start+buf_L/2, 0, 'Buffer','HorizontalAlignment','center','FontSize',8,'Color',[0.3 0.3 0.3]);
text(x_pipe_start+pipe_L/2, 0, 'Pipe (⌀7mm)','HorizontalAlignment','center','FontSize',8,'Color',[0.3 0.3 0.3]);
text(x_pipe_end+buf_L/2, 0, 'Buffer','HorizontalAlignment','center','FontSize',8,'Color',[0.3 0.3 0.3]);

% Lens marker
plot(x_lens, 0, 'ks','MarkerSize',8,'MarkerFaceColor','k');
text(x_lens, -2, sprintf('Lens (shift=%.1f mm)', lens_shift),...
     'HorizontalAlignment','center','FontSize',8,'FontWeight','bold');

% Axis limits
xlim([min(x_vcsel_start-5, -5) x_buf2_end+15]);
ylim([-buf_r-20 buf_r+25]);

%% ==================== HELPER FUNCTION ====================
function annotate_dim(ax, x1, x2, y, txt)
    plot(ax, [x1 x2], [y y], 'k-', 'LineWidth', 1);
    plot(ax, [x1 x1], [y-1 y+1], 'k-', 'LineWidth', 1);
    plot(ax, [x2 x2], [y-1 y+1], 'k-', 'LineWidth', 1);
    text(ax, (x1+x2)/2, y+2, txt, 'HorizontalAlignment', 'center', ...
         'FontSize', 8, 'Color', [0.2 0.2 0.2]);
end

function out = iif(cond, a, b)
    if cond; out = a; else; out = b; end
end