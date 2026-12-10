clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fieldIndices = wlanFieldIndices(cfg);

fs = wlanSampleRate(cfg);

numTrials = 100;

errors = zeros(numTrials,1);

deltaF = 312.5e3;
subcarrierIndex = [-26:-1 1:26];
freqs = subcarrierIndex * deltaF;

for trial = 1:numTrials

    delaySamples = randi([0 10]);

    rxWaveform = [
        zeros(delaySamples,1)
        waveform
    ];

    noiseStd = 0.3;

    rxWaveform = ...
        rxWaveform + ...
        noiseStd * ( ...
            randn(size(rxWaveform)) + ...
            1j*randn(size(rxWaveform)));

    lltf = rxWaveform( ...
        fieldIndices.LLTF(1): ...
        fieldIndices.LLTF(2));

    demodLLTF = wlanLLTFDemodulate( ...
        lltf, ...
        cfg.ChannelBandwidth);

    H = wlanLLTFChannelEstimate( ...
        demodLLTF, ...
        cfg.ChannelBandwidth);

    phases = angle(H);

    tauHat = estimateTOF( ...
        freqs, ...
        phases(:).', ...
        1000e-9, ...
        100000);

    tauTrue = delaySamples / fs;

    errors(trial) = ...
        abs(tauHat - tauTrue);

end

fprintf("Median Error: %.6f ns\n", ...
    median(errors)*1e9);

% Calculate CDF

sortedErrors = sort(errors);

cdfValues = (1:numTrials)/numTrials;

% Statistics

medianError = median(errors)*1e9;
percentile85 = prctile(errors*1e9,85);

% Plot

figure;

plot(sortedErrors*1e9, ...
     cdfValues, ...
     'LineWidth',2);

hold on;

% Median

line([medianError medianError], ...
     [0 0.5], ...
     'Color','r', ...
     'LineStyle','--');

line([0 medianError], ...
     [0.5 0.5], ...
     'Color','r', ...
     'LineStyle','--', ...
     'HandleVisibility','off');

% 85th Percentile

line([percentile85 percentile85], ...
     [0 0.85], ...
     'Color','g', ...
     'LineStyle','--');

line([0 percentile85], ...
     [0.85 0.85], ...
     'Color','g', ...
     'LineStyle','--', ...
     'HandleVisibility','off');

legend( ...
    'CDF', ...
    sprintf('Median = %.3f ns', medianError), ...
    sprintf('85%% = %.3f ns', percentile85), ...
    'Location','southeast');

xlabel('TOF Error (ns)');
ylabel('CDF');

title(sprintf( ...
    'WLAN TOF Error CDF (Noise Std = %.3f)', ...
    noiseStd));

grid on;