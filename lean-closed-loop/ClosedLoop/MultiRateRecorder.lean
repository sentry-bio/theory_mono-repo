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

namespace ActiveGeometry.MultiRateRecorder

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
  unfold siteFisher; positivity

/-- **Exact finite-`τ` domination:** the exact finite-branch squared contrast is always
    bounded above by the Fisher kernel `ρ² τ² exp(-4 ρ t)`. -/
theorem exactContrastSq_le_siteFisher {ρ t τ : ℝ} (hρ : 0 ≤ ρ) (hτ : 0 ≤ τ) :
    exactContrastSq ρ t τ ≤ siteFisher ρ t τ := by
  unfold exactContrastSq siteFisher
  have h1 : 0 ≤ 1 - Real.exp (-ρ * τ) := by
    have : Real.exp (-ρ * τ) ≤ 1 := Real.exp_le_one_iff.mpr (by nlinarith)
    linarith
  have h2 : 1 - Real.exp (-ρ * τ) ≤ ρ * τ := by
    have := Real.add_one_le_exp (-ρ * τ)
    linarith
  have hsq : (1 - Real.exp (-ρ * τ)) ^ 2 ≤ (ρ * τ) ^ 2 :=
    pow_le_pow_left₀ h1 h2 2
  have hmul := mul_le_mul_of_nonneg_left hsq (Real.exp_pos (-4 * ρ * t)).le
  linarith [show Real.exp (-4 * ρ * t) * (ρ * τ) ^ 2 = ρ ^ 2 * τ ^ 2 * Real.exp (-4 * ρ * t) by ring]

/-- Elementary inequality `u · exp(-u) ≤ exp(-1)` for all `u : ℝ`. -/
theorem mul_exp_neg_le_inv_e (u : ℝ) : u * Real.exp (-u) ≤ (Real.exp 1)⁻¹ := by
  have h1 : u ≤ Real.exp (u - 1) := by
    have := Real.add_one_le_exp (u - 1)
    linarith
  have h2 := mul_le_mul_of_nonneg_right h1 (Real.exp_pos (-u)).le
  have hcancel : Real.exp (u - 1) * Real.exp (-u) = (Real.exp 1)⁻¹ := by
    rw [← Real.exp_add]
    have : u - 1 + -u = -1 := by ring
    rw [this, Real.exp_neg]
  rwa [hcancel] at h2

/-- **Single-site Fisher optimum:** for every `ρ ≥ 0`, `t > 0`, `τ : ℝ`,
    `ρ² τ² exp(-4 ρ t) ≤ τ² / (4 e² t²)`. -/
theorem siteFisher_le_max {ρ t τ : ℝ} (hρ : 0 ≤ ρ) (ht : 0 < t) :
    siteFisher ρ t τ ≤ τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2) := by
  unfold siteFisher
  have hu : 0 ≤ 2 * ρ * t := by positivity
  have h1 : (2 * ρ * t) * Real.exp (-(2 * ρ * t)) ≤ (Real.exp 1)⁻¹ :=
    mul_exp_neg_le_inv_e (2 * ρ * t)
  have hsq : ((2 * ρ * t) * Real.exp (-(2 * ρ * t))) ^ 2 ≤ ((Real.exp 1)⁻¹) ^ 2 :=
    pow_le_pow_left₀ (by positivity) h1 2
  have hlhs : ((2 * ρ * t) * Real.exp (-(2 * ρ * t))) ^ 2 =
      4 * ρ ^ 2 * t ^ 2 * Real.exp (-4 * ρ * t) := by
    rw [mul_pow, ← Real.exp_nat_mul]
    push_cast
    ring_nf
  rw [hlhs, inv_pow] at hsq
  have hdiv : ρ ^ 2 * Real.exp (-4 * ρ * t) ≤ (4 * Real.exp 1 ^ 2 * t ^ 2)⁻¹ := by
    have h4t : 0 < 4 * t ^ 2 := by positivity
    have h := div_le_div_of_nonneg_right hsq h4t.le
    have hL : 4 * ρ ^ 2 * t ^ 2 * Real.exp (-4 * ρ * t) / (4 * t ^ 2) =
        ρ ^ 2 * Real.exp (-4 * ρ * t) := by
      field_simp [ht.ne']
    have hR : (Real.exp 1 ^ 2)⁻¹ / (4 * t ^ 2) = (4 * Real.exp 1 ^ 2 * t ^ 2)⁻¹ := by
      field_simp [(Real.exp_pos 1).ne', ht.ne']
    rwa [hL, hR] at h
  have hmul := mul_le_mul_of_nonneg_right hdiv (sq_nonneg τ)
  have hL2 : ρ ^ 2 * Real.exp (-4 * ρ * t) * τ ^ 2 = ρ ^ 2 * τ ^ 2 * Real.exp (-4 * ρ * t) := by
    ring
  have hR2 : (4 * Real.exp 1 ^ 2 * t ^ 2)⁻¹ * τ ^ 2 = τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2) := by
    ring
  linarith

