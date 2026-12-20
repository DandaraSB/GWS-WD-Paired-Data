function D = readRIMAS_output(wd, cht)
% READRIMAS_OUTPUT  Read water-level time series exported from RIMAS/CPRM.
%
%   D = readRIMAS_OUTPUT(wd, cht) navigates to the well subdirectory
%   <wd>\<cht>, reads water-level measurements and dates from the Excel
%   file 'RimasWeb_Exportacao_Dados_Nivel_Dagua.xls', and returns them as
%   a two-column matrix.
%
%   Inputs:
%     wd   - Base working directory path (char vector/string).
%     cht  - Well identifier / subfolder name (e.g., '27888').
%
%   Output:
%     D    - Two-column matrix: [datenum, water_level (m)].
%
%   Notes:
%     - Assumes the Excel file has 3 header rows (data starts at row 4),
%       with dates in column 2 ('mmm/dd/yy') and water levels in column 4.
%     - Uses Windows-style backslash path separator ('\').

    % Change to the well-specific subdirectory and read the Excel export
    cd([wd '\' cht]);
    [num, txt, raw] = xlsread('RimasWeb_Exportacao_Dados_Nivel_Dagua.xls');

    % Extract water level (m) and convert observation dates to datenum
    WL = num(4:end, 4);
    DY = datenum(txt(4:end, 2), 'mmm/dd/yy');
    D  = [DY, WL];

    % Return to the original working directory
    cd(wd);

    % Optional diagnostic plot (set iplot = 1 to enable)
    iplot = 0;
    if iplot == 1
        figure;
        subplot(211);
        plot(DY, WL, 'ok', 'MarkerSize', 2);
        % wx = axis; wx(3:4) = median(WL) + [-4 3]; axis(wx);
        xticks = get(gca, 'Xtick');
        axis ij;  % Invert y-axis so depth increases downward
        set(gca, 'xticklabel', datestr(xticks, 'mm/yyyy'));
        ylabel('Water Level (m)');
        title(['RIMAS/CPRM Station - ' cht]);
        grid on;
    end
end

