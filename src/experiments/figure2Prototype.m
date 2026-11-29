% candidateTOFDemo.m

clear;
clc;
close all;

% --- Parameters ---
tau = 1.5e-9; % 2ns; Signal time of flight (s)
% tau = rand()*3e-9; % Random TOF between 0 and 3ns
freqs = [2.412e9, 2.462e9, 5.18e9, 5.3e9, 5.825e9]; % 2.412GHz and 2.462GHz; 5.18GHz, 5.3GHz, and 5.825GHz; Signal frequencies (Hz)
maxTOF = 3e-9; % 3ns; Maximum time of flight (s)

% Styles
bandColors = [
    1.00 0.85 0.85;  % light red
    1.00 0.90 0.80;  % light orange
    0.88 0.95 0.88;  % light green
    0.88 0.90 1.00;  % light blue
    0.95 0.80 0.98;  % light purple
];

lineColors = [
    1.00 0.00 0.00;  % red
    1.00 0.40 0.00;  % orange
    0.00 0.60 0.00;  % green
    0.00 0.30 1.00;  % blue
    0.50 0.00 0.50;  % purple
];

% --- Draw colored background ---
figure;
hold on;
box off;

for row = 1:length(freqs)
    rectangle( ...
        'Position', [0 row-0.5 maxTOF*1e9 1], ...
        'FaceColor', bandColors(row, :), ...
        'EdgeColor', 'none');
end

% --- Compute Phases for each frequency ---
phases = generatePhaseMeasurements(freqs, tau);

% --- Compute and Plot Candidate TOFs ---
for row = 1:length(freqs)

    % Compute candidate TOFs for the current frequency and phase
    candidates = candidateTOF( ...
        freqs(row), ...
        phases(row), ...
        maxTOF);

    for k = 1:length(candidates)
        line( ...
            [candidates(k)*1e9 candidates(k)*1e9], ...
            [row-0.5 row+0.5], ...
            'Color', lineColors(row, :), ...
            'LineWidth',2);

    end
end

% --- Draw true TOF line ---
xline(tau*1e9,'--k', 'LineWidth', 2);

% --- Finalize Plot ---
xlabel('\tau (ns)');
ylabel('WiFi Frequency');
title('Candidate TOFs');

xlim([0 maxTOF*1e9]);
ylim([0.5 length(freqs)+0.5]);

yticks(1:length(freqs));

yticklabels({
    '2.412 GHz'
    '2.462 GHz'
    '5.180 GHz'
    '5.300 GHz'
    '5.825 GHz'
});

% Draw arrows for axes
annotation('arrow', ...
    [0.12 0.95], ...  % left -> right
    [0.11 0.11]);     % constant height

annotation('arrow', ...
    [0.13 0.13], ...  % constant x
    [0.11 0.95]);     % bottom -> top