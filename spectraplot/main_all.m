%% CO2 HITRAN Spectra - All Files Combined (with zoomed inset)
% Reads all [N]CO2_HITRAN_*.xlsx files, merges data (unique nu),
% plots transmittance/absorbance vs wavelength with band highlights
% PLUS a small "magnifying glass" inset axes showing a zoomed-in region
clear; clc; close all;

%% --- USER SETTINGS ---
data_folder = 'E:\Hahn-Schickard\hrtian\spectraplot\'; % <-- change to your path
file_pattern = '*.csv';

% Absorption band regions in micrometers
bands = [1.95, 2.15;   % Band 1
         2.66, 2.8;    % Band 2
         4.20, 4.35];  % Band 3
band_colors = [0.9, 0.75, 0.75;   % soft red
               0.75, 0.9, 0.75;   % soft green
               0.75, 0.80, 0.95]; % soft blue
band_labels = {'~2.0 µm band', '~2.6 µm band', '~4.3 µm band'};

% ---- ZOOM INSET SETTINGS (edit these to control the "magnifying glass") ----
zoom_xrange   = [2.00, 2.10];      % [xmin xmax] region (µm) you want to zoom into
zoom_ypad     = 1.15;              % headroom multiplier for inset y-limits
inset_pos     = [0.58 0.55 0.30 0.35]; % [x y w h] in NORMALIZED figure units (0-1)
                                        % -> move this box anywhere you like:
                                        %    x,y = bottom-left corner of inset
                                        %    w,h = width/height of inset
draw_zoom_box = true;               % draw rectangle on main plot marking zoomed region
draw_connectors = true;             % draw connecting lines from box to inset

%% --- LOAD ALL FILES ---
files = dir(fullfile(data_folder, file_pattern));
fprintf('Found %d files.\n', numel(files));

all_nu  = [];
all_abs = [];
for k = 1:numel(files)
    fpath = fullfile(files(k).folder, files(k).name);
    try
        % Read xlsx/csv: first row is header, col1=nu, col2=absorbance
        T = readtable(fpath, 'VariableNamingRule', 'preserve');
        nu_k  = T{:,1};   % wavenumber cm^-1
        abs_k = T{:,2};   % absorbance (or transmittance)
        all_nu  = [all_nu;  nu_k];
        all_abs = [all_abs; abs_k];
        fprintf('  Loaded: %s  (%d rows)\n', files(k).name, numel(nu_k));
    catch ME
        fprintf('  WARNING: Could not read %s — %s\n', files(k).name, ME.message);
    end
end

%% --- MERGE: unique wavenumbers (keep first occurrence) ---
[all_nu_sorted, sort_idx] = sort(all_nu);
all_abs_sorted = all_abs(sort_idx);
[nu_unique, ia] = unique(all_nu_sorted, 'first');
abs_unique = all_abs_sorted(ia);
fprintf('\nTotal unique wavenumber points: %d\n', numel(nu_unique));

%% --- CONVERT to wavelength (µm) ---
wl_um = 10000 ./ nu_unique;   % cm^-1 -> µm

%% --- SORT by wavelength (ascending) ---
[wl_sorted, wi] = sort(wl_um);
abs_sorted = abs_unique(wi);

%% --- MAIN PLOT ---
fig = figure('Color','w','Position',[100 100 1100 480]);
ax  = axes('Parent', fig);
hold(ax, 'on');

% Draw band highlights FIRST (so they appear behind the spectrum)
for b = 1:size(bands,1)
    xpatch = [bands(b,1), bands(b,2), bands(b,2), bands(b,1)];
    ypatch = [0, 0, 1e10, 1e10];   % large enough; axes limits will clip
    fill(ax, xpatch, ypatch, band_colors(b,:), ...
        'EdgeColor','none', 'FaceAlpha', 0.55, ...
        'DisplayName', band_labels{b});
end

% Plot spectrum
plot(ax, wl_sorted, abs_sorted, 'k-', 'LineWidth', 0.8, ...
    'DisplayName', 'CO_2 HITRAN (merged)');

xlabel(ax, 'Wavelength (µm)', 'FontSize', 13, 'FontWeight','bold');
ylabel(ax, 'Absorbance', 'FontSize', 13, 'FontWeight','bold');
title(ax, 'CO_2 Absorption Spectrum — HITRAN (X=0.01, T=300 K, P=1 atm, L=1 cm)', ...
    'FontSize', 13);

