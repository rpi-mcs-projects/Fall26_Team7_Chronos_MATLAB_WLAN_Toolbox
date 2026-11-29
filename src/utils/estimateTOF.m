function tauHat = estimateTOF(freqs, phases, maxTOF, points)
    % Estimate the time of flight (TOF) based on phase measurements at different frequencies.
    % Inputs:
    %   freqs - Array of signal frequencies (Hz)
    %   phases - Array of phase measurements (rad)
    %   maxTOF - Maximum time of flight (s)
    %   points - Number of points to evaluate in the TOF grid (default: 1000)
    % Output:
    %   tauHat - Estimated time of flight (s)
    %
    arguments
        freqs
        phases
        maxTOF
        points (1,1) double {mustBeInteger, mustBePositive} = 1000
    end

    % Compute the error curve for the TOF estimator
    [errors, tauGrid] = computeEstimatorErrorCurve(freqs, phases, maxTOF, points);

    % Find the index of the minimum error
    [~, minIdx] = min(errors);

    % Get the estimated TOF corresponding to the minimum error
    tauHat = tauGrid(minIdx);
end