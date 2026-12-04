/-
  The rate-tail exponent hierarchy and the census-reader Kesten–Stigum identity
  =============================================================================

  Bridges Paper I's `Window.lean` to Paper II §5.3–§5.4:

  1. **Census-reader Kesten–Stigum min-form identity (`census_snr_eq`,
     `census_snr_tendsto_atTop`, `census_snr_tendsto_zero`).**
     A clade branching at rate `β` has `N(τ) = e^{β τ}` leaves at depth `τ`,
     giving a census reader CLT resolution `ε / √N(τ) = ε · e^{−β τ / 2}`.
     Against a channel signal radius `λ^τ = e^{−ρ τ}`, the signal-to-resolution
     ratio is `ε⁻¹ · e^{(β − 2ρ) τ / 2}`, which diverges iff `β > 2ρ` and
     vanishes iff `β < 2ρ`. The square in `b λ² > 1` is the square root in
     the CLT resolution.

  2. **The rate-tail exponent hierarchy (`unweightedExp_lt_weightedExp`,
     `unweighted_depth_bound`, `weighted_depth_bound`).**
     Under a Gamma(`a`) site-rate spectrum (shape `a > 0`), the unweighted
     mismatch reader scales with tape length `L` at exponent `1 / (2(a + 1))`
     and the rate-weighted contrast reader at exponent `1 / (a + 2)`.
     This module proves:
     * Strict ordering: `0 < 1 / (2(a + 1)) < 1 / (a + 2)` for every `a > 0`.
     * Antitonicity: heavier slow tails (smaller `a`) yield strictly larger
       exponents for both readers.
     * Uniform-rate collapse: both exponents tend to `0` as `a → ∞` (the
       logarithmic regime of `Window.readable_depth_le`).
     * Exact finite-`L` inversion bounds for both readers from the Gamma
       Laplace SNR inequalities.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic

namespace ActiveGeometry.RateTail

open Filter Real
open scoped Topology

/-! ### 1. Kesten–Stigum as the min form for the census reader (Paper II §5.4) -/

/-- Signal-to-resolution ratio of a census reader at depth `τ`:
    signal radius `e^{−ρ τ}` divided by CLT resolution `ε / √(e^{β τ})`. -/
noncomputable def censusRatio (ε β ρ τ : ℝ) : ℝ :=
  Real.exp (-ρ * τ) / (ε / Real.sqrt (Real.exp (β * τ)))

/-- Exact algebraic reduction: the census-reader signal-to-resolution ratio is
    `ε⁻¹ · e^{(β − 2ρ) τ / 2}`. -/
theorem censusRatio_eq {ε β ρ τ : ℝ} (hε : 0 < ε) :
    censusRatio ε β ρ τ = ε⁻¹ * Real.exp ((β - 2 * ρ) * τ / 2) := by
  unfold censusRatio
  have hsqrt : Real.sqrt (Real.exp (β * τ)) = Real.exp (β * τ / 2) :=
    (Real.exp_half (β * τ)).symm
  rw [hsqrt, div_div_eq_mul_div, ← Real.exp_add, div_eq_inv_mul]
  congr 1
  congr 1
  ring

/-- Above the Kesten–Stigum line (`β > 2ρ`), the census reader's signal-to-resolution
    ratio diverges to `+∞`. -/
theorem censusRatio_tendsto_atTop {ε β ρ : ℝ} (hε : 0 < ε) (h : 2 * ρ < β) :
    Tendsto (censusRatio ε β ρ) atTop atTop := by
  have hpos : 0 < (β - 2 * ρ) / 2 := by linarith
  have h1 : Tendsto (fun τ : ℝ => ε⁻¹ * Real.exp ((β - 2 * ρ) / 2 * τ)) atTop atTop :=
    (Real.tendsto_exp_atTop.comp (tendsto_id.const_mul_atTop hpos)).const_mul_atTop (inv_pos.mpr hε)
  refine h1.congr' ?_
  filter_upwards with τ
  rw [censusRatio_eq hε]
  congr 2; ring

/-- Below the Kesten–Stigum line (`β < 2ρ`), the census reader's signal-to-resolution
    ratio vanishes to `0`. -/
theorem censusRatio_tendsto_zero {ε β ρ : ℝ} (hε : 0 < ε) (h : β < 2 * ρ) :
    Tendsto (censusRatio ε β ρ) atTop (𝓝 0) := by
  have hneg : 0 < (2 * ρ - β) / 2 := by linarith
  have h1 : Tendsto (fun τ : ℝ => Real.exp (-((2 * ρ - β) / 2 * τ))) atTop (𝓝 0) :=
    Real.tendsto_exp_atBot.comp (tendsto_neg_atTop_atBot.comp (tendsto_id.const_mul_atTop hneg))
  have h2 : Tendsto (fun τ : ℝ => ε⁻¹ * Real.exp (-((2 * ρ - β) / 2 * τ))) atTop (𝓝 0) := by
    simpa using h1.const_mul ε⁻¹
  refine h2.congr' ?_
  filter_upwards with τ
  rw [censusRatio_eq hε]
  congr 2; ring

