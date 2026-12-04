# PREREG25 — The audit in within-colony mutual information on intMEMOIR

Written and frozen before running on the real intMEMOIR colonies (2026-11-21).

## Why this registration exists (retiring PREREG24's pooled estimator)

PREREG24 (`experiments/closure/mi/`) tested the recorder audit in mutual information and returned
`NOT AS REGISTERED` on both splits because the observed model-critic score `I_obs,model6` was negative
(`-0.35` to `-0.98` bits) at every generation.

A synthetic-model audit run *before* this registration (on a completely symmetric depth-5 binary tree with
known independent edit dynamics and zero misspecification, where the true marginal mutual information
$I(\ell; Y_{\mathrm{marginal}}) \equiv 0$ identically by symmetry) proved that PREREG24's estimator suffers
from two compounding defects:

1. **Marginal vs. within-colony target.** Pooling `400` independent simulated colonies into one empirical
   distribution $p(x \mid \ell)$ evaluates the *marginal* MI across random colony realizations (which vanishes
   on any symmetric tree because lineage labels are exchangeable before edits occur). What a lineage recorder
   actually carries is the **within-colony** mutual information $\mathbb{E}_{\mathrm{colony}}[I(\ell; Y \mid
   \mathrm{colony})]$: given the realized edits in one colony, how many bits a leaf's tape carries about its
   generation-$g$ lineage.
2. **Finite-sample overfitting in $3^{10} = 59{,}049$ states.** Pooling `400` independent draws per lineage
   over `59,049` tape states memorizes each lineage's 400 random draws, creating `+1.31` bits of spurious
   in-sample MI on the symmetric binary tree (true value `0.000`) and `-0.95 ± 0.07` bits of out-of-sample
   log-likelihood-ratio penalty when scoring fresh synthetic colonies drawn from the *exact same model* —
   reproducing PREREG24's `-0.96` bits without any model misspecification.

PREREG24 stays on the ledger as `NOT AS REGISTERED`. This registration tests the recorder's information
audit using **within-colony** estimators that are free of both defects.

## Data and frozen writers

Unchanged from PREREG20 and PREREG24: 107 imaged intMEMOIR colonies (Chow et al. 2021), main split (60 train
/ 47 test) and swap split (47 train / 60 test), importing the frozen PREREG4 independent writer (`sim_indep`)
and PREREG9/20 correlated donor writer (`sim_corr`) and readout mixture (`read_leaves`, `ro`) unchanged from
`experiments/closure/closure_recorder.py`. `REPS = 400` simulated colonies per test colony; `NPERM = 200`
within-colony leaf-label permutations per colony. Gated generations: those with `N >= 50` lineages across test
colonies (and, for leave-one-out metrics, at least 50 leaves belonging to lineages of size `>= 2`).

## Quantities computed per colony (never pooled across replicates)

1. **Exact within-colony DPI chain (model stages, averaged across `r = 1..REPS` single colonies):**
   For each simulated colony `r` and generation `g` (over lineages with at least one leaf):
   - `I_inf(c, r)`: empirical within-colony MI $I_{\mathrm{emp}}(\ell; E_r)$ using unique event IDs.
   - `I_dist(c, r)`: empirical within-colony MI $I_{\mathrm{emp}}(\ell; S_r)$ on the finite 10-site tape.
   - `I_read5(c, r)`: exact expected post-readout MI $I(\ell; Y \mid S_r)$ obtained by passing each lineage's
     empirical tape distribution *within that single colony `r`* through the analytic readout channel $T_{\mathrm{ro}}$.
   - `I_corr(c, r)`: empirical within-colony MI $I_{\mathrm{emp}}(\ell; S^{\mathrm{corr}}_r)$ under the correlated writer.
   - `I_read6(c, r)`: exact expected post-readout MI $I(\ell; Y \mid S^{\mathrm{corr}}_r)$ through $T_{\mathrm{ro}}$.
   Because $T_{\mathrm{ro}}$ is a Markov kernel applied to each single colony's empirical distribution, the
   data-processing inequality guarantees $I_{\mathrm{read5}} \le I_{\mathrm{dist}} \le I_{\mathrm{inf}}$ and
   $I_{\mathrm{read6}} \le I_{\mathrm{corr}}$ colony by colony.

