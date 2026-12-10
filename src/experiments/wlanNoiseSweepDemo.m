clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fieldIndices = wlanFieldIndices(cfg);

fs = wlanSampleRate(cfg);

numTrials = 100;

deltaF = 312.5e3;
subcarrierIndex = [-26:-1 1:26];
freqs = subcarrierIndex * deltaF;

noiseLevels = [
    0
    0.001
    0.01
    0.05
    0.10
    0.20
];

medianErrors = zeros(size(noiseLevels));
percentile85Errors = zeros(size(noiseLevels));

for n = 1:length(noiseLevels)

    noiseStd = noiseLevels(n);

    errors = zeros(numTrials,1);

    for trial = 1:numTrials

        delaySamples = randi([0 10]);

        rxWaveform = [
            zeros(delaySamples,1)
            waveform
        ];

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
            10000);

        tauTrue = delaySamples / fs;

        errors(trial) = ...
            abs(tauHat - tauTrue);

    end

    medianErrors(n) = ...
        median(errors)*1e9;

    percentile85Errors(n) = ...
        prctile(errors*1e9,85);

    fprintf( ...
        'Noise %.3f -> Median %.3f ns, 85%% %.3f ns\n', ...
        noiseStd, ...
        medianErrors(n), ...
        percentile85Errors(n));
end

figure;

plot(noiseLevels, ...
     medianErrors, ...
     '-o', ...
     'LineWidth',2);

hold on;

plot(noiseLevels, ...
     percentile85Errors, ...
     '-s', ...
     'LineWidth',2);

xlabel('Waveform Noise Standard Deviation');

ylabel('TOF Error (ns)');

title('Effect of Noise on WLAN TOF Estimation');

legend('Median Error', ...
       '85th Percentile Error');

grid on;