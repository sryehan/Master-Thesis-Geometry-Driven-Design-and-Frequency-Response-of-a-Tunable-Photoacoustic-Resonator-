clear; clc; close all;

%% 0) USER SETTINGS
folderPath = 'E:\Hahn-Schickard\comsol\Upload_to_pc\3_Matlab';
fileName   = 'final_data_thesis.xlsx';   % change if needed
sheetName  = 'Sheet1';
dataStartRow = 5;                       % data starts at row 5

fullFilePath = fullfile(folderPath, fileName);

%% 1) READ ALL DATASETS FROM EXCEL
raw = readcell(fullFilePath, 'Sheet', sheetName);
[nRows, nCols] = size(raw);

datasetNames  = {};   % e.g. "data 1"
datasetLegend = {};   % row2 description -> legend text
freqData      = {};
sigData       = {};

for col = 1:nCols
    cellVal = raw{1, col};
    if ~(ischar(cellVal) || isstring(cellVal))
        continue;
    end
    cellVal = strtrim(char(cellVal));

    if isempty(regexpi(cellVal, '^data\s*\d+', 'once'))
        continue;   
    end

    name = cellVal;

    legendTxt = '';
    if nRows >= 2
        lv = raw{2, col};
        if ischar(lv) || isstring(lv)
            legendTxt = strtrim(char(lv));
        end
    end
    if isempty(legendTxt)
        legendTxt = name;
    end

    freqCol = col;
    sigCol  = col + 1;
    if sigCol > nCols
        continue;
    end

    fVec = [];
    sVec = [];
    r = dataStartRow;
    while r <= nRows
        fv = raw{r, freqCol};
        sv = raw{r, sigCol};
        if ~(isnumeric(fv) && isnumeric(sv)) || isempty(fv) || isempty(sv) ...
                || any(isnan(fv)) || any(isnan(sv))
            break;
        end
        fVec(end+1,1) = fv;
        sVec(end+1,1) = sv;
        r = r + 1;
    end

    if ~isempty(fVec)
        datasetNames{end+1}  = name;
        datasetLegend{end+1} = legendTxt;
        freqData{end+1}      = fVec;
        sigData{end+1}       = sVec;
    end
end

nDatasets = numel(datasetNames);
if nDatasets == 0
    error('No datasets found. Check Excel format.');
end

fprintf('Total %d datasets found:\n', nDatasets);
for k = 1:nDatasets
    fprintf('  %d) %s  ->  %s\n', k, datasetNames{k}, datasetLegend{k});
end

%% 2) FIXED COLORS PER DATASET  (UPDATED)
colorTable = containers.Map();
colorTable('data1')  = [0.00, 0.00, 0.00];   % black      #000000
colorTable('data2')  = [0.90, 0.62, 0.00];   % orange     #E69F00
colorTable('data3')  = [0.34, 0.71, 0.91];   % sky blue   #56B4E9
colorTable('data4')  = [0.00, 0.62, 0.45];   % green      #009E73
colorTable('data5')  = [0.94, 0.89, 0.26];   % yellow     #F0E442
colorTable('data6')  = [0.00, 0.45, 0.70];   % blue       #0072B2   (fixed)
colorTable('data7')  = [0.84, 0.37, 0.00];   % vermilion  #D55E00
colorTable('data8')  = [0.80, 0.47, 0.65];   % pink       #CC79A7
colorTable('data9')  = [0.60, 0.60, 0.60];   % gray       #999999
colorTable('data10') = [1.00, 0.00, 0.00];   % red        #FF0000   (fixed)
colorTable('data11') = [0.72, 0.27, 1.00];   % violet     #B845FF
colorTable('data12') = [0.64, 0.08, 0.18];   % maroon     #A4142E
colorTable('data13') = [0.60, 0.40, 0.20];   % brown      #996633
colorTable('data14') = [0.90, 0.30, 0.60];   % magenta    #E64D99

fallbackPalette = lines(20);
fallbackIdx = 1;

