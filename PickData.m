function [V, wL, twt] = PickData(WL, TWT, ti, tf, gapWL, gapTWT)
% PICKDATA  Pair groundwater storage (GWS) and water-level (WL) time series.
%
%   [V, wL, twt] = PickData(WL, TWT, ti, tf, gapWL, gapTWT) slices the GWS
%   (TWT) series to the time window [ti, tf] and, for each GWS timestamp,
%   selects the nearest water-level (WL) observation within a specified
%   tolerance. Large time gaps in either series are flagged with NaN.
%
%   Inputs:
%     WL     - Water-level time series matrix [datenum, water_level (m)].
%     TWT    - GRACE/GWS time series matrix [datenum, Delta_GWS (cm)].
%     ti     - Start date of the analysis window (datenum).
%     tf     - End date of the analysis window (datenum).
%     gapWL  - Maximum allowed time difference (days) between a GWS
%              timestamp and its nearest WL observation to form a pair.
%     gapTWT - Maximum allowed time step (days) between consecutive GWS
%              observations before flagging the GWS value as NaN.
%
%   Outputs:
%     V      - Paired observations matrix: [datenum, WL (m), Delta_GWS (cm)].
%     wL     - Copy of WL with unmatched nearest observations set to NaN
%              (where the nearest gap exceeds gapWL).
%     twt    - Subset of TWT within [ti, tf] with values set to NaN where
%              the step to the next observation exceeds gapTWT.

    % Locate indices in TWT closest to [ti, tf], excluding the first and
    % last 3 edge points from the search
    [~, ji] = min(abs(TWT(4:end-4, 1) - ti));
    [~, jf] = min(abs(TWT(4:end-4, 1) - tf));

    % Extract the TWT subset for the target time window
    twt(:, 1) = TWT(ji:jf, 1);
    twt(:, 2) = TWT(ji:jf, 2);

    % Initialize output copy of water-level data
    wL = WL;

    % Compute time intervals between consecutive GWS timestamps
    dtk = diff(twt(:, 1));
    n   = length(dtk);
    kk  = 0;

    % For each timestamp in the GWS base, select the nearest WL observation
    for k = 1:n
        % if dtk(k) ~= 0
            tk = twt(k, 1);
            [aa, jW] = min(abs(WL(:, 1) - tk));

            % Keep pair if nearest WL is within gapWL; otherwise mask WL
            if aa < gapWL
                kk = kk + 1;
                V(kk, 1:3) = [tk, WL(jW, 2), twt(k, 2)];
            else
                wL(jW, 2) = NaN;
            end
        % end

        % Flag GWS value as NaN if the time gap to the next point exceeds gapTWT
        if dtk(k) > gapTWT
            twt(k, 2) = NaN;
        end
    end
end