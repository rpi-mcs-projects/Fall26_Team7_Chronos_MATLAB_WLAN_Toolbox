% Reset Workspace
clear;
clc;

addpath(genpath(fileparts(mfilename('fullpath'))));

% --- Parameters ---
tau = 2e-9; % 2ns; Signal time of flight (s)
freqs = [2.412e9, 2.462e9, 5.18e9, 5.3e9, 5.825e9]; % 2.412GHz and 2.462GHz; 5.18GHz, 5.3GHz, and 5.825GHz; Signal frequencies (Hz)
maxTOF = 3e-9; % 3ns; Maximum time of flight (s)

% --- Recreate Figure 2 ---


% ---
estimateTOF(freqs, generatePhaseMeasurements(freqs, tau), maxTOF)