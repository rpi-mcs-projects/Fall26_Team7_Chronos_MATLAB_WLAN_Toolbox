clear;
clc;
close all;

% --- Parameters ---
tau = 2e-9; % 2ns; Signal time of flight (s)
% tau = rand()*3e-9; % Random TOF between 0 and 3ns
freqs = [2.412e9, 2.462e9, 5.18e9, 5.3e9, 5.825e9]; % 2.412GHz and 2.462GHz; 5.18GHz, 5.3GHz, and 5.825GHz; Signal frequencies (Hz)
maxTOF = 3e-9; % 3ns; Maximum time of flight (s)
noiseStd = 1; % Standard deviation of noise in phase measurements (rad)

% --- Simulate Phase Measurements with Noise ---
truePhases = generatePhaseMeasurements(freqs, tau);
noisyPhases = truePhases + noiseStd * randn(size(truePhases));

% --- Get Error Estimates ---
[errors, tauGrid] = computeEstimatorErrorCurve(freqs, noisyPhases, maxTOF);

% --- Get Estimated TOF ---
tauHat = estimateTOF(freqs, noisyPhases, maxTOF);

% --- Plot Results ---
figure;
plot(tauGrid*1e9, errors, 'b-', 'LineWidth', 2); % Calculated error curve
hold on;

% Computed TOF estimate
xline(tauHat*1e9, 'r--', 'LineWidth', 2);

% Real TOF
xline(tau*1e9, 'g--', 'LineWidth', 2);


% Labels and Title
xlabel('TOF (ns)');
ylabel('Phase Error');
title('TOF Estimation Error');
grid on;

legend('Error Curve', ...
       'Estimated TOF', ...
       'True TOF', ...
       'Location', 'best');

hold off;
