%% ========================================================================
%  WD-GWS Analysis Script (Illustrative Program)
%  ========================================================================
%  Purpose:
%    Replicates the Water Depth (WD / WL) vs. GRACE Groundwater Storage
%    (GWS) regression and diagnostic analysis for RIMAS Well 27888.
%    Corresponds to Rank 3 in Table 1.
%
%  Workflow:
%    1. Load well metadata and RIMAS water-level time series.
%    2. Load GRACE-derived Groundwater Storage (GWS) anomalies.
%    3. Align and pair WD and GWS observations by orbital pass dates.
%    4. Perform linear regression and Cook's distance outlier detection.
%    5. Plot time series, Cook's distance, cross-plot, and model metrics
%       (NSE, KGE, PBIAS), with optional outlier-excluded display.
%
%  External Dependencies (must be on MATLAB path):
%    - readRIMAS.m  : Reads RIMAS water-level data
%    - readGRACE_GWS.m     : Reads GRACE-GWS time series
%    - PickData.m           : Pairs overlapping WD and GWS records
%    - NSEKGEPBIAS.m       : Computes NSE, KGE, and PBIAS metrics
%  ========================================================================

clear;
wd = pwd;  % Current working directory

%% 1) Read RIMAS Well Data and Metadata
cht = '27888';           % RIMAS well identifier
caq = 'Guarani ';        % Aquifer name (Serra Geral at the base)
Lat = 215811;            % Latitude (DMS format: 21°58'11")
Lon = 482334;            % Longitude (DMS format: 48°23'34")
Num = 3;                 % Rank/index number in Table 1
Elv = 471.01;            % Ground surface elevation (m)
vzs = 0.882;             % Specific capacity (m^3/h/m)
vze = 6.5;               % Stabilized pumping flow rate (m^3/h)
nst = 4.75;              % Static water level (m)
ndi = 12.12;             % Dynamic water level (m)
prb = 16.4;              % Well base depth (m)

wL = readRIMAS(wd, cht);         % [datenum, water_level (m)]
ti = min(wL(:,1));               % Start date of well record
tf = max(wL(:,1));               % End date of well record

%% 2) Read GRACE-GWS Data
dG = readGRACE_GWS(wd, cht, 0, 13);
iT = 4;  % Unused index placeholder retained from original script

%% 3) Identify Overlapping WD-GWS Records by Orbital Pass
% Align well water levels (wL) with GRACE-GWS (dG) within [ti, tf]
[DD, wLL, tWT] = PickData(wL, dG, ti, tf, 2, 450);

% Locate key reference points in the paired dataset DD:
%   Col 1: datenum | Col 2: WL (m) | Col 3: Delta GWS (cm)
t2016 = datenum(2016, 3, 1);        % Drought season onset
[~, iS] = min(abs(DD(:,1) - t2016));

wLs = DD(iS,  2);  wTs = DD(iS,  1);  % Start of drought (Mar 2016)
wLi = DD(1,   2);  wTi = DD(1,   1);  % Initial observation
wLp = DD(end, 2);  wTp = DD(end, 1);  % Final/present observation

%% 4) Linear Regression and Outlier Analysis (Cook's Distance)
% Full-dataset linear regression: Delta_GWS = beta(1) + beta(2) * WL
A       = regstats(DD(:,3), DD(:,2), 'linear', 'all');
R2      = A.rsquare;      % Coefficient of determination (R^2)
ba      = A.beta;         % Regression coefficients [intercept; slope]
coVba   = A.covb;         % Coefficient covariance matrix
se      = A.tstat.se;     % Standard errors of coefficients
dfe     = A.tstat.dfe;    % Degrees of freedom
t95     = tinv(0.975, dfe); % Critical t-value for 95% confidence interval
baERR95 = se * t95;       % 95% confidence interval half-widths
baERR   = baERR95;        % Selected uncertainty metric for reporting
yr      = A.yhat;         % Predicted Delta GWS values
ypValue = A.fstat;        % F-statistic structure

% Pearson correlation between WL and Delta GWS
[RHO, PVAL] = corr(DD(:,2), DD(:,3));

% Cook's distance threshold (4 / n) for identifying influential outliers
nCook = length(A.cookd);
ICook = (1:nCook)';
cutn4 = 4 / nCook;
iCk   = A.cookd >  cutn4;  % Indices of outliers (exceeding threshold)
kCk   = A.cookd <= cutn4;  % Indices to keep (within threshold)

% Secondary regression with Cook's distance outliers removed
xCk = DD(kCk, 2);
yCk = DD(kCk, 3);
ACk = regstats(yCk, xCk, 'linear', 'all');

% Display flag: 0 = plot full dataset results; 1 = plot results after removing outliers
pCook = 0;

%% 5) Visualization and Diagnostic Plots
figure('units', 'normalized', 'outerposition', [0 0 1 1]);

