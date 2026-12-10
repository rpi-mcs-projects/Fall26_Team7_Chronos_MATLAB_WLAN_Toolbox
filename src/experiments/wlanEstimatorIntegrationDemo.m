clear;
clc;
close all;

cfg = wlanNonHTConfig;

waveform = wlanWaveformGenerator([1;0;1;0], cfg);

fieldIndices = wlanFieldIndices(cfg);

fs = wlanSampleRate(cfg);

% One sample = 50 ns at 20 MHz
delaySamples = 2;

%% Apply delay

rxWaveform = [
    zeros(delaySamples,1);
    waveform
];

%% Extract LLTF

lltf = rxWaveform( ...
    fieldIndices.LLTF(1): ...
    fieldIndices.LLTF(2));

%% Channel estimate

demodLLTF = wlanLLTFDemodulate( ...
    lltf, ...
    cfg.ChannelBandwidth);

H = wlanLLTFChannelEstimate( ...
    demodLLTF, ...
    cfg.ChannelBandwidth);

%% Build frequency vector

deltaF = 312.5e3;

subcarrierIndex = [-26:-1 1:26];

freqs = subcarrierIndex * deltaF;

%% Extract phases

phases = angle(H);

%% Run your existing estimator

maxTOF = 500e-9;

tauHat = estimateTOF( ...
    freqs, ...
    phases(:).', ...
    maxTOF, ...
    100000);

%% Ground truth

tauTrue = delaySamples / fs;

fprintf('\n');
fprintf('True TOF:      %.3f ns\n', ...
        tauTrue*1e9);

fprintf('Estimated TOF: %.3f ns\n', ...
        tauHat*1e9);

fprintf('Error: %.3f ns\n', ...
        abs(tauHat-tauTrue)*1e9);