2. **Matched finite-sample observables (computed identically on each real colony and each simulated replicate):**
   - **Observable A — Null-subtracted within-colony MI ($I_{\mathrm{ns}}$):**
     $$I_{\mathrm{ns}}(Y) = \max\bigl(0,\ I_{\mathrm{emp}}(\ell; Y) - \mathbb{E}_{\pi}[I_{\mathrm{emp}}(\pi(\ell); Y)]\bigr)$$
     where $\pi$ permutes leaf lineage labels uniformly within the colony (`NPERM = 200` on real colonies; `20`
     permutations per replicate across `400` replicates = `8,000` null draws per colony on simulated replicates).
   - **Observable B — Within-colony Leave-One-Leaf-Out (LOO) Hamming decoder (`LOO_bits`, `LOO_acc`):**
     For each leaf $i$ whose generation-$g$ lineage $\ell_i$ has $\ge 2$ leaves in the colony, let $d_H(i, k)$
     be the mean Hamming distance (over the 10 sites) between leaf $i$'s record and all *other* leaves in
     candidate lineage $k$ (for $k = \ell_i$, excluding leaf $i$ itself; restricted to candidate lineages with
     at least one other leaf). Form the posterior
     $$p_{\mathrm{LOO}}(k \mid i) \propto w_k \exp(-\gamma\, d_H(i, k)),$$
     where $w_k$ is the leaf count of lineage $k$ (excluding $i$) and $\gamma > 0$ is a single inverse-temperature
     scalar fitted on the **training colonies only** (maximizing mean LOO log-likelihood across training colonies)
     and frozen before scoring test colonies. Record:
     - `LOO_bits`: mean of $\log_2(p_{\mathrm{LOO}}(\ell_i \mid i) / \tilde w_{\ell_i})$ across eligible leaves
       (bits gained over the leave-one-out leaf-frequency prior; strictly immune to noise fabrication because
       independent readout noise on leaf $i$ can only increase $d_H(i, \ell_i)$ in expectation).
     - `LOO_acc`: leave-one-out top-1 accuracy (tie-broken uniformly among tied argmins of $d_H(i, k)$).

3. **Efficiency:** $\eta_{\mathrm{MI,pred6}}(g) = \overline{I}_{\mathrm{read6}}(g) / \log_2 M(g)$ and matched
   $\eta_{\mathrm{ns,obs}}(g) = \overline{I}_{\mathrm{ns,obs}}(g) / \log_2 M(g)$.

## Registered verdicts (scored on both main and swap splits)

- **W1 (Within-colony DPI chain ordered):** Every model stage ratio (`collisions = I_dist / I_inf`,
  `reading5 = I_read5 / I_dist`, `correlation = I_corr / I_dist`, `reading6 = I_read6 / I_corr`) is $\le 1.005$
  (tolerance for Monte Carlo variance on `correlation`) and strictly $< 1$ for `reading5` and `reading6` at
  every gated generation.
- **W2 (Readout noise strictly hurts LOO information):** For both writers, `LOO_bits` after readout is
  strictly smaller than `LOO_bits` before readout at every gated generation (confirming LOO is immune to the
  state-count noise-fabrication artifact).
- **W3 (Correlated writer beats independent writer in information):** On gated generations $g \ge 2$,
  $|\log(I_{\mathrm{ns,pred6}} / I_{\mathrm{ns,obs}})| < |\log(I_{\mathrm{ns,pred5}} / I_{\mathrm{ns,obs}})|$
  on at least 3 of 4 generations `g ∈ {2,3,4,5}` (or all gated $g \ge 2$).
- **W4 (Within-colony information closure):** On all gated generations $g \in \{1..4\}$ (where clades have
  sufficient leaves per lineage, `eligible_leaves >= 50`):
  - `|log(I_ns_pred6 / I_ns_obs)| <= 0.20`, AND
  - `|LOO_acc_pred6 - LOO_acc_obs| <= 0.05`.
  Overall verdict: **WITHIN-COLONY INFORMATION CLOSURE LOCATED** if W1–W4 all pass on both splits;
  **PARTIAL (RESIDUAL LOCATED)** if W1–W3 pass and W4 fails (reporting the exact sign and magnitude of the
  residual free of PREREG24's estimator bug); **NOT AS REGISTERED** otherwise.

## Synthetic-control certification (built into the script)

Before scoring real test colonies, the script runs a self-check on 50 synthetic test colonies drawn from the
exact correlated writer + readout model and asserts that the matched within-colony log-ratio is within `±0.05`
and `LOO_bits > 0` (the exact control PREREG24 failed by `-0.95` bits).
