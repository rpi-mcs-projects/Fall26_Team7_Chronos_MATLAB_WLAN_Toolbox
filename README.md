# Wi-Fi Time-of-Flight Phase Estimator

MATLAB project for estimating time of flight (TOF) and distance from wrapped Wi-Fi channel phases measured at several frequencies. The implementation converts a TOF into phase, searches a candidate grid, and identifies the TOF that minimizes wrapped phase error across all frequencies.

## Project overview

The core workflow is:

1. Convert a true TOF to wrapped channel phases with `phaseFromTOF.m`.
2. Enumerate ambiguous candidate TOFs for one frequency with `candidateTOF.m`.
3. Test TOF values on a uniform grid and compare expected and measured phases using `computeEstimatorErrorCurve.m`.
4. Return the candidate with minimum wrapped phase error using `estimateTOF.m`.
5. Run scripts in `src/experiments/` to inspect phase wrapping, candidate TOFs, estimator error, and noise robustness.

## Repository layout

```text
FinalProject/
├── README.md
├── src/
│   ├── main.m                       # Basic end-to-end estimate
│   ├── experiments/
│   │   ├── figure2Prototype.m       # Candidate TOF visualization
│   │   ├── phaseWrappingDemo.m      # Wrapped phase versus TOF
│   │   ├── estimatorErrorDemo.m     # Estimator objective and estimate
│   │   ├── noiseRobustnessDemo.m    # Mean error across noise levels
│   │   └── cdfGeneration.m          # CDF over random TOFs/noise trials
│   ├── plots/
│   │   └── recreateFigure2.m        # Figure 2 placeholder
│   └── utils/
│       ├── phaseFromTOF.m
│       ├── generatePhaseMeasurements.m
│       ├── candidateTOF.m
│       ├── computeEstimatorErrorCurve.m
│       └── estimateTOF.m
└── results/
    └── *.png                        # Example output figures
```

## Requirements

### Software

- MATLAB R2025b (tested with 25.2.0.3055257, Update 2)
- MATLAB base installation
- WLAN Toolbox
- A desktop environment capable of displaying MATLAB figures
- A recent MATLAB release is recommended because the utilities use `arguments` blocks

The project was developed and tested in Linux, but MATLAB scripts should also run on Windows and macOS when paths are specified appropriately.

### Libraries and hardware

- **Required MATLAB toolboxes:**
  - WLAN Toolbox
  - Base MATLAB installation
- **Third-party libraries:** none
- **Required hardware:** none for the included synthetic simulations
- Optional real-world measurements require a Wi-Fi sensing device or RF measurement system that reports synchronized channel phase at several frequencies
- A conventional laptop or desktop is sufficient

## Setup

1. Install MATLAB R2025b or a compatible recent release.
2. Clone or download the repository and open MATLAB at the project root:

   ```bash
   cd /path/to/FinalProject
   matlab
   ```
3. Add source directories to the MATLAB path:

   ```matlab
   cd('/path/to/FinalProject')
   addpath(genpath('src'))
   run('src/main.m')
   ```

   Alternatively, if MATLAB is already in the project root:

   ```matlab
   addpath(genpath('src'))
   run('src/main.m')
   ```
4. Scripts can also be run headlessly on Linux:

   ```bash
   matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/main.m')"
   ```

## Data placement and analysis

No external data is required for reproduction. The scripts generate synthetic phase measurements internally.

## Main results and plots

Run these commands from the MATLAB prompt after executing `addpath(genpath('src'))`. The scripts open figures but do not save files automatically. Save an active figure with:

```matlab
mkdir('results')
exportgraphics(gcf, 'results/output.png', 'Resolution', 300)
```

