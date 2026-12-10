clear;
clc;
close all;

% --- Parameters ---
% tau = 2e-9; % 2ns; Signal time of flight (s)
% tau = rand()*3e-9; % Random TOF between 0 and 3ns
maxTOF = 800e-9; % 3ns; Maximum time of flight (s)
noiseStd = 0.1; % Standard deviation of noise in phase measurements (rad)

% --- Simulate Phase Measurements with Noise ---
% Simulate phase measurements
cfg = wlanNonHTConfig;
waveform = wlanWaveformGenerator([1;0;1;0], cfg);
fieldIndices = wlanFieldIndices(cfg);
fs = wlanSampleRate(cfg);

% Add Delay to the waveform
delaySamples = 3;
tau = delaySamples / fs; % True TOF in seconds
rxWaveform = [
    zeros(delaySamples,1);
    waveform
];

deltaF = 312.5e3;
subcarrierIndex = [-26:-1 1:26];
freqs = subcarrierIndex * deltaF;

% Get the LLTF from the received waveform
lltf = rxWaveform( ...
    fieldIndices.LLTF(1): ...
    fieldIndices.LLTF(2));

% Demodulate the LLTF to get the channel estimate
demodLLTF = wlanLLTFDemodulate(lltf, cfg.ChannelBandwidth);
H = wlanLLTFChannelEstimate(demodLLTF, cfg.ChannelBandwidth);


truePhases = angle(H(:)).'; % True phase measurements without noise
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
