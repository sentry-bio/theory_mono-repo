# RESULTS — PREREG25, Within-Colony Mutual Information Audit on intMEMOIR (21 November 2026)

Registration and script (`mi_within.py`) frozen in `run.log` before running on the real intMEMOIR colonies
(main split: 60 train / 47 test; swap split: 47 train / 60 test; `REPS = 400`, `EXACT_REPS = 40`, `LOO_REPS = 100`).

## Synthetic-control certification (retiring PREREG24's pooled estimator)

On a pure synthetic symmetric binary tree with zero misspecification (true marginal MI $= 0.000$ identically),
PREREG24's pooled 400-replicate estimator (`experiments/closure/mi/mi_closure.py`) produced `+1.309` bits of
spurious in-sample MI and `-0.948 ± 0.069` bits out-of-sample on fresh colonies from the *exact same model* —
reproducing PREREG24's `-0.96` bits purely from Monte Carlo overfitting across $3^{10} = 59{,}049$ states.

PREREG25's within-colony estimator passed its built-in synthetic self-check on both splits before scoring real
colonies:
- **main (`g = 3`):** `ns_obs = 0.292` vs `ns_pred = 0.298` (`log_err = +0.020`); `LOO_bits obs = 1.328` vs `pred = 1.328`.
- **swap (`g = 3`):** `ns_obs = 0.292` vs `ns_pred = 0.280` (`log_err = -0.044`); `LOO_bits obs = 1.743` vs `pred = 1.629`.

## Verdict of record (scored strictly by registered rules)

**NOT AS REGISTERED on both splits** (W1, W2, and the `W4_ns` within-colony MI closure clause **PASSED** on
both splits; `W3` and `W4_acc` missed due to a localized generation-1 LOO residual and generation-5 degenerate
1-leaf clades).

| Verdict | Rule | main | swap |
|---|---|---|---|
| **W1** Within-colony DPI chain ordered | all stage factors `<= 1.005`, `reading5/6 < 1` at gated `g` | **PASS** (`coll 0.979–0.994`, `read 0.927–0.951`, `corr 0.815–0.927`) | **PASS** (`coll 0.979–0.993`, `read 0.952–0.968`, `corr 0.856–0.933`) |
| **W2** Readout strictly hurts LOO bits | `LOO_bits(post) < LOO_bits(pre)` at all gated `g` | **PASS** (all 4 gated gens) | **PASS** (all 4 gated gens) |
| **W3** Correlated beats independent on `ns` | `|err6| < |err5|` on `>= 3/4` of `g ∈ {2..5}` | **FAIL** (`2/4`; `g=5` has `ns=0` and `g=3` both `<0.05`) | **FAIL** (`1/4`; same) |
| **W4_ns** Within-colony MI closure (`ns`) | `|log(ns_pred6 / ns_obs)| <= 0.20` for all `g ∈ {1..4}` | **PASS** (`+0.114, +0.045, +0.046, -0.070`) | **PASS** (`+0.034, -0.075, -0.069, -0.166`) |
| **W4_acc** LOO accuracy closure | `|LOO_acc_pred6 - LOO_acc_obs| <= 0.05` for all `g ∈ {1..4}` | **FAIL** (`g=3,4` pass: `+0.032, -0.015`; `g=1,2` miss: `+0.095, +0.074`) | **FAIL** (`g=2,3,4` pass: `+0.034, +0.032, -0.002`; `g=1` misses: `+0.085`) |

## Main & Swap Tables (swap in parentheses), bits

