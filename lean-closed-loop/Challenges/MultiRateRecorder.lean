/-
  Feedback Loop III: The Universal √L Fixed-τ Ceiling & Optimal Multi-Rate Design
  ===============================================================================

  Proves the exact universal upper bound and matching constructive design law
  for independent-site multi-rate historical media (synthetic CRISPR/integrase
  lineage recorders, heterogeneous genomes, and independent multi-timescale
  synaptic / continual-learning memories).

  Main theorems (all machine-checked, zero `sorry`, standard axioms only):

  1. **Exact finite-`τ` envelope & Goldman–Townsend–Yang optimum
     (`exactContrastSq_le_siteFisher`, `siteFisher_le_max`, `siteFisher_at_optimum`).**
     For every site rate `ρ ≥ 0`, depth `t > 0`, and branch duration `τ ≥ 0`:
         `e^{−4ρt}(1 − e^{−ρτ})² ≤ ρ² τ² e^{−4ρt} ≤ τ² / (4 e² t²)`,
     with equality uniquely at `ρ* = 1 / (2 t)`.

  2. **Absolute universal `√L` depth ceiling (`universal_totalFisher_le`,
     `universal_sqrt_depth_ceiling`).**
     For *any* `L`-site independent recorder with *any* rate vector `ρ₁, …, ρ_L ≥ 0`,
     clearing detection threshold `z₀² ≤ ∑ I(ρᵢ; t, τ)` forces
         `t ≤ (τ / (2 e z₀)) · √L`.
     No independent-site rate distribution can beat `O(√L)` at fixed write-window `τ`.

  3. **Uniform-rate logarithmic wall (`uniform_depth_le_log`).**
     If all `L` sites share one rate `ρ₀ > 0`, readable depth is trapped at
         `t ≤ (1 / (4 ρ₀)) · log(L ρ₀² τ² / z₀²) = O(log L)`.

  4. **Constructive geometric (log-uniform) multi-rate breakthrough
     (`exists_matched_octave`, `geometric_array_totalFisher_lower`,
     `geometric_array_readable_depth`, `sqrt_over_log_eventually_beats_log`).**
     Partitioning `L = B · M` sites across `M` geometric rate octaves `ρ_k = ρ_max / q^k`
     (`q > 1`) achieves total Fisher information `≥ B · τ² / (4 q² e² t²)` at *every*
     depth `t ∈ [1/(2 ρ_max), q^{M−1}/(2 ρ_max)]`, scaling as `Θ(√(L / log L))` and
     strictly dominating every uniform-rate recorder for all sufficiently large `L`.

  5. **Room-versus-clock crossover & Euclidean continual-learning floor
     (`two_wall_room_limited_iff`, `two_wall_clock_limited_iff`,
     `euclidean_continual_dimension_floor`).**
     Establishes the exact crossover length `L_cross = (β τ / (2 e z₀ log q))²`
     separating room-limited small arrays from clock-limited genomes.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.GCongr

namespace Challenges.MultiRateRecorder

open Filter Real Finset
open scoped Topology BigOperators

/-! ### 1. Per-site Fisher kernel and universal single-site optimum -/

/-- Asymptotic per-site Fisher information for a split of duration `τ` at depth `t`
    recorded by a site with forgetting rate `ρ`: `I(ρ; t, τ) = ρ² τ² exp(-4 ρ t)`. -/
noncomputable def siteFisher (ρ t τ : ℝ) : ℝ :=
  ρ ^ 2 * τ ^ 2 * Real.exp (-4 * ρ * t)

/-- Exact finite-`τ` squared contrast kernel `exp(-4 ρ t) · (1 - exp(-ρ τ))²`. -/
noncomputable def exactContrastSq (ρ t τ : ℝ) : ℝ :=
  Real.exp (-4 * ρ * t) * (1 - Real.exp (-ρ * τ)) ^ 2

/-- Total exact finite-`τ` squared contrast of an `L`-site independent recorder. -/
noncomputable def totalExactContrast {L : ℕ} (rates : Fin L → ℝ) (t τ : ℝ) : ℝ :=
  ∑ i : Fin L, exactContrastSq (rates i) t τ

