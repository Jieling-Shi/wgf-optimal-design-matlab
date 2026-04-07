# Reproducibility Notes

## Conventions

- All current comparison figures use a common horizon of `1000` iterations.
- If a saved CWSA or WGF run is longer than `1000` iterations, the comparison figure uses the first `1000` entries of its saved `current_curve`.
- All compare scripts load the corresponding main retained result in `outputs/wgf/`; no separate comparison-only files are required.
- PSO summary statistics below are computed from `result.meta.final_best_values` over `100` trials.
- `mean_current_t1000` denotes the last entry of the saved `mean_current_curve` in the corresponding `1000`-step PSO result file.

## CWSA and WGF Saved Results

| Criterion | Problem | Seed | Step size | Saved horizon | Saved final value | Result file |
| --- | --- | ---: | --- | ---: | ---: | --- |
| `E` | `linear_ball_2` | `0` | `alpha_k = 30 / k^0.5` | `1000` | `0.099654148205426` | `outputs/wgf/e_linear_ball_2.mat` |
| `E` | `linear_ball_5` | `1019` | `alpha_k = 115 / k^0.64` | `2000` | `0.026520653866347` | `outputs/wgf/e_linear_ball_5.mat` |
| `E` | `linear_cube_2` | `1005` | `alpha_k = 18 / sqrt(k)` for `1 <= k <= 1000`, then `12 / sqrt(k)` for `1001 <= k <= 10000` | `10000` | `0.199688115782208` | `outputs/wgf/e_linear_cube_2.mat` |
| `E` | `linear_cube_5` | `1021` | `alpha_k = 100 / k^0.6` | `10000` | `0.191656284619419` | `outputs/wgf/e_linear_cube_5.mat` |
| `E` | `logistic_cube_3` | `1002` | `alpha_k = 60 / (1 + 0.004 (k - 1))` | `1000` | `0.153884064428420` | `outputs/wgf/e_logistic_cube_3.mat` |
| `D` | `linear_ball_5` | `3` | `alpha_k = 1 / (1 + 0.001 (k - 1))` | `1000` | `-60.680509774521624` | `outputs/wgf/d_linear_ball_5.mat` |
| `D` | `linear_cube_5` | `1151` | `alpha_k = 200` | `1000` | `-14.716108464978099` | `outputs/wgf/d_linear_cube_5.mat` |
| `SP` | `orth_linear_cube_5` | `1016` | `alpha_k = max(32.5 / k^0.82, 0.45)` | `10000` | `-1.000310230656293` | `outputs/wgf/sp_orth_linear_cube_5.mat` |

## PSO `1000`-Step Results

| Criterion | Problem | Trial seed rule | Mean final-best | Worst final-best | Best final-best | `mean_current_t1000` | Result file |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- |
| `E` | `linear_ball_2` | `123 + 2 * runID` | `0.095987639534579` | `0.092611484286333` | `0.098836116826135` | `0.095974275616369` | `outputs/pso/e_linear_ball_2_100.mat` |
| `E` | `linear_ball_5` | `123 + 2 * runID` | `0.023961133939818` | `0.023061077392893` | `0.025030743243479` | `0.023952132631705` | `outputs/pso/e_linear_ball_5_100.mat` |
| `E` | `linear_cube_2` | `2020 + 3 * runID` | `0.193175583435539` | `0.182907387013769` | `0.198647825708284` | `0.193168834241902` | `outputs/pso/e_linear_cube_2_100.mat` |
| `E` | `linear_cube_5` | `2020 + 3 * runID` | `0.152969348997956` | `0.062230408239903` | `0.167402033383108` | `0.152936991564551` | `outputs/pso/e_linear_cube_5_100.mat` |
| `E` | `logistic_cube_3` | `1000 + 2 * runID` | `0.152103923054685` | `0.150444617379818` | `0.152790245416648` | `0.152016345580636` | `outputs/pso/e_logistic_cube_3_100.mat` |
| `D` | `linear_ball_5` | `123 + 2 * runID` | `-61.019184996938712` | `-62.807533478512894` | `-60.694675631632876` | `-61.019303972882341` | `outputs/pso/d_linear_ball_5_100.mat` |
| `D` | `linear_cube_5` | `1000 + 3 * runID` | `-19.563761096224553` | `-25.471096525197900` | `-14.844962378818625` | `-19.563761470864996` | `outputs/pso/d_linear_cube_5_100.mat` |
| `SP` | `orth_linear_cube_5` | `2020 + 3 * runID` | `-1.144270253012171` | `-1.274758387571207` | `-1.044825373235759` | `-1.144270253012171` | `outputs/pso/sp_orth_linear_cube_5_100.mat` |

## Current `1000`-Step Compare Figures

- `outputs/figures/compare_e_linear_ball_2.pdf`
- `outputs/figures/compare_e_linear_ball_5.pdf`
- `outputs/figures/compare_e_linear_cube_2.pdf`
- `outputs/figures/compare_e_linear_cube_5.pdf`
- `outputs/figures/compare_e_logistic_cube_3.pdf`
- `outputs/figures/compare_d_linear_ball_5.pdf`
- `outputs/figures/compare_d_linear_cube_5.pdf`
- `outputs/figures/compare_sp_orth_linear_cube_5.pdf`

These figures use the corresponding main retained CWSA or WGF result and retained PSO result files listed above.
