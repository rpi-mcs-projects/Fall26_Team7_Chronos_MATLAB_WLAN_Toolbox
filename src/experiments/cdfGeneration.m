clear;
clc;
close all;

% --- Parameters ---
tau = 2e-9;
freqs = [
    2.412e9
    2.462e9
    5.18e9
    5.3e9
    5.825e9
];
maxDistance = 15; % Maximum distance (m)
numTrials = 100;
stdDeviation = 0.5; % Standard deviation of noise (rad)

maxTOF = maxDistance / 3e8; % Maximum time of flight (s) based on the speed of light

% --- Compute TOF Errors for Different Noise Levels ---
tofErrors = zeros(numTrials, 1);
for i = 1:numTrials
    tauTrue = rand()*maxTOF; % Randomly select a true TOF within the range [0, maxTOF]

    phases = generatePhaseMeasurements(freqs, tauTrue); % Generate phase measurements for the true TOF

    noisyPhases = phases + stdDeviation*randn(size(phases)); % Add Gaussian noise

    tauHat = estimateTOF(freqs, noisyPhases, maxTOF, 100000); % Estimate TOF using the noisy phase measurements

    tofErrors(i) = abs(tauHat - tauTrue); % Store the absolute error for this trial
end

% Calculate CDF of TOF Errors
sortedErrors = sort(tofErrors);
cdfValues = (1:numTrials)/numTrials; % CDF values corresponding to sorted errors

% Get the median and 95th percentile of the TOF errors
medianError = median(tofErrors*1e9);
percentile95 = prctile(tofErrors*1e9, 95);

% --- Plot Results ---
figure;
plot(sortedErrors*1e9, cdfValues, 'DisplayName', 'CDF of TOF Errors');

xlabel('TOF Error (ns)');
ylabel('Cumulative Distribution');
title('Robustness of TOF Estimation to Noise');

line([medianError, medianError], [0, 0.5], 'Color', 'r', 'LineStyle', '--', 'DisplayName', sprintf('Median Error: %.2f ns', medianError));
line([0, medianError], [0.5, 0.5], 'Color', 'r', 'LineStyle', '--', 'HandleVisibility', 'off');

line([percentile95, percentile95], [0, 0.95], 'Color', 'g', 'LineStyle', '--', 'DisplayName', sprintf('95th Percentile Error: %.2f ns', percentile95));
line([0, percentile95], [0.95, 0.95], 'Color', 'g', 'LineStyle', '--', 'HandleVisibility', 'off');

legend('show', 'Location', 'southeast');
grid on;