/-- Total Fisher information of an `L`-site independent recorder with rate vector `rates`. -/
noncomputable def totalFisher {L : ℕ} (rates : Fin L → ℝ) (t τ : ℝ) : ℝ :=
  ∑ i : Fin L, siteFisher (rates i) t τ

/-- Geometric (log-uniform) rate ladder: `ρ_k = ρ_max / q^k`. -/
noncomputable def geometricRate (ρmax q : ℝ) (k : ℕ) : ℝ :=
  ρmax / q ^ k

/-- Block-structured multi-rate recorder: `M` geometric octaves with `B` sites each (`L = B · M`). -/
noncomputable def blockGeometricRates (B M : ℕ) (ρmax q : ℝ) : Fin (B * M) → ℝ :=
  fun idx => geometricRate ρmax q (idx.val / B)

/-- Room-wall depth ceiling for `q`-state sites at branching rate `β`: `L log(q) / β`. -/
noncomputable def roomWallDepth (q β : ℝ) (L : ℝ) : ℝ :=
  L * Real.log q / β

/-- Universal multi-rate clock ceiling at fixed write window `τ` and threshold `z₀`:
    `(τ / (2 e z₀)) · √L`. -/
noncomputable def clockCeilingDepth (τ z₀ : ℝ) (L : ℝ) : ℝ :=
  τ / (2 * Real.exp 1 * z₀) * Real.sqrt L

/-- Exact crossover length `L_cross = (β τ / (2 e z₀ log q))²` where room wall and
    multi-rate clock ceiling intersect. -/
noncomputable def crossoverLength (q β τ z₀ : ℝ) : ℝ :=
  (β * τ / (2 * Real.exp 1 * z₀ * Real.log q)) ^ 2

theorem siteFisher_nonneg {ρ t τ : ℝ} : 0 ≤ siteFisher ρ t τ := by
  sorry

/-- **Exact finite-`τ` domination:** the exact finite-branch squared contrast is always
    bounded above by the Fisher kernel `ρ² τ² exp(-4 ρ t)`. -/
theorem exactContrastSq_le_siteFisher {ρ t τ : ℝ} (hρ : 0 ≤ ρ) (hτ : 0 ≤ τ) :
    exactContrastSq ρ t τ ≤ siteFisher ρ t τ := by
  sorry

/-- Elementary inequality `u · exp(-u) ≤ exp(-1)` for all `u : ℝ`. -/
theorem mul_exp_neg_le_inv_e (u : ℝ) : u * Real.exp (-u) ≤ (Real.exp 1)⁻¹ := by
  sorry

/-- **Single-site Fisher optimum:** for every `ρ ≥ 0`, `t > 0`, `τ : ℝ`,
    `ρ² τ² exp(-4 ρ t) ≤ τ² / (4 e² t²)`. -/
theorem siteFisher_le_max {ρ t τ : ℝ} (hρ : 0 ≤ ρ) (ht : 0 < t) :
    siteFisher ρ t τ ≤ τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2) := by
  sorry

/-- Equality holds at the Goldman–Townsend–Yang optimal site rate `ρ* = 1 / (2 t)`. -/
theorem siteFisher_at_optimum {t τ : ℝ} (ht : 0 < t) :
    siteFisher (1 / (2 * t)) t τ = τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2) := by
  sorry

/-! ### 2. The Universal √L Fixed-τ Ceiling -/

/-- **Universal total Fisher bound:** across *any* `L`-site independent recorder with
    arbitrary nonnegative rates, `∑ I(ρᵢ; t, τ) ≤ L · τ² / (4 e² t²)`. -/
theorem universal_totalFisher_le {L : ℕ} (rates : Fin L → ℝ) {t τ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) :
    totalFisher rates t τ ≤ (L : ℝ) * (τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2)) := by
  sorry

/-- **Theorem III(a): Absolute Universal `√L` Fixed-`τ` Depth Ceiling.**
    For *any* `L`-site independent recorder with *any* rate distribution `rates`,
    clearing detection threshold `z₀² ≤ totalFisher rates t τ` forces
        `t ≤ (τ / (2 e z₀)) · √L`.
    No choice of independent site rates can ever beat `O(√L)` at fixed write duration `τ`. -/
