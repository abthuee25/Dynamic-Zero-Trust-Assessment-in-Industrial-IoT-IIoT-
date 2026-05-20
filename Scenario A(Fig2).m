%% Scenario A: Baseline Performance and Convergence (Normal Environment)
% Description: Evaluates the dynamic trust evolution, mathematical convergence, 
% and anti-noise characteristics of the proposed Bayesian trust framework 
% under a nominal industrial operating environment.
clear; clc; close all;

%% 1. Global Parameter Initialization (Strictly aligned with Section V.A)
T = 60;                 % Total number of decision periods
N_nodes = 100;          % Number of concurrent industrial devices
theta1 = 0.1;           % Excellent deviation threshold
theta2 = 0.25;          % Reasonable deviation threshold
alpha = 0.3;            % Uncertainty influence coefficient
mu = 0.5;               % Direction consistency incentive factor
nu = 1.5;               % Direction inconsistency penalty factor
eta = 0.7;              % Momentum parameter for reputation smoothing
delta = 0.4;            % Reward-penalty coefficient
beta = 0.6;             % Prior mapping weight (STB-Graph vs. Reputation)
tau = 0.5;              % Sigmoid activation threshold
HighTrustThresh = 0.95; % High trust admission threshold

% Initialize tracking matrices for multi-node evaluation
R = zeros(N_nodes, T);      % Global reputation matrix (R)
P_post = zeros(N_nodes, T); % Bayesian posterior trust matrix (P)

% Enforce cold-start baseline initialization
R(:, 1) = 0.5;              
P_post(:, 1) = 0.5;         

%% 2. Core Trust Assessment and Evolution Loop
for t = 2:T
    for i = 1:N_nodes
        % --- A. Input Evidence Generation (Data-Driven Modeling) ---
        % Mimics benign individual evidence with empirical industrial noise
        m_ij_N = 0.94 + 0.03 * randn(); 
        m_ij_N = max(0.85, min(0.98, m_ij_N)); 
        
        % --- B. DST Local Collective Fusion (Ground Truth Consensus) ---
        % Simulates highly stable collective fusion consensus from local gateway
        E_trust_N = 0.96 + 0.02 * randn(); 
        E_trust_N = max(0.90, min(0.99, E_trust_N)); 
        
        % Compute localized likelihood probability incorporating alpha - Eq. (3)
        P_likelihood = E_trust_N * (1 - alpha * (1 - m_ij_N)); 
        
        % --- C. Dynamic Reputation Engine Update - Eqs. (4)-(8) ---
        % Calculate absolute deviation - Eq. (4)
        D_ij = m_ij_N - E_trust_N; 
        
        % Evaluate direction consistency - Eq. (5)
        if sign(m_ij_N - 0.5) == sign(E_trust_N - 0.5)
            lambda = mu; 
        else
            lambda = nu; 
        end
        
        % Derive effective deviation - Eq. (6)
        D_eff = lambda * abs(D_ij); 
        
        % Segmented reward-penalty evaluation - Eq. (7)
        if D_eff <= theta1
            delta_R = delta * (1 - D_eff);
        elseif D_eff <= theta2
            delta_R = 0; 
        else
            delta_R = -delta * (D_eff - theta2) / (1 - theta2);
        end
        
        % Momentum-based reputation smoothing iteration - Eq. (8)
        R(i, t) = eta * R(i, t-1) + (1 - eta) * (R(i, t-1) + delta_R);
        R(i, t) = max(0, min(1, R(i, t))); % Enforce boundaries within [0, 1]
        
        % --- D. Bayesian Spatiotemporal Inference - Eqs. (9)-(10) ---
        % Simulate graph embedding features extracted from STB-Graph
        z_pool = 0.95 + 0.02 * randn(); 
        
        % Map to Bayesian prior trust distribution - Eq. (9)
        P_prior = 1 / (1 + exp(-(beta * z_pool + (1-beta) * R(i, t) - tau)));
        
        % Execute posterior trust computation - Eq. (10)
        P_post(i, t) = (P_likelihood * P_prior) / ...
                       (P_likelihood * P_prior + (1-P_likelihood)*(1-P_prior));
    end
end

%% 3. Publication-Quality Visualization
figure('Color', 'w', 'Name', 'Scenario A: Convergence Analysis', 'Position', [100, 100, 800, 600]);
hold on; grid on;

% 1. Plot individual node trajectories to display stochastic environmental noise
h1 = plot(1:T, P_post(1:10, :)', 'Color', [0.70 0.80 1.00], 'LineWidth', 0.5); 

% 2. Plot mathematical expectation showing rapid Bayesian convergence 
avg_P = mean(P_post, 1);
h2 = plot(1:T, avg_P, 'b-', 'LineWidth', 2.5);

% 3. Plot cold start zero-trust reference baseline
h3 = yline(0.5, 'r--', 'LineWidth', 1.5);

% 4. Plot rigorous admission high trust threshold
h4 = yline(HighTrustThresh, 'g--', 'LineWidth', 1.5);

% Formatting legend and axis metrics in alignment with IEEE guidelines
legend([h1(1), h2, h3, h4], ...
    {'Individual Device Trace (Light Blue)', ...
     'Average Trust Trace (Solid Blue)', ...
     'Cold Start Baseline (Red Dashed)', ...
     'High Trust Threshold (Green Dashed)'}, ...
    'Location', 'SouthEast', 'FontSize', 11, 'Box', 'on');

xlabel('Decision Periods (t)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Global Trust Value (R)', 'FontSize', 12, 'FontWeight', 'bold');
title('Scenario A: Trust Evolution and Convergence (Normal Environment)', 'FontSize', 14);

axis([1 T 0.4 1.05]);
set(gca, 'FontSize', 11, 'GridAlpha', 0.3);