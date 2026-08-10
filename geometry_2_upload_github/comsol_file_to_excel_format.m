% =========================================================================
% Export ACOUSTIC data only -> Excel (Only LC / RLC style block)
% =========================================================================

acousticFile = 'E:\Hahn-Schickard\comsol\Longitudanal -6_june\results_avg_prassure\2_photoacoustic.txt';

% -------------------------------------------------------------------------
% >>> EDIT THESE BEFORE EACH RUN <<<
% -------------------------------------------------------------------------
exportLabel = 'Acoustic (COMSOL)';        % short title shown in row 1
exportDescr = 'helmholtz_acoustic.mph';   % subtitle shown in row 2
exportFile  = 'graphs_export_2.xlsx';       % running Excel file (auto-created)
            
% =========================================================================
% Read the COMSOL acoustic file
% =========================================================================
text  = fileread(acousticFile);
lines = strsplit(text, '\n');

headerLine = '';
for i = 1:length(lines)
    if contains(lines{i}, 'p_avg (Pa) @ freq=')
        headerLine = lines{i};
        break;
    end
end
if isempty(headerLine)
    error('Header not found in: %s', acousticFile);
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
    error('Data line not found in: %s', acousticFile);
end

allVals  = str2double(strsplit(strtrim(dataLine)));
pressure = allVals(4:end);
n        = min(length(pressure), length(freq));
pressure = pressure(1:n);
freq     = freq(1:n);

% Normalize to peak (linear) and get dB
pressure_norm = abs(pressure) / max(abs(pressure));
pressure_dBV  = 20*log10(abs(pressure));

fprintf('Acoustic : %d points, %.2f - %.2f Hz\n', length(freq), min(freq), max(freq));

% =========================================================================
% Write to Excel as one labeled block (append to the right if file exists)
% =========================================================================
freq          = freq(:);
pressure_norm = pressure_norm(:);
pressure_dBV  = pressure_dBV(:);

nDataCols = 3;   % Frequency, signal (V), signal (dBV)
gapCols   = 1;   % blank column between blocks

if isfile(exportFile)
    existing = readcell(exportFile, 'Sheet', 1);
    nExistingCols = size(existing, 2);
    startCol = nExistingCols + gapCols + 1;
else
    startCol = 1;
end

nRows = length(freq) + 3;   % 3 header rows + data
block = cell(nRows, nDataCols);
block{1,1} = exportLabel;
block{2,1} = exportDescr;
block(3,:) = {'Frequency (Hz)', 'signal (V)', 'signal (dBV)'};
block(4:end,1) = num2cell(freq);
block(4:end,2) = num2cell(pressure_norm);
block(4:end,3) = num2cell(pressure_dBV);

startColLetter = colnum2letter(startCol);
writecell(block, exportFile, 'Sheet', 1, 'Range', sprintf('%s1', startColLetter));

fprintf('Exported "%s" -> %s (columns %s:%s)\n', exportLabel, exportFile, ...
    startColLetter, colnum2letter(startCol + nDataCols - 1));

% =========================================================================
function letter = colnum2letter(n)
    letter = '';
    while n > 0
        r = mod(n-1, 26);
        letter = [char(65+r), letter]; %#ok<AGROW>
        n = floor((n-1)/26);
    end
end