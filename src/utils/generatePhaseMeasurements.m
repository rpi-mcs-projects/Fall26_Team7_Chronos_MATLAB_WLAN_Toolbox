function phases = generatePhaseMeasurements(freqs, tau)
    % Generate phase measurements for a given set of frequencies and a true time of flight (TOF).
    % Inputs:
    %   freqs - Array of signal frequencies (Hz)
    %   tau - True time of flight (s)
    % Outputs:
    %   phases - Array of phase measurements (rad)

    phases = phaseFromTOF(freqs, tau);
end