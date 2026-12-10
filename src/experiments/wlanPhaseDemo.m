clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fs = wlanSampleRate(cfg);

tau = 50e-9;

delaySamples = round(fs*tau);

rxWaveform = [
    zeros(delaySamples,1);
    waveform
];

% size(waveform)

% figure;
% plot(real(waveform));
% title('Real Part of WLAN Waveform');
% xlabel('Sample Number');
% ylabel('Amplitude');

fieldIndices = wlanFieldIndices(cfg);

lltf = rxWaveform( ...
    fieldIndices.LLTF(1): ...
    fieldIndices.LLTF(2));

% length(lltf)

% figure;

% subplot(2,1,1)
% plot(real(lltf))
% title('LLTF Real Part')

% subplot(2,1,2)
% plot(imag(lltf))
% title('LLTF Imaginary Part')

demodLLTF = wlanLLTFDemodulate(lltf, cfg.ChannelBandwidth);

H = wlanLLTFChannelEstimate(demodLLTF, cfg.ChannelBandwidth);

figure;
plot(angle(H));
title('Channel Phase Response');