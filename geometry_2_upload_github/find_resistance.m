%% ========================================================================
%  FULL SCRIPT: COMSOL Acoustic vs Photoacoustic -> per-branch delta-R
%  (Only Figure 2 displayed; all curves normalised to own max for overlap)
%
%  Branches modeled:
%    Branch1  : series L1,  C1   (independent)
%    Branch23 : series L_23,C_23 (Branch2+Branch3 merged - identical
%               L,C, parallel, same node -> individually unresolvable,
%               symmetric split R2=R3=2*R23 assumed)
%    Branch4a : series L1_val=L_conn_val, C_f2=C_f_val   (independent)
%    Branch4b : series L2_val=L_conn_val, C_top=C_topeff_val (independent)
%
%  Network model (matches LTspice MNA exactly):
%     Y_total(jw) = sum_i 1/(R_i + jw*L_i + 1/(jw*C_i))
%     V(n001)     = I1 / Y_total(jw)
%
%  Method:
%    1) Fit R1,R23,R4a,R4b against COMSOL Acoustic curve   -> baseline R
%    2) Fit R1,R23,R4a,R4b against COMSOL Photoacoustic curve -> total R
%    3) delta_R = R_photo - R_acoustic  (per branch)
% ========================================================================

clear; clc; close all;

%% ---------------- FIXED (KNOWN) BRANCH L, C -----------------------------

% Branch1
L1 = 8315.495636 + 2718.995188 + 1190.478974;
C1 = 1.4307e-11;

% Branch2 & Branch3 merged (identical, parallel)
L2_single = 1190.478974 + 2718.995188 + 5767.209253;
C2_single = (1.85624e-12*8.35807e-13)/(1.85624e-12+8.35807e-13);
L_23 = L2_single/2;
C_23 = C2_single*2;

% Branch4a, Branch4b (reconstructed from schematic param-name reuse)
L_conn_val   = 1190.478974;
C_f_val      = 8.35807e-13;
C_topeff_val = 2.6119e-13;

L4a = L_conn_val;   C4a = C_f_val;       % C_f2 branch
L4b = L_conn_val;   C4b = C_topeff_val;  % C_top branch

%% ---------------- LOAD BOTH COMSOL CURVES -------------------------------

excel_file     = 'acoustics_vs_thermoacoustics.xlsx';   % <-- your file
sheet_name     = 1;
data_start_row = 4;

[f_ac, amp_ac_norm] = load_comsol_curve(excel_file, sheet_name, data_start_row, 'A','B');
[f_ph, amp_ph_norm] = load_comsol_curve(excel_file, sheet_name, data_start_row, 'D','E');

fprintf('Acoustic:      %d points, %.1f - %.1f Hz\n', numel(f_ac), min(f_ac), max(f_ac));
fprintf('Photoacoustic: %d points, %.1f - %.1f Hz\n', numel(f_ph), min(f_ph), max(f_ph));

%% ---------------- LOAD LAB DATA (data_labs.txt) -------------------------
lab_file = 'E:\Hahn-Schickard\comsol\Upload_to_pc\2_helmholtz\3_thermo_acoustics_Helm\data_labs.txt';

fid = fopen(lab_file, 'r');
data_cell = textscan(fid, '%f;%f;%f', 'HeaderLines', 0, 'CommentStyle', '%');
fclose(fid);

offset_lab = data_cell{1};
amp_lab_V  = data_cell{2};
f_lab      = data_cell{3};

valid = ~isnan(f_lab) & ~isnan(amp_lab_V);
f_lab = f_lab(valid);
amp_lab_V = amp_lab_V(valid);

fprintf('Lab data:      %d points, %.1f - %.1f Hz\n', numel(f_lab), min(f_lab), max(f_lab));

%% ---------------- FIGURE 2: NORMALISE EACH CURVE TO ITS OWN MAX ---------
%  Now all three curves peak at 1, so they overlap perfectly in shape comparison.
amp_ac_plot = amp_ac_norm / max(amp_ac_norm);
amp_ph_plot = amp_ph_norm / max(amp_ph_norm);
amp_lab_plot = amp_lab_V / max(amp_lab_V);   % lab data not yet normalised

% Plot with lines only (no markers)
figure;
hold on;
plot(f_ac, amp_ac_plot, 'r-', 'LineWidth',1.5, 'DisplayName','COMSOL Acoustic');
plot(f_ph, amp_ph_plot, 'b-', 'LineWidth',1.5, 'DisplayName','COMSOL Photoacoustic');
plot(f_lab, amp_lab_plot, 'Color',[0 0.5 0], 'LineWidth',1.5, 'DisplayName','Lab Data');
set(gca,'XScale','log','YScale','log');
grid on;
xlabel('Frequency (Hz)');
ylabel('Normalised Amplitude (a.u.)');
title('COMSOL Acoustic, Photoacoustic, and Lab Data (normalised to peak=1)');
legend show;
hold off;

%% ---------------- FIT 1: ACOUSTIC (baseline R) ---------------------------
%  Fitting still uses the ORIGINAL (unscaled) data.
[R1_ac, R23_ac, R4a_ac, R4b_ac] = fit_branch_R(f_ac, amp_ac_norm, ...
    L1,C1, L_23,C_23, L4a,C4a, L4b,C4b);

