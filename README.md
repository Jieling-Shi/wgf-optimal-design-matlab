# CWSA/WGF Optimal Design MATLAB

MATLAB code accompanying a paper on CWSA-based E-optimal design, CWSA-based minimax-single-parameter design, WGF-based D-optimal design, and PSO benchmarks. Here WGF denotes particle Wasserstein gradient flow for the D-criterion, and CWSA denotes constrained Wasserstein steepest ascent for the E- and SP-criteria. The repository packages the included experiments, selected saved outputs, and comparison scripts in a standalone layout.

## Associated Manuscript

This repository accompanies the manuscript _Gradient Flow for Finding E-optimal Designs_ by Jieling Shi, Kim-Chuan Toh, Xin T. Tong, and Weng Kee Wong.

A public preprint version is available at [arXiv:2601.14147](https://arxiv.org/abs/2601.14147).

## Included Experiments

- E-optimal CWSA and PSO: `linear_ball_2`, `linear_ball_5`, `linear_cube_2`, `linear_cube_5`, `logistic_cube_3`
- D-optimal WGF and PSO: `linear_ball_5`, `linear_cube_5`
- Minimax-single-parameter (SP) CWSA and PSO: `orth_linear_cube_5`

## Requirements

- MATLAB R2024b was used for local validation.
- SDPT3 is required only for E-optimal CWSA runs, where the inner SDP direction solve uses SDPT3.
- PSO benchmarks, D-optimal WGF, SP CWSA, and plotting from saved outputs do not require SDPT3.

## SDPT3 Installation

This repository does not distribute SDPT3.

The official SDPT3 download page is [here](https://blog.nus.edu.sg/mattohkc/softwares/sdpt3/).

You can make SDPT3 available in either of two ways:

1. Extract `SDPT3-4.0` into `third_party/SDPT3-4.0/`.
2. Install it elsewhere and run `addpath(genpath('/path/to/SDPT3-4.0'));` before the affected experiments.

If `sqlp` is already on the MATLAB path, the code uses it directly.

## Setup

```matlab
addpath('/path/to/wgf-optimal-design-matlab');
startup;
```

## Quick Start

WGF example:

```matlab
run('/path/to/wgf-optimal-design-matlab/experiments/wgf/run_wgf_d_linear_ball_5.m');
```

PSO example:

```matlab
run('/path/to/wgf-optimal-design-matlab/experiments/pso/run_pso_e_linear_cube_2_100.m');
```

Comparison figure example:

```matlab
run('/path/to/wgf-optimal-design-matlab/experiments/compare/compare_e_linear_cube_5.m');
```

After installing SDPT3, an E-optimal CWSA example is:

```matlab
run('/path/to/wgf-optimal-design-matlab/experiments/wgf/run_wgf_e_linear_ball_2.m');
```

## Repository Structure

- `src/`: core CWSA/WGF, PSO, plotting, solver, and utility code
- `problems/`: named experiment definitions
- `experiments/`: scripts for CWSA runs, WGF runs, PSO runs, and comparison figures
- `examples/`: lightweight entry points for individual included experiments
- `tests/`: smoke tests for ball, cube, and SP runs
- `outputs/`: selected saved CWSA results, WGF results, PSO results, and comparison PDFs
- `REPRODUCIBILITY.md`: saved-result summaries, output files, and figure provenance

## Reproducibility

Saved-result notes, output files, and figure provenance are documented in `REPRODUCIBILITY.md`.

## Citation

If you use this repository, please cite:

Jieling Shi, Kim-Chuan Toh, Xin T. Tong, and Weng Kee Wong. _Gradient Flow for Finding E-optimal Designs_. arXiv:2601.14147, 2026. [https://doi.org/10.48550/arXiv.2601.14147](https://doi.org/10.48550/arXiv.2601.14147)

```bibtex
@misc{shi2026gradient,
  title        = {Gradient Flow for Finding E-optimal Designs},
  author       = {Shi, Jieling and Toh, Kim-Chuan and Tong, Xin T. and Wong, Weng Kee},
  year         = {2026},
  eprint       = {2601.14147},
  archivePrefix = {arXiv},
  primaryClass = {math.OC},
  doi          = {10.48550/arXiv.2601.14147},
  url          = {https://arxiv.org/abs/2601.14147}
}
```

## License

BSD-3-Clause. See `LICENSE`.
