function tau_candidates = candidateTOF(freq, phase, maxTOF)
    % Calculate candidate time of flight (TOF) values based on the given frequency, phase, and maximum TOF.
    % Inputs:
    %   freq - Signal frequency (Hz)
    %   phase - Channel phase (rad)
    %   maxTOF - Maximum time of flight (s)
    % Output:
    %   tau_candidates - Candidate time of flight values (s)

    k = 0:floor(maxTOF*freq); % Integer multiples of the wavelength

    tau_candidates = (1 - phase/(2*pi) + k) ./ freq; % Calculate candidate TOFs; Negative sign is used to account for the fact that phase is measured in the opposite direction of time.

    % Filter candidates to be within the range [0, maxTOF]
    tau_candidates = tau_candidates(tau_candidates >= 0 & tau_candidates <= maxTOF);

end