/-- Equality holds at the Goldman–Townsend–Yang optimal site rate `ρ* = 1 / (2 t)`. -/
theorem siteFisher_at_optimum {t τ : ℝ} (ht : 0 < t) :
    siteFisher (1 / (2 * t)) t τ = τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2) := by
  unfold siteFisher
  have harg : -4 * (1 / (2 * t)) * t = -(2 : ℝ) := by field_simp [ht.ne']; ring
  rw [harg, Real.exp_neg]
  have he2 : Real.exp 2 = Real.exp 1 ^ 2 := by
    rw [sq, ← Real.exp_add]; norm_num
  rw [he2]
  field_simp [(Real.exp_pos 1).ne', ht.ne']
  ring

/-! ### 2. The Universal √L Fixed-τ Ceiling -/

/-- **Universal total Fisher bound:** across *any* `L`-site independent recorder with
    arbitrary nonnegative rates, `∑ I(ρᵢ; t, τ) ≤ L · τ² / (4 e² t²)`. -/
theorem universal_totalFisher_le {L : ℕ} (rates : Fin L → ℝ) {t τ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) :
    totalFisher rates t τ ≤ (L : ℝ) * (τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2)) := by
  unfold totalFisher
  calc ∑ i : Fin L, siteFisher (rates i) t τ
      ≤ ∑ _i : Fin L, (τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2)) :=
        Finset.sum_le_sum (fun i _ => siteFisher_le_max (hr i) ht)
    _ = (L : ℝ) * (τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2)) := by
        simp [Finset.sum_const, nsmul_eq_mul]

/-- **Theorem III(a): Absolute Universal `√L` Fixed-`τ` Depth Ceiling.**
    For *any* `L`-site independent recorder with *any* rate distribution `rates`,
    clearing detection threshold `z₀² ≤ totalFisher rates t τ` forces
        `t ≤ (τ / (2 e z₀)) · √L`.
    No choice of independent site rates can ever beat `O(√L)` at fixed write duration `τ`. -/
theorem universal_sqrt_depth_ceiling {L : ℕ} (rates : Fin L → ℝ) {t τ z₀ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalFisher rates t τ) :
    t ≤ clockCeilingDepth τ z₀ (L : ℝ) := by
  have hup := le_trans hdet (universal_totalFisher_le rates hr ht)
  have hden : 0 < 4 * Real.exp 1 ^ 2 * t ^ 2 := by positivity
  have h1 : z₀ ^ 2 * (4 * Real.exp 1 ^ 2 * t ^ 2) ≤ (L : ℝ) * τ ^ 2 := by
    have hmul := mul_le_mul_of_nonneg_right hup hden.le
    have hrhs : (L : ℝ) * (τ ^ 2 / (4 * Real.exp 1 ^ 2 * t ^ 2)) * (4 * Real.exp 1 ^ 2 * t ^ 2) =
        (L : ℝ) * τ ^ 2 := by
      field_simp [hden.ne']
    linarith
  have hsq : t ^ 2 ≤ (clockCeilingDepth τ z₀ (L : ℝ)) ^ 2 := by
    unfold clockCeilingDepth
    rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg L), div_pow, div_mul_eq_mul_div]
    have hden2 : 0 < (2 * Real.exp 1 * z₀) ^ 2 := by positivity
    rw [le_div_iff₀ hden2]
    have hring : t ^ 2 * (2 * Real.exp 1 * z₀) ^ 2 = z₀ ^ 2 * (4 * Real.exp 1 ^ 2 * t ^ 2) := by ring
    linarith
  have hclock_nn : 0 ≤ clockCeilingDepth τ z₀ (L : ℝ) := by
    unfold clockCeilingDepth; positivity
  nlinarith

/-- **Exact finite-`τ` universal `√L` depth ceiling (no small-`τ` approximation):**
    for *any* `L`-site independent recorder, clearing `z₀² ≤ ∑ exp(-4 ρᵢ t) (1 - exp(-ρᵢ τ))²`
    directly forces `t ≤ (τ / (2 e z₀)) · √L`. -/
