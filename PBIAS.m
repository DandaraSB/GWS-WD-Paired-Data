function pb = pbias(sim, obs)
    % PBIAS Calculates the Percent Bias between simulated and observed data
    % sim: vector of simulated values
    % obs: vector of observed values
    
    % Ensure inputs are column vectors and remove NaN values if any
    valid_idx = ~isnan(sim) & ~isnan(obs);
    sim = sim(valid_idx);
    obs = obs(valid_idx);
    
    % Calculate PBIAS
    pb = 100 * (sum(sim - obs) / sum(obs));
end
