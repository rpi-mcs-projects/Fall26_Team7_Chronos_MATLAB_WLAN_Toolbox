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
maxTOF = 3e-9;
noiseLevels = linspace(0, 0.5, 50); % Noise standard deviation levels to test (rad)

% --- Compute Mean Errors for Different Noise Levels ---
meanErrors = zeros(size(noiseLevels));

for k = 1:length(noiseLevels)
    for j = 1:1000
        noiseStd = noiseLevels(k);
        phases = generatePhaseMeasurements(freqs,tau);
        noisyPhases = ...
            phases + noiseStd*randn(size(phases));
        tauHat = estimateTOF( ...
            freqs,...
            noisyPhases,...
            maxTOF);

        meanErrors(k) = meanErrors(k) + abs(tauHat - tau);
    end
    meanErrors(k) = meanErrors(k)/1000;
end

% --- Plot Results ---
figure;
plot(noiseLevels, meanErrors*1e9);

xlabel('Noise Standard Deviation (rad)');
ylabel('Mean Absolute Error in TOF Estimate (ns)');
title('Noise Robustness of TOF Estimation');