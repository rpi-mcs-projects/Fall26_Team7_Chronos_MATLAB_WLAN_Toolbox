clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fieldIndices = wlanFieldIndices(cfg);

fs = wlanSampleRate(cfg);

% 20 MHz WiFi subcarrier spacing
deltaF = 312.5e3;

% Active OFDM subcarriers
subcarrierIndex = [-26:-1 1:26];

freqs = subcarrierIndex * deltaF;

delayValues = [0 1 2 4];

for delaySamples = delayValues

    % Apply delay
    rxWaveform = [
        zeros(delaySamples,1)
        waveform
    ];

    % Extract LLTF
    lltf = rxWaveform( ...
        fieldIndices.LLTF(1): ...
        fieldIndices.LLTF(2));

    % Demodulate + estimate channel
    demodLLTF = wlanLLTFDemodulate( ...
        lltf, ...
        cfg.ChannelBandwidth);

    H = wlanLLTFChannelEstimate( ...
        demodLLTF, ...
        cfg.ChannelBandwidth);

    % Get phase response
    phase = unwrap(angle(H));

    % Make vectors match shape
    phase = phase(:).';

    % Fit phase vs frequency
    p = polyfit(freqs, phase, 1);

    slope = p(1);

    % From:
    % phase = -2*pi*f*tau
    tauHat = -slope/(2*pi);

    tauTrue = delaySamples / fs;

    fprintf('\n');
    fprintf('Delay: %d samples\n', delaySamples);
    fprintf('True TOF:      %.3f ns\n', tauTrue*1e9);
    fprintf('Estimated TOF: %.3f ns\n', tauHat*1e9);

end