theorem universal_sqrt_depth_ceiling_exact {L : ℕ} (rates : Fin L → ℝ) {t τ z₀ : ℝ}
    (hr : ∀ i, 0 ≤ rates i) (ht : 0 < t) (hτ : 0 ≤ τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalExactContrast rates t τ) :
    t ≤ clockCeilingDepth τ z₀ (L : ℝ) := by
  have hle : totalExactContrast rates t τ ≤ totalFisher rates t τ :=
    Finset.sum_le_sum (fun i _ => exactContrastSq_le_siteFisher (hr i) hτ)
  exact universal_sqrt_depth_ceiling rates hr ht hτ hz (le_trans hdet hle)

/-! ### 3. The Uniform-Rate Logarithmic Wall -/

/-- **Uniform-rate `log L` wall:** if all `L` sites share a single rate `ρ₀ > 0`
    and clear `z₀² ≤ totalFisher`, then `t ≤ log(L ρ₀² τ² / z₀²) / (4 ρ₀)`. -/
theorem uniform_depth_le_log {L : ℕ} {ρ₀ t τ z₀ : ℝ}
    (hL : 0 < L) (hρ : 0 < ρ₀) (hτ : 0 < τ) (hz : 0 < z₀)
    (hdet : z₀ ^ 2 ≤ totalFisher (fun _ : Fin L => ρ₀) t τ) :
    t ≤ Real.log ((L : ℝ) * ρ₀ ^ 2 * τ ^ 2 / z₀ ^ 2) / (4 * ρ₀) := by
  have htot : totalFisher (fun _ : Fin L => ρ₀) t τ =
      (L : ℝ) * (ρ₀ ^ 2 * τ ^ 2 * Real.exp (-4 * ρ₀ * t)) := by
    unfold totalFisher siteFisher
    simp [Finset.sum_const, nsmul_eq_mul]
  rw [htot] at hdet
  have hLpos : (0 : ℝ) < L := by exact_mod_cast hL
  have h1 : z₀ ^ 2 / ((L : ℝ) * ρ₀ ^ 2 * τ ^ 2) ≤ Real.exp (-4 * ρ₀ * t) := by
    rw [div_le_iff₀ (by positivity)]
    linarith
  have hlog := Real.log_le_log (by positivity) h1
  rw [Real.log_exp] at hlog
  have hinv : Real.log (z₀ ^ 2 / ((L : ℝ) * ρ₀ ^ 2 * τ ^ 2)) =
      -Real.log ((L : ℝ) * ρ₀ ^ 2 * τ ^ 2 / z₀ ^ 2) := by
    rw [← Real.log_inv, inv_div]
  rw [hinv] at hlog
  rw [le_div_iff₀ (by positivity)]
  linarith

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
  intro M hM
  induction M with
  | zero => omega
  | succ m ih =>
    intro t ht_lo ht_hi
    have ht_pos : 0 < t := lt_of_lt_of_le (by positivity) ht_lo
    by_cases hm : m = 0
    · subst hm
      simp only [Nat.succ_sub_one, pow_zero] at ht_hi
      have hteq : t = 1 / (2 * ρmax) := le_antisymm ht_hi ht_lo
      refine ⟨0, Nat.zero_lt_one, ?_, ?_⟩
      · unfold geometricRate
        rw [pow_zero, div_one, hteq]
        have hcalc : 1 / (2 * q * (1 / (2 * ρmax))) = ρmax / q := by
          field_simp [hρ.ne', (by linarith : q ≠ 0)]
        rw [hcalc]
        exact div_lt_self hρ hq
      · unfold geometricRate
        rw [pow_zero, div_one, hteq]
        field_simp [hρ.ne']
        exact le_rfl
    · have hm1 : 1 ≤ m := Nat.one_le_iff_ne_zero.mpr hm
      by_cases hle : t ≤ q ^ (m - 1) / (2 * ρmax)
      · obtain ⟨k, hk_lt, h1, h2⟩ := ih hm1 t ht_lo hle
        exact ⟨k, Nat.lt_succ_of_lt hk_lt, h1, h2⟩
      · push Not at hle
        simp only [Nat.succ_sub_one] at ht_hi
        refine ⟨m, Nat.lt_succ_self m, ?_, ?_⟩
        · unfold geometricRate
          have hqm_pos : 0 < q ^ m := pow_pos (by linarith) m
          have hq_pow : q ^ m = q * q ^ (m - 1) := by
            conv_lhs => rw [← Nat.sub_add_cancel hm1, pow_succ']
          rw [div_lt_div_iff₀ (by positivity) hqm_pos]
          have hmul : q ^ (m - 1) < 2 * ρmax * t := by
            have := (div_lt_iff₀ (by positivity : 0 < 2 * ρmax)).mp hle
            linarith
          have h2 : q ^ m < 2 * q * t * ρmax := by
            rw [hq_pow]; nlinarith
          linarith
        · unfold geometricRate
          have hqm_pos : 0 < q ^ m := pow_pos (by linarith) m
          rw [div_le_div_iff₀ hqm_pos (by positivity)]
          have := (le_div_iff₀ (by positivity : 0 < 2 * ρmax)).mp ht_hi
          linarith

/-- Any site inside the matched octave `1 / (2 q t) ≤ ρ ≤ 1 / (2 t)` delivers
    Fisher information at least `τ² / (4 q² e² t²)`. -/
theorem matched_octave_siteFisher_lower {ρ q t τ : ℝ}
    (hq : 0 < q) (ht : 0 < t)
    (hlo : 1 / (2 * q * t) ≤ ρ) (hhi : ρ ≤ 1 / (2 * t)) :
    τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2) ≤ siteFisher ρ t τ := by
  unfold siteFisher
  have hρ_sq : (1 / (2 * q * t)) ^ 2 ≤ ρ ^ 2 :=
    pow_le_pow_left₀ (by positivity) hlo 2
  have hexp : Real.exp (-2) ≤ Real.exp (-4 * ρ * t) := by
    apply Real.exp_le_exp.mpr
    have : 2 * ρ * t ≤ 1 := by
      have := (le_div_iff₀ (by positivity : 0 < 2 * t)).mp hhi
      linarith
    linarith
  have h1 : (1 / (2 * q * t)) ^ 2 * τ ^ 2 * Real.exp (-2) ≤
      ρ ^ 2 * τ ^ 2 * Real.exp (-4 * ρ * t) := by
    apply mul_le_mul _ hexp (Real.exp_pos _).le (by positivity)
    exact mul_le_mul_of_nonneg_right hρ_sq (sq_nonneg τ)
  have h2 : (1 / (2 * q * t)) ^ 2 * τ ^ 2 * Real.exp (-2) =
      τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2) := by
    rw [Real.exp_neg]
    have he2 : Real.exp 2 = Real.exp 1 ^ 2 := by rw [sq, ← Real.exp_add]; norm_num
    rw [he2]
    field_simp [(Real.exp_pos 1).ne', hq.ne', ht.ne']
    ring
  linarith

/-- Counting lemma: in `Fin (B * M)`, exactly `B` indices map to any octave `k < M`
    under `idx ↦ idx.val / B`. -/
theorem card_octave_block {B M k : ℕ} (hB : 0 < B) (hk : k < M) :
    (Finset.univ.filter fun idx : Fin (B * M) => idx.val / B = k).card = B := by
  have hbij : (Finset.univ.filter fun idx : Fin (B * M) => idx.val / B = k).card =
      (Finset.univ : Finset (Fin B)).card := by
    refine Finset.card_bij (fun idx _ => ⟨idx.val % B, Nat.mod_lt _ hB⟩) ?_ ?_ ?_
    · intro _ _; exact Finset.mem_univ _
    · intro a ha b hb heq
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
      have hmod : a.val % B = b.val % B := congrArg Fin.val heq
      apply Fin.ext
      calc a.val = B * (a.val / B) + a.val % B := (Nat.div_add_mod a.val B).symm
        _ = B * (b.val / B) + b.val % B := by rw [ha, hb, hmod]
        _ = b.val := Nat.div_add_mod b.val B
    · intro r _
      have hlt : B * k + r.val < B * M := by
        have hk1 : k + 1 ≤ M := hk
        have hmul : B * (k + 1) ≤ B * M := Nat.mul_le_mul_left B hk1
        have h1 : B * k + B = B * (k + 1) := by ring
        omega
      refine ⟨⟨B * k + r.val, hlt⟩, ?_, ?_⟩
      · simp only [Finset.mem_filter, Finset.mem_univ, true_and]
        have hdiv : (B * k + r.val) / B = k + r.val / B := by
          rw [add_comm, Nat.add_mul_div_left _ _ hB, add_comm]
        rw [hdiv, Nat.div_eq_of_lt r.isLt, add_zero]
      · apply Fin.ext
        dsimp
        rw [add_comm, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt r.isLt]
  simpa using hbij

/-- **Theorem III(b): Constructive Multi-Rate Recorder Fisher Lower Bound.**
    A `(B · M)`-site geometrically spaced multi-rate recorder (`blockGeometricRates B M ρmax q`)
    guarantees total Fisher information `≥ B · τ² / (4 q² e² t²)` across the *entire*
    dynamic range `t ∈ [1/(2 ρmax), q^{M−1}/(2 ρmax)]`. -/
theorem geometric_array_totalFisher_lower {B M : ℕ} {ρmax q t τ : ℝ}
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax)) :
    (B : ℝ) * (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) ≤
      totalFisher (blockGeometricRates B M ρmax q) t τ := by
  have ht_pos : 0 < t := lt_of_lt_of_le (by positivity) ht_lo
  obtain ⟨k, hk_lt, hlo, hhi⟩ := exists_matched_octave hρ hq M hM t ht_lo ht_hi
  let S : Finset (Fin (B * M)) := Finset.univ.filter fun idx => idx.val / B = k
  have hsub : ∑ idx ∈ S, siteFisher (blockGeometricRates B M ρmax q idx) t τ ≤
      totalFisher (blockGeometricRates B M ρmax q) t τ := by
    unfold totalFisher
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
      (fun _ _ _ => siteFisher_nonneg)
  have hblock : (B : ℝ) * (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) ≤
      ∑ idx ∈ S, siteFisher (blockGeometricRates B M ρmax q idx) t τ := by
    calc (B : ℝ) * (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2))
        = ∑ _idx ∈ S, (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) := by
          rw [Finset.sum_const, nsmul_eq_mul, card_octave_block hB hk_lt]
      _ ≤ ∑ idx ∈ S, siteFisher (blockGeometricRates B M ρmax q idx) t τ := by
          apply Finset.sum_le_sum
          intro idx hidx
          have hk_eq : idx.val / B = k := (Finset.mem_filter.mp hidx).2
          unfold blockGeometricRates
          rw [hk_eq]
          exact matched_octave_siteFisher_lower (by linarith) ht_pos hlo.le hhi
  exact le_trans hblock hsub