fprintf('\n---- Baseline R (fit to Acoustic curve) ----\n');
fprintf('R1_ac   = %.6g\n', R1_ac);
fprintf('R23_ac  = %.6g  (R2=R3= %.6g)\n', R23_ac, 2*R23_ac);
fprintf('R4a_ac  = %.6g\n', R4a_ac);
fprintf('R4b_ac  = %.6g\n', R4b_ac);

%% ---------------- FIT 2: PHOTOACOUSTIC (total R) -------------------------
[R1_ph, R23_ph, R4a_ph, R4b_ph] = fit_branch_R(f_ph, amp_ph_norm, ...
    L1,C1, L_23,C_23, L4a,C4a, L4b,C4b);

fprintf('\n---- Total R (fit to Photoacoustic curve) ----\n');
fprintf('R1_ph   = %.6g\n', R1_ph);
fprintf('R23_ph  = %.6g  (R2=R3= %.6g)\n', R23_ph, 2*R23_ph);
fprintf('R4a_ph  = %.6g\n', R4a_ph);
fprintf('R4b_ph  = %.6g\n', R4b_ph);

%% ---------------- DELTA-R (the actual answer) ---------------------------
dR1  = R1_ph  - R1_ac;
dR23 = R23_ph - R23_ac;
dR4a = R4a_ph - R4a_ac;
dR4b = R4b_ph - R4b_ac;

fprintf('\n================ DELTA-R (Acoustic -> Photoacoustic) ================\n');
fprintf('Branch1           : delta_R1  = %.6g\n', dR1);
fprintf('Branch2 & Branch3 : delta_R23(merged) = %.6g -> per-branch (symmetric) = %.6g each\n', dR23, 2*dR23);
fprintf('Branch4a (C_f2)   : delta_R4a = %.6g\n', dR4a);
fprintf('Branch4b (C_top)  : delta_R4b = %.6g\n', dR4b);

fprintf('\n---- LTspice .param (ADD to acoustic-baseline circuit) ----\n');
fprintf('.param R_neck_val   = %.6g\n', dR1);
fprintf('.param R_conn_val   = %.6g   ; Branch2 AND Branch3 - same value\n', 2*dR23);
fprintf('.param R_f2_val     = %.6g   ; Branch4a (C_f2 side)\n', dR4a);
fprintf('.param R_top_val    = %.6g   ; Branch4b (C_top side)\n', dR4b);

%% ======================================================================
%  LOCAL FUNCTIONS
%% ======================================================================

function [f, amp_norm] = load_comsol_curve(excel_file, sheet_name, start_row, col_f, col_db)
    rng = sprintf('%s%d:%s%d', col_f, start_row, col_db, 100000);
    opts_imp = detectImportOptions(excel_file, 'Sheet', sheet_name, 'Range', rng);
    Ttab = readtable(excel_file, opts_imp);
    Ttab = rmmissing(Ttab);
    f  = Ttab{:,1};
    db = Ttab{:,2};
    amp = 10.^(db/20);
    amp_norm = amp/max(amp);
end

function [R1_fit, R23_fit, R4a_fit, R4b_fit] = fit_branch_R(f_tgt, amp_tgt_norm, ...
        L1,C1, L23,C23, L4a,C4a, L4b,C4b)

    x0 = [5e4, 5e4, 5e4, 5e4];
    lb = [1,1,1,1];
    ub = [1e12,1e12,1e12,1e12];

    opts = optimoptions('lsqnonlin','Display','off', ...
        'MaxFunctionEvaluations',10000,'MaxIterations',3000, ...
        'FunctionTolerance',1e-12,'StepTolerance',1e-12);

    cost = @(x) residuals(x, f_tgt, amp_tgt_norm, L1,C1,L23,C23,L4a,C4a,L4b,C4b);
    x_fit = lsqnonlin(cost, x0, lb, ub, opts);

    R1_fit  = x_fit(1);
    R23_fit = x_fit(2);
    R4a_fit = x_fit(3);
    R4b_fit = x_fit(4);
end

function res = residuals(x, f_tgt, amp_tgt_norm, L1,C1,L23,C23,L4a,C4a,L4b,C4b)
    R1=x(1); R23=x(2); R4a=x(3); R4b=x(4);
    V = network_response(f_tgt, R1,L1,C1, R23,L23,C23, R4a,L4a,C4a, R4b,L4b,C4b);
    Vn = abs(V)/max(abs(V));
    res = 20*log10(Vn+1e-12) - 20*log10(amp_tgt_norm+1e-12);
end

function V = network_response(f, R1,L1,C1, R23,L23,C23, R4a,L4a,C4a, R4b,L4b,C4b)
    w = 2*pi*f(:);
    Z1   = R1  + 1j*w*L1  + 1./(1j*w*C1);
    Z23  = R23 + 1j*w*L23 + 1./(1j*w*C23);
    Z4a  = R4a + 1j*w*L4a + 1./(1j*w*C4a);
    Z4b  = R4b + 1j*w*L4b + 1./(1j*w*C4b);

    Ytot = 1./Z1 + 1./Z23 + 1./Z4a + 1./Z4b;

    I1 = 1;
    V = I1 ./ Ytot;
end