/-! ### 2. The rate-tail exponent hierarchy (Paper II §5.3) -/

/-- Unweighted mismatch reader readable-depth exponent `1 / (2(a + 1))`. -/
noncomputable def unweightedExp (a : ℝ) : ℝ := 1 / (2 * (a + 1))

/-- Rate-weighted contrast reader readable-depth exponent `1 / (a + 2)`. -/
noncomputable def weightedExp (a : ℝ) : ℝ := 1 / (a + 2)

theorem unweightedExp_pos {a : ℝ} (ha : 0 < a) : 0 < unweightedExp a := by
  unfold unweightedExp; positivity

theorem weightedExp_pos {a : ℝ} (ha : 0 < a) : 0 < weightedExp a := by
  unfold weightedExp; positivity

/-- **Strict reader separation.** For every finite Gamma shape `a > 0`, the
    rate-weighted reader's readable-depth exponent strictly exceeds the
    unweighted reader's: `1 / (2(a + 1)) < 1 / (a + 2)`. -/
theorem unweightedExp_lt_weightedExp {a : ℝ} (ha : 0 < a) :
    unweightedExp a < weightedExp a := by
  unfold unweightedExp weightedExp
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  nlinarith

/-- Both exponents are strictly decreasing in `a`: heavier slow tails (smaller
    `a`) strictly boost readable-depth scaling with tape length `L`. -/
theorem unweightedExp_strictAnti {a₁ a₂ : ℝ} (h1 : 0 < a₁) (hlt : a₁ < a₂) :
    unweightedExp a₂ < unweightedExp a₁ := by
  unfold unweightedExp
  rw [div_lt_div_iff₀ (by linarith) (by linarith)]
  linarith

theorem weightedExp_strictAnti {a₁ a₂ : ℝ} (h1 : 0 < a₁) (hlt : a₁ < a₂) :
    weightedExp a₂ < weightedExp a₁ := by
  unfold weightedExp
  rw [div_lt_div_iff₀ (by linarith) (by linarith)]
  linarith

/-- As the rate spectrum flattens (`a → ∞`), both power-law exponents collapse
    to `0` (entering the uniform-rate logarithmic regime). -/
theorem unweightedExp_tendsto_zero : Tendsto unweightedExp atTop (𝓝 0) := by
  unfold unweightedExp
  have h : Tendsto (fun a : ℝ => 2 * (a + 1)) atTop atTop :=
    (tendsto_atTop_add_const_right atTop 1 tendsto_id).const_mul_atTop (by norm_num)
  exact tendsto_const_nhds.div_atTop h

theorem weightedExp_tendsto_zero : Tendsto weightedExp atTop (𝓝 0) := by
  unfold weightedExp
  exact tendsto_const_nhds.div_atTop (tendsto_atTop_add_const_right atTop 2 tendsto_id)

/-! ### 3. Finite-L power-law depth inversion for both readers -/

/-- **Unweighted Gamma-tail depth bound.** If `√L · (1 + s · t)^{−(a+1)} ≥ κ`,
    then `1 + s · t ≤ (L / κ²)^{1 / (2(a+1))}`. -/
