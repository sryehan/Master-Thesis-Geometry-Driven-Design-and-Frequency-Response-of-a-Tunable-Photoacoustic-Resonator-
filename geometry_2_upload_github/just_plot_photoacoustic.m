% =========================================================================
% Standalone: Plot Photoacoustic Data (COMSOL) – Log‑Log, Normalized
% =========================================================================

folder            = 'E:\Hahn-Schickard\comsol\Longitudanal -6_june\results_avg_prassure';
photoacousticFile = fullfile(folder, '2_photoacoustic.txt');

% -------------------------------------------------------------------------
% Helper function to read COMSOL text files
% -------------------------------------------------------------------------
function [freq, pressure] = readCOMSOL(filename)
    text  = fileread(filename);
    lines = strsplit(text, '\n');

    headerLine = '';
    for i = 1:length(lines)
        if contains(lines{i}, 'p_avg (Pa) @ freq=')
            headerLine = lines{i};
            break;
        end
    end
    if isempty(headerLine)
        error('Header not found in: %s', filename);
    end

    tokens = regexp(headerLine, 'freq=\s*([0-9.]+)', 'tokens');
    freq   = cellfun(@(x) str2double(x{1}), tokens);

    dataLine = '';
    for i = 1:length(lines)
        line = strtrim(lines{i});
        if isempty(line), continue; end
        if ~isempty(regexp(line, '^-?[0-9]', 'once'))
            dataLine = line;
            break;
        end
    end
    if isempty(dataLine)
        error('Data line not found in: %s', filename);
    end

    allVals  = str2double(strsplit(strtrim(dataLine)));
    pressure = allVals(4:end);
    n        = min(length(pressure), length(freq));
    pressure = pressure(1:n);
    freq     = freq(1:n);
end

% -------------------------------------------------------------------------
% Load photoacoustic data
% -------------------------------------------------------------------------
[freq_ph, pres_ph] = readCOMSOL(photoacousticFile);
fprintf('Photoacoustic data: %d points,  %.2f – %.2f Hz\n', ...
        length(freq_ph), min(freq_ph), max(freq_ph));

% Normalize to its own peak
pres_ph_norm = abs(pres_ph) / max(abs(pres_ph));

% -------------------------------------------------------------------------
% Plot
% -------------------------------------------------------------------------
figure('Name', 'Photoacoustic Response (COMSOL)', ...
       'Color', 'w', 'Position', [100 100 800 500]);

loglog(freq_ph, pres_ph_norm, 'b-', 'LineWidth', 2.0);

xlabel('Frequency (Hz)', 'FontSize', 13);
ylabel('Normalized Amplitude (a.u.)', 'FontSize', 13);
title('Photoacoustic Signal – COMSOL Simulation', 'FontSize', 13);
grid on;

% (Optional) Uncomment to set axis limits manually:
% xlim([min(freq_ph), max(freq_ph)]);
% ylim([1e-4, 1.1]);
