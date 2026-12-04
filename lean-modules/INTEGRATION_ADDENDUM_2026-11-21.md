# Integration addendum, 2026-11-21 — three new modules closing the ladder, Question 3.4, and the rate-tail bridge

Status: all three modules compiled locally against the pinned `sentry-bio/addressability-limit` library
(Lean `4.34.0-rc1`, pinned Mathlib), zero `sorry`, zero warnings, every theorem depending exclusively on
`[propext, Classical.choice, Quot.sound]`; axiom check files and logs in `lean-modules/axcheck/`; comparator
challenge modules and job JSONs in `lean-modules/Challenges/` type-checked cleanly.

## Files to add (in addition to INTEGRATION.md and the 14 Oct addendum)

| file | what it adds | depends on |
|---|---|---|
| `theory/lean/ActiveGeometry/CausalSeparation.lean` | `binaryParent`, `causal_dist_take_le`, **`causal_upper_lipschitz`** (causality on the binary tree implies the upper Lipschitz bound `dist (addr u) (addr v) ≤ m · dist u v`), `causal_radial_of_root`; `wordsOfLengthLe`, `binaryTreeRetentiveSource` (retentive, parent-closed, clock-ULF, metric-ULF with `f(t) = (2t+1)·2^t`, growth `log 2`); `balloonCausalCode` (`Base`, `Stable 0`, `Causal binaryParent 3`); **`balloon_four_rung_separation`** (`C_rel(B) = 0 < log 2 = C_{Stable 0 ∧ Causal 3}(B) = C_{Causal 3}(B) = C_{Stable 0}(B) = C_block(B)` over metric-ULF sources at `ε = c = 1`). | `CoarseConverse` |
| `theory/lean/ActiveGeometry/ClockUniversality.lean` | `isometryDistortion`, `thinnedBlockSource`, `thinnedBlockSource_ulf`, `thinnedBlockSource_hasGrowth`, **`clock_ulf_isometry_capacity`** (`C_{clock-ULF, Rel(1,0)}(c) = c · h_pack` unconditionally in every proper host with convergent `h_pack > 0`); `Ultrametric`, **`fourPoint_of_ultrametric`** (every ultrametric satisfies Buneman's four-point condition); named hypothesis `MetricRamsey` (BLMN 2005 / Mendel–Naor 2007) and **`clock_ulf_tree_universality`** (resolving Paper I Question 3.4 for arbitrary distortion: `sup_D C_{clock-ULF trees, Rel(D,0)}(c) = c · h_pack` universally). | `Structured` |
| `theory/lean/ActiveGeometry/RateTail.lean` | **`censusRatio_eq`**, `censusRatio_tendsto_atTop`, `censusRatio_tendsto_zero` (Kesten–Stigum as the min form for the census reader at CLT resolution `ε / √(e^{βτ})`); `unweightedExp`, `weightedExp`, **`unweightedExp_lt_weightedExp`** (`1/(2(a+1)) < 1/(a+2)` for all `a > 0`), `unweightedExp_strictAnti`, `weightedExp_strictAnti`, `unweightedExp_tendsto_zero`, `weightedExp_tendsto_zero`; **`unweighted_depth_bound`**, **`weighted_depth_bound`** (exact finite-`L` power-law inversions). | Mathlib only |

## Edits to `theory/lean/ActiveGeometry.lean`
Add:
```lean
import ActiveGeometry.CausalSeparation
import ActiveGeometry.ClockUniversality
import ActiveGeometry.RateTail
```
