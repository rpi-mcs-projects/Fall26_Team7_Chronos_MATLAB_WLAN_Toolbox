function phase = phaseFromTOF(freq, tau)
% phaseFromTOF calculates the channel phase from the time of flight (TOF) and signal frequency.
% Inputs:
%   freq - Signal frequency (Hz)
%   tau - Time of flight (s)
% Output:
%   phase - Channel phase (rad)

    phase = mod(-2*pi*freq*tau, 2*pi); % Eqn 2; Channel phase from time of flight
end