%Import the data file of HITRAN
clear; clc; close all;

data_folder = uigetdir('', 'Select folder containing CO2 HITRAN CSV files');
if data_folder == 0
    error('Folder selection cancelled.');
end

file_pattern = '*.csv';
files = dir(fullfile(data_folder, file_pattern));
fprintf('Found %d files.\n', numel(files));

all_nu  = [];
all_abs = [];
for k = 1:numel(files)
    fpath = fullfile(files(k).folder, files(k).name);
    try
        T = readtable(fpath, 'VariableNamingRule', 'preserve');
        nu_k  = T{:,1};
        abs_k = T{:,2};
        all_nu  = [all_nu;  nu_k];
        all_abs = [all_abs; abs_k];
    catch
        fprintf('Could not read %s\n', files(k).name);
    end
end

[all_nu_sorted, sort_idx] = sort(all_nu);
all_abs_sorted = all_abs(sort_idx);
[nu_unique, ia] = unique(all_nu_sorted, 'first');
abs_unique = all_abs_sorted(ia);
fprintf('Total unique points: %d\n', numel(nu_unique));

wl_um = 10000 ./ nu_unique;
[wl_sorted, wi] = sort(wl_um);
abs_sorted = abs_unique(wi);

bands = [1.95, 2.15; 2.66, 2.8; 4.20, 4.35];
band_colors = [0.9, 0.75, 0.75; 0.75, 0.9, 0.75; 0.75, 0.80, 0.95];
band_labels = {'~2.0 µm band', '~2.6 µm band', '~4.3 µm band'};

zoom_xrange = [2.00, 2.10];
zoom_ypad   = 1.15;
inset_pos   = [0.58 0.55 0.30 0.35];
draw_zoom_box = true;
draw_connectors = true;

fig = figure('Color','w');
ax = axes('Parent', fig);
hold(ax, 'on');

for b = 1:size(bands,1)
    xpatch = [bands(b,1), bands(b,2), bands(b,2), bands(b,1)];
    ypatch = [0, 0, 1e10, 1e10];
    fill(ax, xpatch, ypatch, band_colors(b,:), ...
        'EdgeColor','none', 'FaceAlpha', 0.55, ...
        'DisplayName', band_labels{b});
end

plot(ax, wl_sorted, abs_sorted, 'k-', 'LineWidth', 0.8, ...
    'DisplayName', 'CO_2 HITRAN (merged)');

xlabel(ax, 'Wavelength (µm)', 'FontSize', 13, 'FontWeight','bold');
ylabel(ax, 'Absorbance', 'FontSize', 13, 'FontWeight','bold');
title(ax, 'CO_2 Absorption Spectrum — HITRAN', 'FontSize', 13);
xlim(ax, [min(wl_sorted)*0.98, max(wl_sorted)*1.02]);
ylim(ax, [0, max(abs_sorted)*1.15]);
legend(ax, 'show', 'Location', 'northeast', 'FontSize', 10);
grid(ax, 'on');
box(ax, 'on');
set(ax, 'FontSize', 11, 'Layer', 'top');
hold(ax, 'off');

mask = wl_sorted >= zoom_xrange(1) & wl_sorted <= zoom_xrange(2);
wl_zoom  = wl_sorted(mask);
abs_zoom = abs_sorted(mask);

if ~isempty(wl_zoom)
    ax_inset = axes('Parent', fig, 'Position', inset_pos);
    hold(ax_inset, 'on');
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

    if draw_zoom_box
        y_box = ylim(ax);
        rectangle(ax, 'Position', [zoom_xrange(1), y_box(1), ...
                   zoom_xrange(2)-zoom_xrange(1), y_box(2)-y_box(1)], ...
                   'EdgeColor', [0.2 0.2 0.2], 'LineWidth', 1.0, 'LineStyle', '--');
    end

    if draw_connectors
        main_pos = get(ax, 'Position');
        xl = xlim(ax); yl = ylim(ax);
        toFigX = @(xd) main_pos(1) + (xd - xl(1))/(xl(2)-xl(1)) * main_pos(3);
        toFigY = @(yd) main_pos(2) + (yd - yl(1))/(yl(2)-yl(1)) * main_pos(4);
        p1x = toFigX(zoom_xrange(2)); p1y = toFigY(y_box(2));
        p2x = toFigX(zoom_xrange(2)); p2y = toFigY(y_box(1));
        q1x = inset_pos(1); q1y = inset_pos(2) + inset_pos(4);
        q2x = inset_pos(1); q2y = inset_pos(2);
        annotation(fig, 'line', [p1x q1x], [p1y q1y], 'Color', [0.3 0.3 0.3], 'LineStyle', ':');
        annotation(fig, 'line', [p2x q2x], [p2y q2y], 'Color', [0.3 0.3 0.3], 'LineStyle', ':');
    end
else
    warning('No data points in zoom range; inset skipped.');
end

fprintf('Done.\n');
