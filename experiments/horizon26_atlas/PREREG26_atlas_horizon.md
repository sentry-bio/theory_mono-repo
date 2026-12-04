# PREREG26 — The 4-mer Atlas genealogical horizon, ancestor-aware collapse, and Archaea diagnostic

Written and frozen before reading the test outputs (2026-11-21).

## Questions closed

1. **BRF2026 Open Item (1):** The neutral 4-mer channel count (`pattern_channels_report.txt`, 25 Sep 2026)
   predicts a parameter-free pairwise genealogical horizon near `0.20` substitutions per site (`0.199`
   unweighted, `0.205` optimal at internal edge `delta = 0.10`, independent of genome length `L`). This
   horizon has not yet been measured as registered on the frozen Biosphere Atlas base map (`catalogue_coordinates.npz`,
   136-D whitened 4-mers, recipe fingerprint `3b92fc2b...`).
2. **Paper II §7.2 item (3):** PREREG21 showed the ancestor-aware (clade-centroid) reader beats the pairwise
   four-point reader at bacterial family depth (`0.90` vs `0.73`), where every family sat far above
   composition's mean-reversion line. Where does the ancestor-aware reader *itself* collapse as depth increases
   across orders, classes, and phyla?
3. **BRF2026 Open Item (2) (Archaea):** PREREG09 and PREREG21 failed in Archaea ("the archaeal family image is
   too diffuse"). Is Archaea's deficit a failure of the 4-mer base map itself, or an artifact of (a) smaller
   clade sample sizes / sparser sampling, (b) stronger covariance anisotropy in raw 136-D whitened 4-mers
   (remember `acurve.py` applied a learned projection `P` to Bacteria only and raw `z` to Archaea), or (c)
   faster composition forgetting? And does a **shrinkage-whitened (Ledoit–Wolf Mahalanobis) clade-centroid
   reader** improve archaeal recovery?

## Data (frozen, no learned component in the base map)

- Frozen 136-D whitened 4-mer base map: `catalogue_coordinates.npz` (`z`, 186,527 genomes, used raw without
  any domain-specific learned projection `P`).
- Reference genealogies: GTDB r220 `bac120_r220.tree` (Bacteria) and `ar53_r220.tree` (Archaea), joined by
  core NCBI accession (`GCA_`/`GCF_` 9-digit ID), with GTDB r220 taxonomy.

## Design (fixed before running)

1. **Part 1 — Pairwise 4-mer quartet horizon across continuous depth (`bac` and `ar`):**
   - Draw depth-balanced quartets `(A, B | C, D)` across 12 log-spaced tip-depth bins from `t = 0.02` to `2.0`
     substitutions per site (where `t` is the mean tip distance from the two internal nodes of the quartet,
     balance ratio `max/min tip <= 2.0`), with internal branch length `tau` restricted to two bands:
     - **Matched band (`tau in [0.05, 0.20]`):** centered on `delta = 0.10` to directly test the neutral `0.20`
       subst/site prediction.
     - **Broad band (`tau >= 0.05`):** to test robustness across edge lengths.
   - Cap at `300` quartets per depth bin (seed `2601`, deterministic sampling over internal tree edges).
   - Score pairwise four-point recovery on raw 136-D Euclidean distance in `z` (`d(A,B)+d(C,D) < min(d(A,C)+d(B,D), d(A,D)+d(B,C))`).
   - Estimate the `0.75` and `0.80` crossing depths $t_{0.75}, t_{0.80}$ by linear interpolation on isotonic
     (monotone-nonincreasing) bin means across bins with `n >= 30`.

2. **Part 2 — Ancestor-aware (clade-centroid) horizon across deep splits (`bac` and `ar`):**
   - Enumerate internal splits of `bac120_r220.tree` (and `ar53_r220.tree`) whose two daughter clades each
     contain at least `10` matched leaves (`bac`) or `6` matched leaves (`ar`), stratified into 10 log-spaced
     split-depth bins from `0.05` to `2.0` subst/site (split depth = mean tip distance from the split node),
     sampling up to `40` splits per bin (cap `60` leaves per daughter clade, seed `2602`).
   - On each split, measure:
     - `pairwise_4pt`: four-point quartet recovery over `100` random quartets across the split.
     - `centroid_euc`: leave-one-out Euclidean clade-centroid classification accuracy (exact PREREG21 reader).
     - `centroid_lw`: leave-one-out shrinkage-Mahalanobis (Ledoit–Wolf pooled within-clade covariance) centroid
       accuracy.
     - `centroid_matched`: leave-one-out Euclidean centroid accuracy subsampled to exactly `10` leaves per
       daughter clade (controlling for clade-size sampling density).
   - Measure the `0.80` and `0.75` collapse depths of each reader.

3. **Part 3 — Bacteria vs. Archaea diagnostic:**
   - Compare raw 136-D variogram decay (mean-squared Euclidean distance vs patristic distance $\tau$ in 16
     log-spaced bins from `0.01` to `3.0` subst/site), effective rank ($\mathrm{tr}(\Sigma)^2 / \mathrm{tr}(\Sigma^2)$)
     within families and across domains, and matched-depth pairwise + centroid accuracy between Bacteria and
     Archaea on the *identical* raw 136-D base map `z`.

## Registered Verdicts

- **A1 (Pairwise 4-mer horizon matches neutral channel prediction):** On `bac` (matched band `tau in [0.05, 0.20]`),
  (i) four-point recovery is `>= 0.85` in the shallowest populated bin (`t < 0.08`), (ii) declines monotonically
  with depth (Spearman `rho <= -0.85`), (iii) crosses `0.75` within `[0.10, 0.35]` subst/site (bracketing the
  `0.20` parameter-free prediction), and (iv) falls below `0.55` at `t >= 1.0`.
- **A2 (Ancestor-aware reader extends the horizon and then collapses):** On `bac` internal splits, (i)
  `centroid_euc` exceeds `pairwise_4pt` in every populated bin with `t >= 0.10`, (ii) `centroid_euc`'s `0.80`
  horizon exceeds `pairwise_4pt`'s by at least `1.5x`, and (iii) `centroid_euc` declines with depth (Spearman
  `rho <= -0.75`) and crosses below `0.80` at deep splits (locating the ancestor-aware collapse depth).
- **A3 (Archaea diagnostic & reader comparison):** On `ar` (raw 136-D `z`), (i) pairwise and centroid recovery
  both decline with depth (Spearman `rho <= -0.70`), (ii) `centroid_euc` beats `pairwise_4pt` in at least 75%
  of populated depth bins, and (iii) `centroid_lw` beats `centroid_euc` in Archaea by `>= +0.02` mean accuracy
  at deep bins (`t >= 0.30`).

Overall verdict: **HORIZON AND COLLAPSE MEASURED** if A1 and A2 pass (with A3 scored independently for the
archaeal band).
