function [nse, kge] = ModelEfficiency(obs, sim)
% CALCULATE_MODEL_EFFICIENCY Computes NSE and KGE metrics
%
% Inputs:
%   obs - Column vector of observed values
%   sim - Column vector of simulated values
%
% Outputs:
%   nse - Nash-Sutcliffe Efficiency
%   kge - Kling-Gupta Efficiency

    % Remove NaN values if any are present
    validIdx = ~isnan(obs) & ~isnan(sim);
    obs = obs(validIdx);
    sim = sim(validIdx);

    %% 1. Nash-Sutcliffe Efficiency (NSE)
    numerator = sum((obs - sim).^2);
    denominator = sum((obs - mean(obs)).^2);
    nse = 1 - (numerator / denominator);

    %% 2. Kling-Gupta Efficiency (KGE)
    % r: Pearson correlation coefficient
    r = corr(sim, obs); 
    
    % alpha: Ratio of simulated standard deviation to observed standard deviation
    alpha = std(sim) / std(obs);
    
    % beta: Ratio of mean simulation to mean observation
    beta = mean(sim) / mean(obs);
    
    % Compute KGE using the Euclidean distance framework
    kge = 1 - sqrt((r - 1).^2 + (alpha - 1).^2 + (beta - 1).^2);

end