| Report result                       | Script                                  | MATLAB command                                 | Existing artifact                |                   Expected runtime | Notes                                                                                                                         |
|-------------------------------------|-----------------------------------------|------------------------------------------------|----------------------------------|-----------------------------------:|-------------------------------------------------------------------------------------------------------------------------------|
| **Report Figure 2: candidate TOFs** | `src/experiments/figure2Prototype.m`    | `run('src/experiments/figure2Prototype.m')`    | `results/figure2Prototype.png`   |            ~7 s, including startup | Displays candidate TOFs for 2.412, 2.462, 5.180, 5.300, and 5.825 GHz; true TOF is 1.5 ns. Prototype for `recreateFigure2.m`. |
| Phase-wrapping result               | `src/experiments/phaseWrappingDemo.m`   | `run('src/experiments/phaseWrappingDemo.m')`   | —                                |            ~7 s, including startup | Shows channel phase versus TOF over 0–1 ns.                                                                                   |
| Estimator-error curve               | `src/experiments/estimatorErrorDemo.m`  | `run('src/experiments/estimatorErrorDemo.m')`  | `results/estimatorErrorDemo.png` |            ~8 s, including startup | Shows objective curve, estimated TOF, and true TOF with 1 rad phase-noise standard deviation.                                 |
| Noise robustness                    | `src/experiments/noiseRobustnessDemo.m` | `run('src/experiments/noiseRobustnessDemo.m')` | `results/noiseRobusnessDemo.png` | Tens of seconds to several minutes | 50 noise levels × 1000 trials with a 1000-point TOF grid.                                                                     |
| TOF-error CDF                       | `src/experiments/cdfGeneration.m`       | `run('src/experiments/cdfGeneration.m')`       | `results/CDFPlotNoToolbox.png`   |      Typically under a few minutes | 100 random TOFs, 0–15 m range, 0.5 rad Gaussian phase noise, and 100,000 grid points.                                         |
| Basic end-to-end estimate           | `src/main.m`                            | `run('src/main.m')`                            | —                                |                      A few seconds | Uses a noiseless 2 ns TOF and prints the estimate.                                                                            |

Only **Figure 2** is explicitly named in the source. Other table entries are supporting plots and should be mapped to report numbering as appropriate.

Batch commands:

```bash
matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/experiments/figure2Prototype.m')"
matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/experiments/phaseWrappingDemo.m')"
matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/experiments/estimatorErrorDemo.m')"
matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/experiments/noiseRobustnessDemo.m')"
matlab -batch "cd('/path/to/FinalProject'); addpath(genpath('src')); run('src/experiments/cdfGeneration.m')"
```

Runtimes depend on CPU and MATLAB startup. The first three timings above were measured with MATLAB R2025b on the development machine; Monte Carlo timings are estimates.

## Reproducibility

The simulations use MATLAB random number generation. Set a seed before Monte Carlo runs:

```matlab
rng(1)
run('src/experiments/cdfGeneration.m')

rng('default')
run('src/experiments/noiseRobustnessDemo.m')
```

To save every currently open figure:

```matlab
mkdir('results')
figs = findall(0, 'Type', 'figure');
for k = 1:numel(figs)
    exportgraphics(figs(k), sprintf('results/figure_%02d.png', k), 'Resolution', 300);
end
```

## Core API

```matlab
phase = phaseFromTOF(freq, tau)
phases = generatePhaseMeasurements(freqs, tau)
candidates = candidateTOF(freq, phase, maxTOF)
[errors, tauGrid] = computeEstimatorErrorCurve(freqs, phases, maxTOF, points)
tauHat = estimateTOF(freqs, phases, maxTOF, points)g
```

- `freq` and `freqs`: carrier frequencies in Hz
- `tau`, `tauHat`, and `maxTOF`: TOF values in seconds
- `phase` and `phases`: wrapped channel phases in radians
- `points`: number of grid samples in the estimator search; default is 1000
- Candidate frequencies must correspond exactly to measured phase elements

## Units and interpretation

- Convert TOF seconds to nanoseconds with `tau * 1e9`.
- Convert TOF to distance with `distance = tau * 3e8`, using $3 \times 10^8$ m/s as an approximation of the speed of light in air.
- The CDF script uses `maxDistance = 15` m and derives `maxTOF = maxDistance / 3e8`.
- Phase is represented modulo $2\\pi`. Direct phase subtraction is therefore wrapped in `computeEstimatorErrorCurve.m`.

## Validation status

- `main.m` prints an estimate for a noiseless 2 ns TOF.
- The experiment scripts run without MATLAB add-on toolboxes.
- `recreateFigure2.m` is currently a placeholder and does not generate a figure.