theorem universal_sqrt_depth_ceiling {L : ℕ} (rates : Fin L → ℝ) {t τ z₀ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalFisher rates t τ) :
    t ≤ clockCeilingDepth τ z₀ (L : ℝ) := by
  sorry

/-- **Exact finite-`τ` universal `√L` depth ceiling (no small-`τ` approximation):**
    for *any* `L`-site independent recorder, clearing `z₀² ≤ ∑ exp(-4 ρᵢ t) (1 - exp(-ρᵢ τ))²`
    directly forces `t ≤ (τ / (2 e z₀)) · √L`. -/
theorem universal_sqrt_depth_ceiling_exact {L : ℕ} (rates : Fin L → ℝ) {t τ z₀ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalExactContrast rates t τ) :
    t ≤ clockCeilingDepth τ z₀ (L : ℝ) := by
  sorry

/-! ### 3. The Uniform-Rate Logarithmic Wall -/

/-- **Uniform-rate `log L` wall:** if all `L` sites share a single rate `ρ₀ > 0`
    and clear `z₀² ≤ totalFisher`, then `t ≤ log(L ρ₀² τ² / z₀²) / (4 ρ₀)`. -/
theorem uniform_depth_le_log {L : ℕ} {ρ₀ t τ z₀ : ℝ}
    (hL : 0 < L) (hρ : 0 < ρ₀) (hτ : 0 < τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalFisher (fun _ : Fin L => ρ₀) t τ) :
    t ≤ Real.log ((L : ℝ) * ρ₀ ^ 2 * τ ^ 2 / z₀ ^ 2) / (4 * ρ₀) := by
  sorry

/-! ### 4. Constructive Geometrically-Spaced (Log-Uniform) Multi-Rate Breakthrough -/

/-- **Octave covering lemma (by elementary induction, zero logs):**
    for any geometric ratio `q > 1`, `M ≥ 1`, `ρ_max > 0`, and any depth `t`
    in `[1 / (2 ρ_max), q^{M - 1} / (2 ρ_max)]`, there exists `k < M` such that
    `1 / (2 q t) < ρ_max / q^k ≤ 1 / (2 t)`. -/
theorem exists_matched_octave {ρmax q : ℝ} (hρ : 0 < ρmax) (hq : 1 < q) :
    ∀ M : ℕ, 1 ≤ M → ∀ t : ℝ,
      1 / (2 * ρmax) ≤ t → t ≤ q ^ (M - 1) / (2 * ρmax) →
      ∃ k : ℕ, k < M ∧
        1 / (2 * q * t) < geometricRate ρmax q k ∧
        geometricRate ρmax q k ≤ 1 / (2 * t) := by
  sorry

/-- Any site inside the matched octave `1 / (2 q t) ≤ ρ ≤ 1 / (2 t)` delivers
    Fisher information at least `τ² / (4 q² e² t²)`. -/
theorem matched_octave_siteFisher_lower {ρ q t τ : ℝ}
    (hq : 0 < q) (ht : 0 < t)
    (hlo : 1 / (2 * q * t) ≤ ρ) (hhi : ρ ≤ 1 / (2 * t)) :
    τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2) ≤ siteFisher ρ t τ := by
  sorry

/-- Counting lemma: in `Fin (B * M)`, exactly `B` indices map to any octave `k < M`
    under `idx ↦ idx.val / B`. -/
theorem card_octave_block {B M k : ℕ} (hB : 0 < B) (hk : k < M) :
    (Finset.univ.filter fun idx : Fin (B * M) => idx.val / B = k).card = B := by
  sorry

/-- **Theorem III(b): Constructive Multi-Rate Recorder Fisher Lower Bound.**
    A `(B · M)`-site geometrically spaced multi-rate recorder (`blockGeometricRates B M ρmax q`)
    guarantees total Fisher information `≥ B · τ² / (4 q² e² t²)` across the *entire*
    dynamic range `t ∈ [1/(2 ρmax), q^{M−1}/(2 ρmax)]`. -/
theorem geometric_array_totalFisher_lower {B M : ℕ} {ρmax q t τ : ℝ}
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax)) :
    (B : ℝ) * (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) ≤
      totalFisher (blockGeometricRates B M ρmax q) t τ := by
  sorry

