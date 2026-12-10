clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fieldIndices = wlanFieldIndices(cfg);

fs = wlanSampleRate(cfg);

delayValues = [0 1 2 4];

figure;
hold on;

for delaySamples = delayValues

    % Apply delay
    rxWaveform = [
        zeros(delaySamples,1);
        waveform
    ];

    % Extract LLTF
    lltf = rxWaveform( ...
        fieldIndices.LLTF(1): ...
        fieldIndices.LLTF(2));

    % Estimate channel
    demodLLTF = wlanLLTFDemodulate( ...
        lltf, ...
        cfg.ChannelBandwidth);

    H = wlanLLTFChannelEstimate( ...
        demodLLTF, ...
        cfg.ChannelBandwidth);

    % Plot phase
    plot(unwrap(angle(H)), ...
        'DisplayName', ...
        sprintf('%d sample delay', delaySamples));

    p = polyfit(1:length(H), unwrap(angle(H)), 1);

    fprintf("Delay %d samples -> slope = %f\n", ...
            delaySamples, p(1));

end

xlabel('Subcarrier Index');
ylabel('Phase (rad)');
title('Channel Phase vs Delay');
legend;
grid on;