colorList = zeros(nDatasets, 3);
for k = 1:nDatasets
    key = lower(regexprep(datasetNames{k}, '\s+', ''));
    if isKey(colorTable, key)
        colorList(k,:) = colorTable(key);
    else
        colorList(k,:) = fallbackPalette(mod(fallbackIdx-1,20)+1, :);
        fallbackIdx = fallbackIdx + 1;
    end
end

%% 3) CHECKBOXES FOR DATASET SELECTION
rowH   = 26;
btnRowH = 40;
winH   = 90 + btnRowH + rowH*nDatasets;
selFig = figure('Name', 'Select datasets to plot', 'NumberTitle', 'off', ...
    'MenuBar', 'none', 'ToolBar', 'none', 'Resize', 'off', ...
    'Position', [400, 250, 460, winH]);

uicontrol(selFig, 'Style', 'text', ...
    'String', 'Which datasets to plot? (Tick)', ...
    'FontWeight', 'bold', 'FontSize', 10, ...
    'HorizontalAlignment', 'left', ...
    'Position', [20, winH-35, 420, 22]);

checkAllBtn = uicontrol(selFig, 'Style', 'pushbutton', 'String', 'Check All', ...
    'FontSize', 9, 'Position', [20, winH-70, 200, 26]);
uncheckAllBtn = uicontrol(selFig, 'Style', 'pushbutton', 'String', 'Uncheck All', ...
    'FontSize', 9, 'Position', [240, winH-70, 200, 26]);

chkHandles = gobjects(nDatasets,1);
for k = 1:nDatasets
    yPos = winH - 70 - btnRowH - rowH*(k-1) + 14;
    labelStr = sprintf('%s   (%s)', datasetNames{k}, datasetLegend{k});
    chkHandles(k) = uicontrol(selFig, 'Style', 'checkbox', ...
        'String', labelStr, 'Value', 0, ...
        'FontSize', 9, ...
        'Position', [30, yPos, 410, 22]);
end

set(checkAllBtn,   'Callback', @(src,evt) set(chkHandles, 'Value', 1));
set(uncheckAllBtn, 'Callback', @(src,evt) set(chkHandles, 'Value', 0));

uicontrol(selFig, 'Style', 'pushbutton', 'String', 'Plot Selected Data', ...
    'FontWeight', 'bold', 'Position', [150, 15, 160, 30], ...
    'Callback', @(src,evt) uiresume(selFig));

uiwait(selFig);

selectedIdx = false(nDatasets,1);
for k = 1:nDatasets
    selectedIdx(k) = get(chkHandles(k), 'Value') == 1;
end
close(selFig);

if ~any(selectedIdx)
    error('No dataset selected. Aborting.');
end

%% 4) NORMALIZE AND PLOT
figure('Name', 'Normalized Frequency Response', 'Color', 'w');
hold on;

selList = find(selectedIdx);
for kk = 1:numel(selList)
    k = selList(kk);
    freqVec = freqData{k};
    dBVvec  = sigData{k};

    ampLinear = 10.^(dBVvec/20);
    ampNorm   = ampLinear / max(ampLinear);

    loglog(freqVec, ampNorm, 'Color', colorList(k,:), ...
        'LineWidth', 1.5, 'DisplayName', datasetLegend{k});
end

hold off;
set(gca, 'XScale', 'log', 'YScale', 'log');
xlabel('Frequency f (Hz)');
ylabel('Normalized Amplitude (a.u.)');
title('Comparison of Selected Data (Normalized)');
legend('show', 'Location', 'best', 'Interpreter', 'none');
grid on;
box on;

%% 5) SAVE PLOT
saveas(gcf, fullfile(folderPath, 'normalized_comparison_plot.png'));
saveas(gcf, fullfile(folderPath, 'normalized_comparison_plot.fig'));

fprintf('Plot saved to:\n%s\n', fullfile(folderPath, 'normalized_comparison_plot.png'));