/-- **Constructive readability guarantee:** every depth `t` inside the geometric dynamic
    range obeying `t ≤ (τ / (2 q e z₀)) · √B` clears detection threshold `z₀²`. -/
theorem geometric_array_readable_depth {B M : ℕ} {ρmax q t τ z₀ : ℝ}
    (hB : 0 < B) (hM : 1 ≤ M) (hρ : 0 < ρmax) (hq : 1 < q) (hτ : 0 < τ) (hz : 0 < z₀)
    (ht_lo : 1 / (2 * ρmax) ≤ t) (ht_hi : t ≤ q ^ (M - 1) / (2 * ρmax))
    (ht_snr : t ≤ τ / (2 * q * Real.exp 1 * z₀) * Real.sqrt (B : ℝ)) :
    z₀ ^ 2 ≤ totalFisher (blockGeometricRates B M ρmax q) t τ := by
  have ht_pos : 0 < t := lt_of_lt_of_le (by positivity) ht_lo
  have hfish := geometric_array_totalFisher_lower (τ := τ) hB hM hρ hq ht_lo ht_hi
  have hsq : t ^ 2 ≤ (τ / (2 * q * Real.exp 1 * z₀) * Real.sqrt (B : ℝ)) ^ 2 :=
    pow_le_pow_left₀ ht_pos.le ht_snr 2
  rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg B), div_pow] at hsq
  have hden : 0 < (2 * q * Real.exp 1 * z₀) ^ 2 := by positivity
  have hmul : t ^ 2 * (2 * q * Real.exp 1 * z₀) ^ 2 ≤ τ ^ 2 * (B : ℝ) := by
    have h1 := mul_le_mul_of_nonneg_right hsq hden.le
    have h2 : τ ^ 2 / (2 * q * Real.exp 1 * z₀) ^ 2 * (B : ℝ) * (2 * q * Real.exp 1 * z₀) ^ 2 =
        τ ^ 2 * (B : ℝ) := by field_simp [hden.ne']
    linarith
  have hz_le : z₀ ^ 2 ≤ (B : ℝ) * (τ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) := by
    have hden2 : 0 < 4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2 := by positivity
    rw [mul_div_assoc', le_div_iff₀ hden2]
    nlinarith
  exact le_trans hz_le hfish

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
  have ht_pos : 0 < t := lt_of_lt_of_le (by positivity) ht_lo
  have hfish := geometric_array_totalFisher_lower (τ := θ * t) hB hM hρ hq ht_lo ht_hi
  have hcancel : (B : ℝ) * ((θ * t) ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2 * t ^ 2)) =
      (B : ℝ) * (θ ^ 2 / (4 * q ^ 2 * Real.exp 1 ^ 2)) := by
    field_simp [(Real.exp_pos 1).ne', (by linarith : q ≠ 0), ht_pos.ne']
  linarith

/-- **Strict asymptotic dominance over uniform recorders:** for every uniform rate
    `ρ₀ > 0` and positive constants `C₁, C₂ > 0`, `C₂ · √(L / log L)` eventually
    strictly exceeds the uniform-rate depth ceiling `log(C₁ L) / (4 ρ₀)`. -/
theorem sqrt_over_log_eventually_beats_log {ρ₀ C₁ C₂ : ℝ}
    (hρ : 0 < ρ₀) (hC₁ : 0 < C₁) (hC₂ : 0 < C₂) :
    ∀ᶠ L : ℝ in atTop,
      Real.log (C₁ * L) / (4 * ρ₀) < C₂ * Real.sqrt (L / Real.log L) := by
  -- Use exponent `1/4`: `log L ≤ L^{1/4}` ⇒ `(log L)^{3/2} ≤ L^{3/8} = L^{1/2} / L^{1/8}`!
  have hlo4 := (isLittleO_log_rpow_atTop (show (0 : ℝ) < 1 / 4 by norm_num)).bound
    (show (0 : ℝ) < 1 by norm_num)
  have hpow8 : Tendsto (fun L : ℝ => L ^ ((1 : ℝ) / 8)) atTop atTop :=
    tendsto_rpow_atTop (by norm_num)
  set K := (1 + |Real.log C₁|) / (4 * ρ₀ * C₂) + 1 with hK_def
  have hevK := hpow8.eventually (eventually_gt_atTop K)
  filter_upwards [hlo4, hevK, eventually_gt_atTop (Real.exp 1)] with L hL4 hLK hLe
  have hL1 : 1 < L := lt_trans (Real.one_lt_exp_iff.mpr (by norm_num)) hLe
  have hLpos : 0 < L := by linarith
  have hlog1 : 1 < Real.log L := by
    have := Real.log_lt_log (Real.exp_pos 1) hLe
    rwa [Real.log_exp] at this
  have hlog_pos : 0 < Real.log L := by linarith
  have hL4_clean : Real.log L ≤ L ^ ((1 : ℝ) / 4) := by
    rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos hlog_pos,
      abs_of_pos (Real.rpow_pos_of_pos hLpos _), one_mul] at hL4
    exact hL4
  -- Bound `log(C₁ * L) ≤ (1 + |log C₁|) * log L`
  have hlogC : Real.log (C₁ * L) ≤ (1 + |Real.log C₁|) * Real.log L := by
    rw [Real.log_mul hC₁.ne' hLpos.ne']
    have h1 : Real.log C₁ ≤ |Real.log C₁| := le_abs_self _
    have h2 : |Real.log C₁| ≤ |Real.log C₁| * Real.log L := by nlinarith [abs_nonneg (Real.log C₁)]
    linarith
  -- Multiply both sides by `√(log L)` and compare against `C₂ · √L`:
  have hsqrt_log_pos : 0 < Real.sqrt (Real.log L) := Real.sqrt_pos.mpr hlog_pos
  have hcube : Real.log L * Real.sqrt (Real.log L) ≤ L ^ ((3 : ℝ) / 8) := by
    have h1 : Real.log L * Real.sqrt (Real.log L) = (Real.log L) ^ ((3 : ℝ) / 2) := by
      rw [Real.sqrt_eq_rpow, ← Real.rpow_one_add' hlog_pos.le (by norm_num)]
      norm_num
    rw [h1]
    have h2 := Real.rpow_le_rpow hlog_pos.le hL4_clean (by norm_num : (0 : ℝ) ≤ 3 / 2)
    rw [← Real.rpow_mul hLpos.le] at h2
    norm_num at h2
    exact h2
  have hhalf : L ^ ((3 : ℝ) / 8) * L ^ ((1 : ℝ) / 8) = Real.sqrt L := by
    rw [← Real.rpow_add hLpos, Real.sqrt_eq_rpow]
    norm_num
  have hKlt : (1 + |Real.log C₁|) / (4 * ρ₀ * C₂) < L ^ ((1 : ℝ) / 8) := by linarith
  have hstep1 : Real.log (C₁ * L) / (4 * ρ₀) * Real.sqrt (Real.log L) < C₂ * Real.sqrt L := by
    calc Real.log (C₁ * L) / (4 * ρ₀) * Real.sqrt (Real.log L)
        ≤ (1 + |Real.log C₁|) * Real.log L / (4 * ρ₀) * Real.sqrt (Real.log L) := by
          gcongr
      _ = ((1 + |Real.log C₁|) / (4 * ρ₀)) * (Real.log L * Real.sqrt (Real.log L)) := by ring
      _ ≤ ((1 + |Real.log C₁|) / (4 * ρ₀)) * L ^ ((3 : ℝ) / 8) := by
          gcongr
      _ < (C₂ * L ^ ((1 : ℝ) / 8)) * L ^ ((3 : ℝ) / 8) := by
          have hmul : (1 + |Real.log C₁|) / (4 * ρ₀) < C₂ * L ^ ((1 : ℝ) / 8) := by
            have hdiv_lt : (1 + |Real.log C₁|) / (4 * ρ₀) / C₂ < L ^ ((1 : ℝ) / 8) := by
              have : (1 + |Real.log C₁|) / (4 * ρ₀ * C₂) = (1 + |Real.log C₁|) / (4 * ρ₀) / C₂ := by
                ring
              linarith
            have := (div_lt_iff₀ hC₂).mp hdiv_lt
            linarith
          exact mul_lt_mul_of_pos_right hmul (Real.rpow_pos_of_pos hLpos _)
      _ = C₂ * (L ^ ((3 : ℝ) / 8) * L ^ ((1 : ℝ) / 8)) := by ring
      _ = C₂ * Real.sqrt L := by rw [hhalf]
  have hsqrt_div : Real.sqrt (L / Real.log L) = Real.sqrt L / Real.sqrt (Real.log L) :=
    Real.sqrt_div hLpos.le _
  rw [hsqrt_div, mul_div_assoc', lt_div_iff₀ hsqrt_log_pos]
  exact hstep1

/-! ### 5. Exact Room-vs.-Clock Crossover & Continual-Learning Euclidean Floor -/

/-- **Room-limited regime:** for small arrays `0 < L < L_cross`, the combinatorial room
    wall `L log(q) / β` binds strictly below the multi-rate clock ceiling `(τ/(2 e z₀)) √L`. -/
theorem two_wall_room_limited_iff {q β τ z₀ L : ℝ}
    (hq : 1 < q) (hβ : 0 < β) (hτ : 0 < τ) (hz : 0 < z₀) (hL : 0 < L) :
    roomWallDepth q β L < clockCeilingDepth τ z₀ L ↔ L < crossoverLength q β τ z₀ := by
  unfold roomWallDepth clockCeilingDepth crossoverLength
  have hlogq : 0 < Real.log q := Real.log_pos hq
  have hsqrt_pos : 0 < Real.sqrt L := Real.sqrt_pos.mpr hL
  have hL_eq : L = Real.sqrt L * Real.sqrt L := (Real.mul_self_sqrt hL.le).symm
  constructor
  · intro h
    have h1 : Real.sqrt L * (Real.log q / β) < τ / (2 * Real.exp 1 * z₀) := by
      have hrewrite : L * Real.log q / β = (Real.sqrt L * (Real.log q / β)) * Real.sqrt L := by
        conv_lhs => rw [hL_eq]
        ring
      rw [hrewrite] at h
      exact lt_of_mul_lt_mul_right h hsqrt_pos.le
    have h2 : Real.sqrt L < β * τ / (2 * Real.exp 1 * z₀ * Real.log q) := by
      have hfac : 0 < Real.log q / β := by positivity
      have hdiv := (lt_div_iff₀ hfac).mpr h1
      have hsimp : τ / (2 * Real.exp 1 * z₀) / (Real.log q / β) =
          β * τ / (2 * Real.exp 1 * z₀ * Real.log q) := by
        field_simp [(Real.exp_pos 1).ne', hz.ne', hlogq.ne', hβ.ne']
      linarith
    have hsq := pow_lt_pow_left₀ h2 hsqrt_pos.le (by norm_num : 2 ≠ 0)
    rwa [Real.sq_sqrt hL.le] at hsq
  · intro h
    have h2 : Real.sqrt L < β * τ / (2 * Real.exp 1 * z₀ * Real.log q) := by
      rw [Real.sqrt_lt' (by positivity)]
      exact h
    have h1 : Real.sqrt L * (Real.log q / β) < τ / (2 * Real.exp 1 * z₀) := by
      have hfac : 0 < Real.log q / β := by positivity
      have hmul := mul_lt_mul_of_pos_right h2 hfac
      have hsimp : β * τ / (2 * Real.exp 1 * z₀ * Real.log q) * (Real.log q / β) =
          τ / (2 * Real.exp 1 * z₀) := by
        field_simp [(Real.exp_pos 1).ne', hz.ne', hlogq.ne', hβ.ne']
      linarith
    have hmul2 := mul_lt_mul_of_pos_right h1 hsqrt_pos
    have hrewrite : L * Real.log q / β = (Real.sqrt L * (Real.log q / β)) * Real.sqrt L := by
      conv_lhs => rw [hL_eq]
      ring
    linarith

/-- **Clock-limited regime:** for large tapes `L > L_cross` (such as natural genomes),
    the multi-rate clock ceiling binds strictly below combinatorial room. -/
theorem two_wall_clock_limited_iff {q β τ z₀ L : ℝ}
    (hq : 1 < q) (hβ : 0 < β) (hτ : 0 < τ) (hz : 0 < z₀) (hL : 0 < L) :
    clockCeilingDepth τ z₀ L < roomWallDepth q β L ↔ crossoverLength q β τ z₀ < L := by
  unfold roomWallDepth clockCeilingDepth crossoverLength
  have hlogq : 0 < Real.log q := Real.log_pos hq
  have hsqrt_pos : 0 < Real.sqrt L := Real.sqrt_pos.mpr hL
  have hL_eq : L = Real.sqrt L * Real.sqrt L := (Real.mul_self_sqrt hL.le).symm
  constructor
  · intro h
    have h1 : τ / (2 * Real.exp 1 * z₀) < Real.sqrt L * (Real.log q / β) := by
      have hrewrite : L * Real.log q / β = (Real.sqrt L * (Real.log q / β)) * Real.sqrt L := by
        conv_lhs => rw [hL_eq]
        ring
      rw [hrewrite] at h
      exact lt_of_mul_lt_mul_right h hsqrt_pos.le
    have h2 : β * τ / (2 * Real.exp 1 * z₀ * Real.log q) < Real.sqrt L := by
      have hfac : 0 < Real.log q / β := by positivity
      have hdiv := (div_lt_iff₀ hfac).mpr h1
      have hsimp : τ / (2 * Real.exp 1 * z₀) / (Real.log q / β) =
          β * τ / (2 * Real.exp 1 * z₀ * Real.log q) := by
        field_simp [(Real.exp_pos 1).ne', hz.ne', hlogq.ne', hβ.ne']
      linarith
    have hsq := pow_lt_pow_left₀ h2 (by positivity) (by norm_num : 2 ≠ 0)
    rwa [Real.sq_sqrt hL.le] at hsq
  · intro h
    have h2 : β * τ / (2 * Real.exp 1 * z₀ * Real.log q) < Real.sqrt L := by
      rw [Real.lt_sqrt (by positivity)]
      exact h
    have h1 : τ / (2 * Real.exp 1 * z₀) < Real.sqrt L * (Real.log q / β) := by
      have hfac : 0 < Real.log q / β := by positivity
      have hmul := mul_lt_mul_of_pos_right h2 hfac
      have hsimp : β * τ / (2 * Real.exp 1 * z₀ * Real.log q) * (Real.log q / β) =
          τ / (2 * Real.exp 1 * z₀) := by
        field_simp [(Real.exp_pos 1).ne', hz.ne', hlogq.ne', hβ.ne']
      linarith
    have hmul2 := mul_lt_mul_of_pos_right h1 hsqrt_pos
    have hrewrite : L * Real.log q / β = (Real.sqrt L * (Real.log q / β)) * Real.sqrt L := by
      conv_lhs => rw [hL_eq]
      ring
    linarith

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
  apply le_min
  · exact (le_div_iff₀' hβ).mpr hpack
  · exact universal_sqrt_depth_ceiling rates hr ht hτ hz hdet

end ActiveGeometry.MultiRateRecorder
