% Reset Workspace
clear;
clc;

% --- Parameters ---
tau = 20e-9; % 20ns; Signal time of flight (s)
f = 2.4e9; % 2.4GHz; Signal frequency (Hz)

% --- Setup TOF values ---
tau_values = linspace(0, 1e-9, 1000); % TOF values from 0 to 100ns

% --- Compute Phase from TOF ---
phase_values = phaseFromTOF(f, tau_values);

% --- Plot Phase VS TOF ---
plot(tau_values*1e9, phase_values);
xlabel('Time of Flight (ns)');
ylabel('Channel Phase (rad)');
title('Channel Phase vs Time of Flight');