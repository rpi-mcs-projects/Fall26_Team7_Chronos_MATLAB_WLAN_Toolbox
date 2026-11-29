function [errors, tauGrid] = computeEstimatorErrorCurve(freqs, phases, maxTOF, points)
    % Compute the error curve for the TOF estimator over a range of candidate TOFs.
    % Inputs:
    %   freqs - Array of signal frequencies (Hz)
    %   phases - Array of phase measurements (rad)
    %   maxTOF - Maximum time of flight (s)
    %   points - Number of points to evaluate in the TOF grid (default: 1000)
    % Outputs:
    %   errors - Array of error values corresponding to each candidate TOF
    %   tauGrid - Array of candidate TOFs evaluated

    arguments
        freqs
        phases
        maxTOF
        points (1,1) double {mustBeInteger, mustBePositive} = 1000
    end

    tauGrid = linspace(0, maxTOF, points); % Create a grid of candidate TOFs
    errors = zeros(size(tauGrid)); % Preallocate error values

    % We are trying a list of tau's, calculating the expected phase for each tau, and comparing it to the measured phase. The tau that minimizes the error is our best estimate.
    for idx = 1:length(tauGrid)
        tauCandidate = tauGrid(idx);
        expectedPhases = phaseFromTOF(freqs, tauCandidate);
        phaseError = angle(exp(1j*(expectedPhases - phases))); % Compute the phase difference and wrap it to [-pi, pi]
        errors(idx) = sum(phaseError.^2); % Sum of squared errors
    end
end