%% Scenario C: Collaborative Anti-Slander Attack Defense
% Description: Evaluates the filtering efficacy of the reputation-weighted
% assessment mechanism and direction consistency penalty against collaborative 
% malicious evaluations (30% slanderers).
clear; clc; close all;

%% 1. Global Parameter Initialization
T = 60;              % Total decision periods
theta1 = 0.1;        % Excellent deviation threshold
theta2 = 0.25;       % Reasonable deviation threshold
mu = 0.5;            % Direction consistency incentive factor
nu = 1.5;            % Direction inconsistency penalty factor (Eq. 5)
eta = 0.7;           % Momentum parameter (Aligned with manuscript setting)
delta = 0.4;         % Reward-penalty coefficient

% Evaluation community configuration
N_total = 10;
N_malicious = 3;     % 30% Slanderers (collaborative attackers)
N_normal = 7;        % 70% Benign evaluators

% Initialization of trust trajectories and event assessments
R_nodes = ones(N_total, T) * 0.5;   % Cold-start reputation for all nodes
E_trad = zeros(1, T);               % Traditional unweighted fusion baseline
E_prop = zeros(1, T);               % Proposed reputation-weighted fusion

%% 2. Core Simulation Loop
for t = 2:T
    % --- A. Evaluation Evidence Generation ---
    % Ground Truth: A legitimate industrial event occurs (True State ≈ 0.95)
    % Benign nodes provide objective, highly positive evaluations
    m_norm = 0.95 + 0.03 * randn(N_normal, 1);
    
    % Slanderers launch collaborative attacks, providing extremely low evaluations
    m_mal = 0.10 + 0.05 * randn(N_malicious, 1);
    
    m_all = [m_norm; m_mal];
    m_all = max(0.01, min(0.99, m_all)); % Truncate to valid probability space
    
    % --- B. Event Trust Fusion Comparison ---
    % 1. Traditional Model (Vulnerable): Simple average fusion
    E_trad(t) = mean(m_all); 
    
    % 2. Proposed Model (Robust): Reputation-weighted fusion
    % The weight of evidence is dynamically driven by the evaluator's reputation
    weights = R_nodes(:, t-1) / (sum(R_nodes(:, t-1)) + eps);
    E_prop(t) = sum(m_all .* weights);
    
    % --- C. Evaluators' Reputation Dynamic Evolution ---
    for i = 1:N_total
        m_ij = m_all(i);
        
        % 1. Calculate absolute deviation based on the proposed consensus (Eq. 4)
        D_ij = m_ij - E_prop(t);
        
        % 2. Direction Consistency Judgment (Eq. 5)
        if sign(m_ij - 0.5) == sign(E_prop(t) - 0.5)
            lambda = mu; 
        else
            lambda = nu; % Trigger severe penalty for malicious slanderers
        end
        
        % 3. Effective Deviation and Segmented Reward-Penalty (Eq. 6-7)
        D_eff = lambda * abs(D_ij);
        if D_eff <= theta1
            delta_R = delta * (1 - D_eff);
        elseif D_eff <= theta2
            delta_R = 0;
        else
            delta_R = -delta * (D_eff - theta2) / (1 - theta2);
        end
        
        % 4. Momentum-based Reputation Iteration (Eq. 8)
        % Note: Intrinsic fluctuation f_i is omitted in purely indirect evaluation tasks
        R_nodes(i, t) = eta * R_nodes(i, t-1) + (1 - eta) * (R_nodes(i, t-1) + delta_R);
        R_nodes(i, t) = max(0, min(1, R_nodes(i, t)));
    end
end

% Backfill initial plotting points for visual continuity
E_trad(1) = E_trad(2); E_prop(1) = E_prop(2);

%% 3. Results Visualization
figure('Color', 'w', 'Position', [150, 150, 1000, 450], 'Name', 'Scenario C: Anti-Slander Defense');

% Panel A: Event Trust Assessment (Demonstrating dynamic recovery)
subplot(1, 2, 1); hold on; grid on;
h1 = plot(1:T, E_trad, 'r--', 'LineWidth', 2.5);
h2 = plot(1:T, E_prop, 'b-', 'LineWidth', 2.5);
yline(0.5, 'k-.', 'Threshold', 'LineWidth', 1, 'LabelHorizontalAlignment', 'right');
legend([h1, h2], {'Traditional Fusion (Vulnerable)', 'Proposed Fusion (Robust)'}, ...
    'Location', 'SouthEast', 'FontSize', 10);
xlabel('Decision Periods (t)', 'FontSize', 12, 'FontWeight', 'bold'); 
ylabel('Event Direct Support Degree E(N)', 'FontSize', 12, 'FontWeight', 'bold');
title('Event Trust Assessment', 'FontSize', 13); 
xlim([1 T]);
ylim([0.4 1.05]);
set(gca, 'FontSize', 11, 'GridAlpha', 0.3);

% Panel B: Evaluators Reputation Evolution (Demonstrating malicious isolation)
subplot(1, 2, 2); hold on; grid on;
avg_R_norm = mean(R_nodes(1:N_normal, :));
avg_R_mal = mean(R_nodes(N_normal+1:end, :));
h3 = plot(1:T, avg_R_norm, 'g-', 'LineWidth', 2.5);
h4 = plot(1:T, avg_R_mal, 'm-', 'LineWidth', 2.5);
yline(0.5, 'k:', 'Initial Trust', 'LineWidth', 1, 'LabelHorizontalAlignment', 'right');
legend([h3, h4], {'Avg Normal Evaluators', 'Avg Malicious Slanderers'}, ...
    'Location', 'East', 'FontSize', 10);
xlabel('Decision Periods (t)', 'FontSize', 12, 'FontWeight', 'bold'); 
ylabel('Evaluator Trust Value (R)', 'FontSize', 12, 'FontWeight', 'bold');
title('Evaluators Reputation Evolution', 'FontSize', 13); 
xlim([1 T]);
ylim([0 1.05]);
set(gca, 'FontSize', 11, 'GridAlpha', 0.3);