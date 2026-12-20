function [NSE, KGE, Pbias] = NSEKGEPBIAS(Fr, mRes, Ffit)
% NSEKGEPBIAS  Compute hydrological model efficiency metrics (NSE, KGE, PBIAS).
%
%   [NSE, KGE, Pbias] = NSEKGEPBIAS(Fr, mRes, Ffit) evaluates model
%   goodness-of-fit by delegating to ModelEfficiency and PBIAS.
%
%   Inputs:
%     Fr    - Observed (reference) data vector, e.g., DD(:,3) [Delta GWS].
%     mRes  - Model residuals vector (e.g., A.r). Retained in the function
%             signature for backward compatibility; currently unused because
%             NSE is computed inside ModelEfficiency.
%     Ffit  - Modeled (fitted/predicted) data vector, e.g., A.yhat.
%
%   Outputs:
%     NSE   - Nash-Sutcliffe Efficiency
%     KGE   - Kling-Gupta Efficiency
%     Pbias - Percent Bias (PBIAS)
%
%   External Dependencies (must be on MATLAB path):
%     - ModelEfficiency.m : Computes NSE and KGE from observed vs. fitted data
%     - PBIAS.m           : Computes Percent Bias from fitted vs. observed data
%
%   Example:
%     [NSE, KGE, PBIAS] = NSEKGEPBIAS(DD(:,3), A.r, A.yhat);

    % Legacy manual NSE calculation (retained for reference):
    %   Fr   = DD(:,3);
    %   Xr   = DD(:,2);
    %   mRes = A.r;
    %   Ffit = A.yhat;
    %   mObs = Xr - mean(Xr);
    %   NSE  = 1 - sum(mRes .* mRes) / sum(mObs .* mObs);

    % Compute Nash-Sutcliffe Efficiency (NSE) and Kling-Gupta Efficiency (KGE)
    [NSE, KGE] = ModelEfficiency(Fr, Ffit);

    % Compute Percent Bias (PBIAS)
    Pbias = PBIAS(Ffit, Fr);
end