xlim(ax, [min(wl_sorted)*0.98, max(wl_sorted)*1.02]);
ylim(ax, [0, max(abs_sorted)*1.15]);
legend(ax, 'show', 'Location', 'northeast', 'FontSize', 10);
grid(ax, 'on');
box(ax, 'on');
set(ax, 'FontSize', 11, 'Layer', 'top');
hold(ax, 'off');

%% --- ZOOM INSET (magnifying-glass style) ---
% Select the data slice inside zoom_xrange
mask = wl_sorted >= zoom_xrange(1) & wl_sorted <= zoom_xrange(2);
wl_zoom  = wl_sorted(mask);
abs_zoom = abs_sorted(mask);

if isempty(wl_zoom)
    warning('No data points found inside zoom_xrange = [%.3f %.3f] µm. Inset skipped.', ...
        zoom_xrange(1), zoom_xrange(2));
else
    % Create small inset axes positioned anywhere on the figure (normalized units)
    ax_inset = axes('Parent', fig, 'Position', inset_pos);
    hold(ax_inset, 'on');

    % Re-draw band highlight(s) that fall inside the zoom range (optional, keeps colors consistent)
    for b = 1:size(bands,1)
        if bands(b,2) >= zoom_xrange(1) && bands(b,1) <= zoom_xrange(2)
            xpatch = [max(bands(b,1),zoom_xrange(1)), min(bands(b,2),zoom_xrange(2)), ...
                      min(bands(b,2),zoom_xrange(2)), max(bands(b,1),zoom_xrange(1))];
            ypatch = [0, 0, 1e10, 1e10];
            fill(ax_inset, xpatch, ypatch, band_colors(b,:), ...
                'EdgeColor','none', 'FaceAlpha', 0.55, 'HandleVisibility','off');
        end
    end

    plot(ax_inset, wl_zoom, abs_zoom, 'k-', 'LineWidth', 1.0);

    xlim(ax_inset, zoom_xrange);
    ylim(ax_inset, [0, max(abs_zoom)*zoom_ypad]);
    box(ax_inset, 'on');
    grid(ax_inset, 'on');
    set(ax_inset, 'FontSize', 8, 'Layer', 'top');
    title(ax_inset, 'Zoomed view', 'FontSize', 9);
    hold(ax_inset, 'off');

    % ---- Draw rectangle on main axes marking the zoomed region ----
    if draw_zoom_box
        y_box = ylim(ax);
        rectangle(ax, 'Position', [zoom_xrange(1), y_box(1), ...
                   zoom_xrange(2)-zoom_xrange(1), y_box(2)-y_box(1)], ...
                   'EdgeColor', [0.2 0.2 0.2], 'LineWidth', 1.0, 'LineStyle', '--');
    end

    % ---- Draw connector lines from the box corners to the inset (annotation, figure-normalized) ----
    if draw_connectors
        % Convert main-axes data coords -> figure-normalized coords
        main_pos = get(ax, 'Position');   % [x y w h] normalized
        xl = xlim(ax); yl = ylim(ax);

        toFigX = @(xd) main_pos(1) + (xd - xl(1))/(xl(2)-xl(1)) * main_pos(3);
        toFigY = @(yd) main_pos(2) + (yd - yl(1))/(yl(2)-yl(1)) * main_pos(4);

        % top-right corner of the zoom box on main axes
        p1x = toFigX(zoom_xrange(2)); p1y = toFigY(y_box(2));
        % bottom-right corner of the zoom box on main axes
        p2x = toFigX(zoom_xrange(2)); p2y = toFigY(y_box(1));

        % nearest corners of the inset (bottom-left & top-left, adjust if inset is placed elsewhere)
        q1x = inset_pos(1); q1y = inset_pos(2) + inset_pos(4); % inset top-left
        q2x = inset_pos(1); q2y = inset_pos(2);                % inset bottom-left

        annotation(fig, 'line', [p1x q1x], [p1y q1y], 'Color', [0.3 0.3 0.3], 'LineStyle', ':');
        annotation(fig, 'line', [p2x q2x], [p2y q2y], 'Color', [0.3 0.3 0.3], 'LineStyle', ':');
    end
end

%% --- Optional: save figure ---
% exportgraphics(fig, fullfile(data_folder, 'CO2_spectrum_with_inset.png'), 'Resolution', 300);
fprintf('\nDone! Plot with zoom inset ready.\n');