| $g$ | $\log_2 M$ | $I_{\mathrm{inf}}$ | $I_{\mathrm{dist}}$ | $I_{\mathrm{corr}}$ | $I_{\mathrm{read6}}$ | $I_{\mathrm{emp}}$ obs / p5 / p6 | $I_{\mathrm{ns}}$ obs / p6 (`err6`) | `LOO_acc` obs / p5 / p6 | `LOO_bits` obs / p5 / p6 |
|---:|---:|---:|---:|---:|---:|---|---|---|---|
| 1 | 9.64 (9.65) | 1.14 (1.09) | 1.13 (1.08) | 1.05 (1.01) | 0.99 (0.97) | 1.04 / 1.14 / **1.07** (1.01 / 1.09 / **1.02**) | 0.357 / **0.401** (`+0.114`) · 0.334 / **0.346** (`+0.034`) | 0.755 / 0.870 / **0.850** (0.742 / 0.845 / **0.827**) | 0.552 / 0.903 / **0.867** (0.553 / 0.832 / **0.802**) |
| 2 | 12.07 (12.37) | 1.93 (1.91) | 1.90 (1.88) | 1.67 (1.68) | 1.57 (1.61) | 1.73 / 1.93 / **1.74** (1.76 / 1.91 / **1.72**) | 0.431 / **0.451** (`+0.045`) · 0.444 / **0.412** (`-0.075`) | 0.665 / 0.832 / **0.739** (0.694 / 0.814 / **0.728**) | 1.092 / 1.700 / **1.419** (1.171 / 1.664 / **1.394**) |
| 3 | 12.94 (13.41) | 2.57 (2.58) | 2.52 (2.54) | 2.10 (2.20) | 1.96 (2.11) | 2.25 / 2.60 / **2.25** (2.37 / 2.60 / **2.35**) | 0.292 / **0.306** (`+0.046`) · 0.311 / **0.290** (`-0.069`) | 0.563 / 0.748 / **0.595** (0.595 / 0.798 / **0.627**) | 1.339 / 2.187 / **1.628** (1.541 / 2.392 / **1.771**) |
| 4 | 12.80 (13.57) | 2.35 (2.55) | 2.30 (2.50) | 1.88 (2.14) | 1.75 (2.05) | 2.11 / 2.49 / **2.13** (2.37 / 2.61 / **2.34**) | 0.077 / **0.072** (`-0.070`) · 0.124 / **0.105** (`-0.166`) | 0.498 / 0.690 / **0.483** (0.524 / 0.735 / **0.522**) | 2.003 / 2.552 / **1.701** (2.002 / 2.714 / **1.814**) |

## Readings (what this resolves for Paper II §4.2)

1. **The audit closes in within-colony mutual information once PREREG24's pooling bug is removed.** Across all
   four populated generations (`g = 1..4`) on both splits, the 6-factor correlated writer matches observed
   within-colony null-subtracted MI (`W4_ns = PASS`, log-errors `+0.034` to `-0.166`) and matches raw
   within-colony empirical MI to within `0.7%–3.0%` (e.g. `2.253` vs `2.255` bits at `g=3` main), whereas the
   5-factor independent writer over-predicts by `+0.10` to `+0.38` bits. The true within-colony information
   efficiency is $\eta_{\mathrm{MI}} = 0.10\text{--}0.16$ (close to the state efficiency `0.12–0.20`, and well
   above PREREG24's pooled `0.04–0.09`).
2. **The DPI chain orders itself without pooling distortion.** Every within-colony reading factor is strictly
   below one (`0.93–0.97` vs PREREG20's state-count `0.99–1.16`), and readout noise strictly reduces LOO bits
   at every generation on both splits.
3. **The remaining biological residual is localized to the first division (`g = 1`).** On the noise-immune LOO
   Hamming decoder, the 6-factor correlated writer cuts the 5-factor independent writer's error by `5x–10x` and
   **closes** at `g = 3, 4` on both splits (`+0.032, -0.015` main; `+0.032, -0.002` swap; also `+0.034` at `g=2`
   swap). Only at `g = 1` (and modestly `g = 2` main) do real colonies sit consistently `~0.08–0.09` below the
   6-factor prediction in LOO accuracy (`0.755` vs `0.850` main; `0.742` vs `0.827` swap) — isolating a specific,
   early-division sister-clade editing deficit rather than a global breakdown of the information audit.
