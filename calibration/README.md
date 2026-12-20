# Toy-to-Real Calibration Harness (Artifact 10)

A lightweight, zero-download Python calibration suite reproducing the five core pillars of the Addressability Programme on any laptop in **under 10 seconds** (`numpy`, `scipy`, and optionally `matplotlib`).

Its purpose is to bridge the gap between the Lean 4 formal core (`lean-modules/` + `lean-closed-loop/` + `lean-reading-ceiling/`, 25 modules, 613 theorems and lemmas) and planetary-scale genomic datasets (`experiments/`): any physicist, biologist, or ML researcher can inspect, perturb, and attempt to falsify the unmodified law on toy models before touching a gigabyte of real data.

## Quick Start

```bash
python3 calibration/run_calibration.py --plot
```

Outputs:
- Console verification report with exact theoretical vs. numerical checks
- `calibration/output/calibration_results.json` (machine-readable summary)
- `calibration/output/calibration_summary.png` (4-panel diagnostic figure, when `--plot` is passed)

## What It Tests

| Module | Law Tested | Formal / Empirical Anchor |
|---|---|---|
| **1. Wall 1 Geometry** | Flat ($\mathbb{R}^2$) vs. Hyperbolic ($\mathbb{H}^2$) binary-tree distortion + exact **Balloon 4-rung separation** (`Stable 0 ∧ Causal 3` fits at rate $\log 2$; `Rel(D,K)` collapses as $d_M/d_S = 1/R \to 0$) | `CausalSeparation.lean` (`F06`), `CoarseConverse.lean` (`F04`) |
| **2. Wall 2 Timing & Rate-Tail** | Exact Kesten–Stigum phase transition at $\beta / (2\rho) = 1$ + unweighted vs. rate-weighted quartet recovery under $\mathrm{Gamma}(a, 1)$ rate spectra verifying $1/(2(a+1)) < 1/(a+2)$ | `Window.lean` (`F11`), `RateTail.lean` (`F12`), `PREREG22`, `PREREG23b` |
| **3. Non-Circular Curvature & Fisher–Rao** | Gromov $\delta$-hyperbolicity against dimension-matched Euclidean nulls + numerical Fisher–Rao curvature verification across all **six location-scale families** (Gaussian, Laplace, Logistic, Student-$t(8)$, Student-$t(3)$, Cauchy), all yielding exact constant negative curvature $K = -1/c_\sigma$ | Paper I §4.2 (`F09`), Paper III Blueprint (`docs/PAPER_III_BLUEPRINT.md`) |
| **4. Two Faces of Heredity** | Fast vectorized Wright–Fisher simulation demonstrating (a) Eigen error-threshold simultaneous flip (master retention down, genealogy readability up) and (b) background-selection coalescent compression into Quadrant 2 | `PREREG27` (`experiments/two_faces/`) |
| **5. Closed-Loop Conservation & Maxwell Coexistence** | Verifies the exact DNA mismatch-repair tolerance threshold ($d_0 < 18.75\%$), variational double-well quasi-potential $U(d)$ and unique Maxwell coexistence rate ($r_{\mathrm{Maxwell}} \approx 3.63\,r_{\mathrm{crit}}$ at $d_0=4\%$), modular linkage rescue, and coherence–legibility state equation $t^2 I = \tau^2 F^4(\ln F)^2$ peaking at $F^*=e^{-1/2}$ | `RelationalFreeze.lean` (`F18`), `ConservationLaw.lean` (`F20`), Paper I Prop. 5.9, Paper II v6 §§2.1–2.2 |

## Plugging In Your Own Data

Import the helper functions directly from `calibration/run_calibration.py`:
- `gromov_delta_rel(D, n_quads=4000, rng=...)` — computes scaled Gromov $\delta$-hyperbolicity ($2\delta/\mathrm{diam}$) on any symmetric distance matrix `D`, along with a dimension-matched Euclidean null comparison (`euclidean_null_delta`).
- `fisher_rao_curvature(log_f, dlog_f)` — verifies intrinsic negative curvature $K = -1/c_\sigma$ for any smooth symmetric location-scale density.