theorem unweighted_depth_bound {L t s a κ : ℝ}
    (hL : 0 < L) (ht : 0 ≤ t) (hs : 0 < s) (ha : 0 < a) (hκ : 0 < κ)
    (hsnr : κ ≤ Real.sqrt L * (1 + s * t) ^ (-(a + 1))) :
    1 + s * t ≤ (L / κ ^ 2) ^ (unweightedExp a) := by
  have hbase : 0 < 1 + s * t := by nlinarith
  have ha1 : 0 < a + 1 := by linarith
  have h2a1 : 0 < 2 * (a + 1) := by linarith
  -- Rearrange: `(1 + s t)^{a+1} ≤ √L / κ`
  have h1 : (1 + s * t) ^ (a + 1) ≤ Real.sqrt L / κ := by
    have hneg : (1 + s * t) ^ (-(a + 1)) = ((1 + s * t) ^ (a + 1))⁻¹ := Real.rpow_neg hbase.le _
    rw [hneg] at hsnr
    have hp : 0 < (1 + s * t) ^ (a + 1) := Real.rpow_pos_of_pos hbase _
    rw [le_div_iff₀ hκ]
    have := mul_le_mul_of_nonneg_right hsnr hp.le
    rw [mul_assoc, inv_mul_cancel₀ hp.ne', mul_one] at this
    linarith
  -- Square both sides: `(1 + s t)^{2(a+1)} ≤ L / κ²`
  have h2 : (1 + s * t) ^ (2 * (a + 1)) ≤ L / κ ^ 2 := by
    have hsq : ((1 + s * t) ^ (a + 1)) ^ (2 : ℕ) ≤ (Real.sqrt L / κ) ^ (2 : ℕ) :=
      pow_le_pow_left₀ (Real.rpow_pos_of_pos hbase _).le h1 2
    have hlhs : ((1 + s * t) ^ (a + 1)) ^ (2 : ℕ) = (1 + s * t) ^ (2 * (a + 1)) := by
      rw [← Real.rpow_natCast, ← Real.rpow_mul hbase.le]; congr 1; push_cast; ring
    have hrhs : (Real.sqrt L / κ) ^ (2 : ℕ) = L / κ ^ 2 := by
      rw [div_pow, Real.sq_sqrt hL.le]
    rwa [hlhs, hrhs] at hsq
  -- Raise both sides to `1 / (2(a+1))`
  have h3 := Real.rpow_le_rpow (Real.rpow_pos_of_pos hbase _).le h2 (inv_nonneg.mpr h2a1.le)
  rw [← Real.rpow_mul hbase.le, mul_inv_cancel₀ h2a1.ne', Real.rpow_one] at h3
  simpa [unweightedExp, one_div] using h3

/-- **Rate-weighted Gamma-tail depth bound.** If `L · (1 + s · t)^{−(a+2)} ≥ κ²`,
    then `1 + s · t ≤ (L / κ²)^{1 / (a+2)}`. -/
theorem weighted_depth_bound {L t s a κ : ℝ}
    (_hL : 0 < L) (ht : 0 ≤ t) (hs : 0 < s) (ha : 0 < a) (hκ : 0 < κ)
    (hsnr : κ ^ 2 ≤ L * (1 + s * t) ^ (-(a + 2))) :
    1 + s * t ≤ (L / κ ^ 2) ^ (weightedExp a) := by
  have hbase : 0 < 1 + s * t := by nlinarith
  have ha2 : 0 < a + 2 := by linarith
  have h1 : (1 + s * t) ^ (a + 2) ≤ L / κ ^ 2 := by
    have hneg : (1 + s * t) ^ (-(a + 2)) = ((1 + s * t) ^ (a + 2))⁻¹ := Real.rpow_neg hbase.le _
    rw [hneg] at hsnr
    have hp : 0 < (1 + s * t) ^ (a + 2) := Real.rpow_pos_of_pos hbase _
    rw [le_div_iff₀ (by positivity)]
    have := mul_le_mul_of_nonneg_right hsnr hp.le
    rw [mul_assoc, inv_mul_cancel₀ hp.ne', mul_one] at this
    linarith
  have h2 := Real.rpow_le_rpow (Real.rpow_pos_of_pos hbase _).le h1 (inv_nonneg.mpr ha2.le)
  rw [← Real.rpow_mul hbase.le, mul_inv_cancel₀ ha2.ne', Real.rpow_one] at h2
  simpa [weightedExp, one_div] using h2

/-! ### 4. The Fundamental Sandwich and Active Geometry phase trichotomy -/

/-- A lineage with overwriting rate `ρ` and branching rate `β` sits inside the
    **Active Geometry Corridor** of a host with capacity `C` iff `2ρ < β ≤ C`. -/
def InCorridor (ρ β C : ℝ) : Prop :=
  2 * ρ < β ∧ β ≤ C

/-- **Corridor feasibility.** The Active Geometry Corridor `2ρ < β ≤ C` is
    nonempty iff host capacity strictly exceeds twice the overwriting rate. -/
theorem corridor_nonempty_iff {ρ C : ℝ} :
    (∃ β : ℝ, InCorridor ρ β C) ↔ 2 * ρ < C :=
  ⟨fun ⟨_, h1, h2⟩ => lt_of_lt_of_le h1 h2, fun h => ⟨C, h, le_rfl⟩⟩

/-- **Flat-space collapse.** Whenever relational capacity is zero (e.g. bounded-valence
    sources in Euclidean space or on the balloon host), the Active Geometry Corridor
    is empty for every nonnegative overwriting rate `ρ ≥ 0`. -/
theorem corridor_empty_of_zero_capacity {ρ : ℝ} (hρ : 0 ≤ ρ) :
    ¬ ∃ β : ℝ, InCorridor ρ β 0 := by
  rintro ⟨β, h1, h2⟩
  linarith

/-- **Hyperbolic curvature–forgetting floor (linear form).** For a constant-curvature
    hyperbolic host `ℍ^n_κ` (capacity `c (n - 1) √κ`) to admit a nonempty corridor
    against overwriting rate `ρ`, its curvature scale must satisfy `√κ > 2ρ / (c(n - 1))`. -/
theorem hyperbolic_curvature_floor {ρ c n κ : ℝ}
    (hc : 0 < c) (hn : 1 < n)
    (hcor : 2 * ρ < c * (n - 1) * Real.sqrt κ) :
    2 * ρ / (c * (n - 1)) < Real.sqrt κ := by
  have hden : 0 < c * (n - 1) := by nlinarith
  rw [div_lt_iff₀ hden]
  linarith

/-- **Hyperbolic curvature–forgetting floor (quadratic form).** Under `ρ ≥ 0` and
    `κ ≥ 0`, nonemptiness of the corridor forces `(2ρ / (c(n - 1)))² < κ`. -/
theorem hyperbolic_kappa_lower_bound {ρ c n κ : ℝ}
    (hρ : 0 ≤ ρ) (hc : 0 < c) (hn : 1 < n) (hκ : 0 ≤ κ)
    (hcor : 2 * ρ < c * (n - 1) * Real.sqrt κ) :
    (2 * ρ / (c * (n - 1))) ^ 2 < κ := by
  have hlin := hyperbolic_curvature_floor hc hn hcor
  have hden : 0 < c * (n - 1) := by nlinarith
  have hnonneg : 0 ≤ 2 * ρ / (c * (n - 1)) := div_nonneg (by linarith) hden.le
  have hsq : (2 * ρ / (c * (n - 1))) ^ 2 < (Real.sqrt κ) ^ 2 :=
    pow_lt_pow_left₀ hlin hnonneg (by norm_num)
  rwa [Real.sq_sqrt hκ] at hsq

/-- **Realized engineering corridor.** Operating at five-factor audit efficiency
    `η ≤ 1` narrows the usable corridor `2ρ < β ≤ η C` inside `2ρ < β ≤ C`. -/
theorem realized_corridor_subset {ρ β η C : ℝ}
    (hη : η ≤ 1) (hC : 0 ≤ C) (h : InCorridor ρ β (η * C)) :
    InCorridor ρ β C :=
  ⟨h.1, h.2.trans (by nlinarith)⟩

/-- **Active Geometry phase trichotomy.** Whenever the corridor is open (`2ρ < C`),
    every operating point `(ρ, β)` lies in exactly one of three regimes:
    stochastic amnesia (`β ≤ 2ρ`), the Active Geometry Corridor (`2ρ < β ≤ C`),
    or geometric crowding (`C < β`). -/
theorem phase_trichotomy (ρ β C : ℝ) :
    (β ≤ 2 * ρ) ∨ InCorridor ρ β C ∨ (C < β) := by
  by_cases h1 : β ≤ 2 * ρ
  · exact Or.inl h1
  · by_cases h2 : β ≤ C
    · exact Or.inr (Or.inl ⟨lt_of_not_ge h1, h2⟩)
    · exact Or.inr (Or.inr (lt_of_not_ge h2))

end ActiveGeometry.RateTail

#print axioms ActiveGeometry.RateTail.censusRatio_eq
#print axioms ActiveGeometry.RateTail.censusRatio_tendsto_atTop
#print axioms ActiveGeometry.RateTail.censusRatio_tendsto_zero
#print axioms ActiveGeometry.RateTail.unweightedExp_pos
#print axioms ActiveGeometry.RateTail.weightedExp_pos
#print axioms ActiveGeometry.RateTail.unweightedExp_lt_weightedExp
#print axioms ActiveGeometry.RateTail.unweightedExp_strictAnti
#print axioms ActiveGeometry.RateTail.weightedExp_strictAnti
#print axioms ActiveGeometry.RateTail.unweightedExp_tendsto_zero
#print axioms ActiveGeometry.RateTail.weightedExp_tendsto_zero
#print axioms ActiveGeometry.RateTail.unweighted_depth_bound
#print axioms ActiveGeometry.RateTail.weighted_depth_bound
#print axioms ActiveGeometry.RateTail.corridor_nonempty_iff
#print axioms ActiveGeometry.RateTail.corridor_empty_of_zero_capacity
#print axioms ActiveGeometry.RateTail.hyperbolic_curvature_floor
#print axioms ActiveGeometry.RateTail.hyperbolic_kappa_lower_bound
#print axioms ActiveGeometry.RateTail.realized_corridor_subset
#print axioms ActiveGeometry.RateTail.phase_trichotomy