% --- Panel A: Dual-axis time series (WL vs. Delta GWS) ---
subplot(2, 4, 1:3);
[Ax, Esq, Dir] = plotyy(wL(:,1), wL(:,2), tWT(:,1), tWT(:,2));
set(Esq,'color','b','LineWidth',1)
set(Dir,'color','r','LineWidth',1)
set(Ax(1), 'YColor', 'b');
set(Ax(2), 'YColor', 'r');
yLmin=floor(min( wL(:,2)));
yLmax= ceil(max( wL(:,2)));yTL=[yLmin:1:yLmax]';
yRmin=floor(min(tWT(:,2)));
yRmax=ceil(max(tWT(:,2)));yTR=[ceil(yRmin/10)*10:10:ceil(yRmax/10)*10]';
ylim(Ax(1), [yLmin, yLmax]);
ylim(Ax(2), [yRmin, yRmax]);
set(Ax(1),'YTick',yTL);
set(Ax(2),'YTick',yTR);
hold on;
plot(DD(:,1),      DD(:,2),      'ob', 'MarkerSize', 3,  'MarkerFaceColor', 'w'); % Paired points
plot(DD(iCk,1),    DD(iCk,2),    'xk', 'MarkerSize', 8);                          % Cook outliers
plot(wTp,          wLp,          'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'r'); % Final point
plot(wTi,          wLi,          'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'b'); % Initial point
plot(wTs,          wLs,          'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'y'); % Mar 2016 point
hold off;

ylabel(Ax(1), 'WL (m)');             % Left y-axis (inverted below)
ylabel(Ax(2), '{\Delta GWS} (cm)');  % Right y-axis
axis ij; grid on;
title(['RIMAS-' cht]);

xticks = get(gca, 'Xtick');
set(gca, 'xticklabel', datestr(xticks, 'mmm-yyyy'));

% --- Panel B: Cook's distance diagnostics ---
chw = ['D_i=' num2str(cutn4, 3)];
subplot(245);
plot(ICook, A.cookd, 'k');
axis square;
ww = axis; ww(4) = 0.5;
hold on;
plot(ww(1:2), cutn4 * [1 1], '--k', 'LineWidth', 1);    % Threshold line (4/n)
plot(ICook(iCk), A.cookd(iCk), 'ok', 'MarkerSize', 5);
plot(ICook(iCk), A.cookd(iCk), 'xk', 'MarkerSize', 8);
hold off;

text(ICook(10), 1.2 * cutn4, chw, 'color', 'k');
text(ICook(10), 1.5 * cutn4, num2str(sum(iCk)), 'color', 'k');
xlabel('Index ');
ylabel('Cook distance');

% --- Panel C: WL vs. Delta GWS cross-plot and regression line ---
subplot(246);
plot(DD(:,2), DD(:,3), 'ok', 'MarkerSize', 5, 'MarkerFaceColor', [1 1 1] * 0.9);
hold on;
plot(DD(iCk,2), DD(iCk,3), 'xk', 'MarkerSize', 8);
plot(DD(end,2), DD(end,3), 'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'r');
plot(DD(1,2),   DD(1,3),   'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'b');
plot(DD(iS,2),  DD(iS,3),  'pk', 'MarkerSize', 16, 'MarkerFaceColor', 'y');
plot(DD(:,2),   yr,        '-k', 'LineWidth', 1.5);  % Full-dataset linear fit
hold off;

xlabel('WL (m)');
ylabel('\Delta GWS (cm)');
axis square;

% --- Panel D: Regression statistics summary (full dataset) ---
shtxt = -0.0;
if pCook == 0
    subplot(247);
    cR = ['{R^2=}' num2str(0.01 * round(100 * R2))];
    text(shtxt, 1.00, cR);
    if ~isnan(RHO)
        text(shtxt, 0.90, ['CorrIndex = ' num2str(RHO)]);
    end
    ch1 = [num2str(round(ba(2))) '(' num2str(baERR(2), 2) ')'];
    ch2 = [num2str(round(ba(1))) '(' num2str(baERR(1), 3) ')'];
    text(shtxt, 0.80, ['\Delta GWS = ' ch1 ' WL +' ch2]);
    text(shtxt, 0.70, ['WL_P = ' num2str(wLp, 3) ' (m)']);
    text(shtxt, 0.60, ['WL_I = ' num2str(wLi, 3) ' (m)']);

    % Total GWS change over the full record
    gwsR = ba(2) * (wLp - wLi);
    eRR  = abs(wLp - wLi) * baERR(2);
    text(shtxt, 0.50, ['\Delta GWS_{total} = ' num2str(gwsR, 3) '(' num2str(eRR, 3) ') (cm)']);

    % GWS change and annual lowering rate since Mar 2016
    gws13 = ba(2) * (wLp - wLs);
    eRR   = abs(wLp - wLs) * baERR(2);
    text(shtxt, 0.40, ['\Delta GWS_{2016} = ' num2str(gws13, 3) '(' num2str(eRR, 2) ') (cm)']);

    mmY13 = 10 * gws13 / ((tf - t2016) / 365);
    eRR   = 10 * eRR   / ((tf - t2016) / 365);
    text(shtxt, 0.30, ['Lowering_{2016} = ' num2str(mmY13, 3) '(' num2str(eRR, 2) ')  (mm/year)']);

    text(shtxt, 0.20, num2str(Num));
    text(shtxt, 0.10, ['Cross plot points = ' num2str(length(DD(:,2)))]);
    axis off;
end

% --- Panel E: Hydrological model efficiency metrics ---
%   NSE   : Nash-Sutcliffe Efficiency
%   KGE   : Kling-Gupta Efficiency
%   PBIAS : Percent Bias
if pCook == 1
    [NSE, KGE, PBIAS] = NSEKGEPBIAS(yCk, ACk.r, ACk.yhat);
else
    [NSE, KGE, PBIAS] = NSEKGEPBIAS(DD(:,3), A.r, A.yhat);
end

subplot(248);
text(0.4, 0.5, 'NSE   --'); text(0.8, 0.5, num2str(NSE,   '%.3f'));
text(0.4, 0.4, 'KGE   --'); text(0.8, 0.4, num2str(KGE,   '%.3f'));
text(0.4, 0.3, 'PBIAS --'); text(0.8, 0.3, num2str(PBIAS, '%.3f'));
axis off;

% --- Optional Override: Display results after excluding Cook outliers ---
if pCook == 1
    A = ACk;

    % Overlay outlier-excluded regression line on cross-plot
    subplot(246);
    hold on;
    plot(xCk, A.yhat, '-.r', 'LineWidth', 1.5);
    hold off;

    % Update statistics text panel for outlier-excluded dataset
    subplot(247);
    [RHO, PVAL] = corr(yCk, xCk);
    R2    = A.rsquare;
    ba    = A.beta;
    coVba = A.covb;
    shtxt = 0.0;

    text(shtxt, 1.10, 'Cook Excluded');
    text(shtxt, 1.00, ['{R^2=}' num2str(0.01 * round(100 * R2))]);
    if ~isnan(RHO)
        text(shtxt, 0.90, ['CorrIndex = ' num2str(RHO)]);
    end
    ch1 = [num2str(round(ba(2))) '(' num2str(baERR(2), 2) ')'];
    ch2 = [num2str(round(ba(1))) '(' num2str(baERR(1), 3) ')'];
    text(shtxt, 0.80, ['\Delta GWS = ' ch1 ' WL +' ch2]);
    text(shtxt, 0.70, ['WL_P = ' num2str(wLp, 3) ' (m)']);
    text(shtxt, 0.60, ['WL_I = ' num2str(wLi, 3) ' (m)']);

    gwsR = ba(2) * (wLp - wLi);
    eRR  = abs(wLp - wLi) * baERR(2);
    text(shtxt, 0.50, ['\Delta GWS_{total} = ' num2str(gwsR, 3) '(' num2str(eRR, 3) ') (cm)']);

    gws13 = ba(2) * (wLp - wLs);
    eRR   = abs(wLp - wLs) * baERR(2);
    text(shtxt, 0.40, ['\Delta GWS_{2016} = ' num2str(gws13, 3) '(' num2str(eRR, 2) ') (cm)']);

    mmY13 = 10 * gws13 / ((tf - t2016) / 365);
    eRR   = 10 * eRR   / ((tf - t2016) / 365);
    text(shtxt, 0.30, ['Lowering_{2016} = ' num2str(mmY13, 3) '(' num2str(eRR, 2) ')  (mm/year)']);

    text(shtxt, 0.10, num2str(Num));
    text(shtxt, 0.00, ['Cross plot points = ' num2str(length(xCk))]);
    axis off;
end


