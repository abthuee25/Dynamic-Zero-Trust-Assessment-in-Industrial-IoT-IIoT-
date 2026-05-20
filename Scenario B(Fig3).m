%% Scenario B: Asset-Aware Whitewashing Attack and Defense
% Description: Evaluates the robustness of the proposed hardware-fingerprint 
% binding mechanism against identity-reset (whitewashing) attacks.
clear; clc; close all;

%% 1. Global Parameter Initialization
T = 60;              % Total decision periods
theta1 = 0.1;        % Excellent deviation threshold
theta2 = 0.25;       % Reasonable deviation threshold
mu = 0.5;            % Direction consistency incentive factor
nu = 1.5;            % Direction inconsistency penalty factor
eta = 0.88;          % Momentum parameter for reputation smoothing
% Note: \eta is fine-tuned to 0.88 specifically in Scenario B to visually isolate 
% and magnify the historical penalty cliff during the extreme whitewashing window.
delta = 0.4;         % Reward-penalty coefficient

% Initialize reputation trajectories (Cold-start baseline: 0.5)
R_norm     = zeros(1, T); R_norm(1)     = 0.5; % Benign device
R_atk_ndef = zeros(1, T); R_atk_ndef(1) = 0.5; % Malicious device (Without Defense)
R_atk_def  = zeros(1, T); R_atk_def(1)  = 0.5; % Malicious device (Proposed Defense)

% Initialize historical fluctuation coefficient for the proposed defense
f_norm = 0; 
f_atk_def = 0; 
% Note: The conventional baseline (Without Defense) lacks the f_i mechanism.

%% 2. Core Simulation Loop
for t = 2:T
    E_trust_N = 1.0; % Ideal system consensus baseline
    m_norm = 1.0;    % Benign node maintains legitimate evidence submission
    
    % --- A. Adversarial Behavior Generation ---
    if t < 20
        m_atk = 1.0;  % Incubation phase: perfect disguise
    else
        m_atk = 0.26; % Attack phase: consistent severe FDI injection
    end
    
    % 1. Benign Node Update
    R_norm(t) = Reputation_Update(R_norm(t-1), m_norm, E_trust_N, f_norm, theta1, theta2, mu, nu, eta, delta);
    
    % 2. Malicious Node (Without Defense) Update
    % Conventional baseline: Lacks the fluctuation penalty f_i (f = 0).
    % Identity resets at t=39 to completely evade historical tracking.
    if t == 39
        R_atk_ndef(t) = 0.5; % Whitewashing successful
    else
        R_atk_ndef(t) = Reputation_Update(R_atk_ndef(t-1), m_atk, E_trust_N, 0, theta1, theta2, mu, nu, eta, delta);
    end
    
    % 3. Malicious Node (Proposed Defense) Update
    % Proposed mechanism: f_i is active and hardware fingerprint prevents reset.
    if t >= 20
        f_atk_def = max(f_atk_def, 1 - R_atk_def(t-1)); 
    end
    R_atk_def(t) = Reputation_Update(R_atk_def(t-1), m_atk, E_trust_N, f_atk_def, theta1, theta2, mu, nu, eta, delta);
end

%% 3. Results Visualization
figure('Color', 'w', 'Name', 'Scenario B: Asset-Aware Defense', 'Position', [150, 150, 800, 600]);
hold on; grid on;

h1 = plot(1:T, R_norm, 'g-', 'LineWidth', 2.5);
h2 = plot(1:T, R_atk_ndef, 'r--', 'LineWidth', 2.5);
h3 = plot(1:T, R_atk_def, 'b-', 'LineWidth', 2.5);

xline(20, 'k:', 'LineWidth', 1.5);
text(21, 0.97, 'Attack Initiated (t=20)', 'FontSize', 10);

xline(40, 'm:', 'LineWidth', 1.5);
text(41, 0.97, 'Whitewashing Attempt (t=40)', 'FontSize', 10, 'Color', 'm');

yline(0.5, 'k-.', 'Default Trust (0.5)', 'LineWidth', 1, 'LabelHorizontalAlignment', 'right');

legend([h1, h2, h3], ...
    {'Normal Device', 'Malicious (Without Defense)', 'Malicious (Proposed Defense)'}, ...
    'Location', 'SouthWest', 'FontSize', 11);
xlabel('Decision Periods (t)', 'FontSize', 12);
ylabel('Global Trust Value (R)', 'FontSize', 12);
title('Scenario B: Asset-aware Whitewashing Attack and Defense', 'FontSize', 13);
xlim([1 T]);
ylim([0 1.05]);
set(gca, 'GridAlpha', 0.4);

%% 4. Core Reputation Assessment Engine
function [R_next] = Reputation_Update(R_prev, m_ij, E_trust_N, f_i, theta1, theta2, mu, nu, eta, delta)
    % Calculate absolute deviation
    D_ij = m_ij - E_trust_N; 
    
    % Determine direction consistency coefficient
    if sign(m_ij - 0.5) == sign(E_trust_N - 0.5)
        lambda = mu; 
    else
        lambda = nu; 
    end
    
    % Calculate effective deviation
    D_eff = lambda * abs(D_ij); 
    
    % Segmented reward-penalty evaluation
    if D_eff <= theta1
        delta_R = delta * (1 - D_eff);
    elseif D_eff <= theta2
        delta_R = 0; 
    else
        delta_R = -delta * (D_eff - theta2) / (1 - theta2);
    end
    
    % Momentum-based reputation iteration with fluctuation penalty
    R_next = eta * R_prev + (1 - eta) * (R_prev + delta_R) * (1 - f_i);
    R_next = max(0, min(1, R_next));
end