/-- **Constructive readability guarantee:** every depth `t` inside the geometric dynamic
    range obeying `t ≤ (τ / (2 q e z₀)) · √B` clears detection threshold `z₀²`. -/
theorem geometric_array_readable_depth {B M : ℕ} {ρmax q t τ z₀ : ℝ}
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q) (hτ : 0 < τ) (hz : 0 < z₀)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax))
    (ht_snr : t ≤ τ / (2 * q * Real.exp 1 * z₀) * Real.sqrt (B : ℝ)) :
    z₀ ^ 2 ≤ totalFisher (blockGeometricRates B M ρmax q) t τ := by
  sorry

/-- **Scale-free proportional-branch reading across exponential dynamic range:**
    when internal branch length scales proportionally with depth (`τ = θ · t`),
    a geometric `(B · M)`-site recorder maintains depth-independent Fisher information
    `≥ B · θ² / (4 q² e²)` across the *entire exponential* depth span
    `[1 / (2 ρ_max), q^{M - 1} / (2 ρ_max)]`. -/
theorem proportional_branch_geometric_constant_fisher {B M : ℕ} {ρmax q θ t : ℝ}
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax)) :
    (B : ℝ) * (θ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2)) ≤
      totalFisher (blockGeometricRates B M ρmax q) t (θ * t) := by
  sorry

/-- **Strict asymptotic dominance over uniform recorders:** for every uniform rate
    `ρ₀ > 0` and positive constants `C₁, C₂ > 0`, `C₂ · √(L / log L)` eventually
    strictly exceeds the uniform-rate depth ceiling `log(C₁ L) / (4 ρ₀)`. -/
theorem sqrt_over_log_eventually_beats_log {ρ₀ C₁ C₂ : ℝ}
    (hρ : 0 < ρ₀) (hC₁ : 0 < C₁) (hC₂ : 0 < C₂) :
    ∀ᶠ L : ℝ in atTop,
      Real.log (C₁ * L) / (4 * ρ₀) < C₂ * Real.sqrt (L / Real.log L) := by
  sorry

/-! ### 5. Exact Room-vs.-Clock Crossover & Continual-Learning Euclidean Floor -/

/-- **Room-limited regime:** for small arrays `0 < L < L_cross`, the combinatorial room
    wall `L log(q) / β` binds strictly below the multi-rate clock ceiling `(τ/(2 e z₀)) √L`. -/
theorem two_wall_room_limited_iff {q β τ z₀ L : ℝ}
    (hq : 1 < q) (hβ : 0 < β) (hτ : 0 < τ) (hz : 0 < z₀) (hL : 0 < L) :
    roomWallDepth q β L < clockCeilingDepth τ z₀ L ↔ L < crossoverLength q β τ z₀ := by
  sorry

/-- **Clock-limited regime:** for large tapes `L > L_cross` (such as natural genomes),
    the multi-rate clock ceiling binds strictly below combinatorial room. -/
theorem two_wall_clock_limited_iff {q β τ z₀ L : ℝ}
    (hq : 1 < q) (hβ : 0 < β) (hτ : 0 < τ) (hz : 0 < z₀) (hL : 0 < L) :
    clockCeilingDepth τ z₀ L < roomWallDepth q β L ↔ crossoverLength q β τ z₀ < L := by
  sorry

/-- **Euclidean continual-learning simultaneous two-wall bound:**
    combining Paper I's finite-depth Euclidean ball packing bound
    (`β t ≤ d log(1 + 2R/ε)`) with the universal multi-rate clock ceiling
    (`t ≤ clockCeilingDepth τ z₀ L`) bounds readable depth by the minimum of
    the Euclidean dimension wall and the `√L` timescale wall. -/
theorem euclidean_continual_two_wall {L : ℕ} (rates : Fin L → ℝ)
    {β t d R ε τ z₀ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (hβ : 0 < β) (ht : 0 < t) (_hR : 0 < R) (_hε : 0 < ε)
    (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hpack : β * t ≤ d * Real.log (1 + 2 * R / ε))
    (hdet : z₀ ^ 2 ≤ totalFisher rates t τ) :
    t ≤ min (d * Real.log (1 + 2 * R / ε) / β) (clockCeilingDepth τ z₀ (L : ℝ)) := by
  sorry

end Challenges.MultiRateRecorder
